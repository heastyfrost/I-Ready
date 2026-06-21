using System;
using System.Collections.Generic;
using System.IO;
using System.Web;
using iTextSharp.text;
using iTextSharp.text.pdf;

namespace Iready.Guidance.Helpers
{
    /// <summary>
    /// Generates PDFs that match the SPAMAST Personality/EQ Result Form DOCX layout.
    /// Includes: school header with logos, green-header data table, "Prepared by" block,
    /// and green footer bar with address/contact info.
    ///
    /// Usage from Reports.aspx.cs:
    ///   var rows   = Exportassessment(dateFrom, dateTo);
    ///   var config = new PdfReportConfig
    ///   {
    ///       Title        = "ASSESSMENT RESULTS REPORT",
    ///       Headers      = new[] { "Student Name", "School ID", "Program", "Status",
    ///                              "Processed By", "Processed At", "Remarks" },
    ///       ColWidths    = new float[] { 30, 12, 18, 10, 18, 14, 20 }, // % – must sum to ~100(ish; scaled internally)
    ///       PreparedBy   = Session["FullName"]?.ToString() ?? "Guidance Staff",
    ///       LicNo        = "",   // leave blank if not a psychometrician report
    ///   };
    ///   byte[] pdf = PdfReportGenerator.Generate(rows, config);
    ///   Response.ContentType = "application/pdf";
    ///   Response.AddHeader("Content-Disposition", "attachment; filename=AssessmentReport.pdf");
    ///   Response.BinaryWrite(pdf);
    /// </summary>
    public class PdfReportConfig
    {
        public string   Title      { get; set; } = "REPORT";
        public string[] Headers    { get; set; } = Array.Empty<string>();
        /// <summary>Relative column widths (will be normalised to fill page width).</summary>
        public float[]  ColWidths  { get; set; } = Array.Empty<float>();
        public string   PreparedBy { get; set; } = "Guidance Staff";
        public string   LicNo      { get; set; } = "";
        /// <summary>Path to the left logo (SPAMAST seal). Defaults to ~/Images/logo_left.png</summary>
        public string   LogoLeftPath  { get; set; } = "";
        /// <summary>Path to the right logo (iReady / guidance logo). Defaults to ~/Images/logo_right.png</summary>
        public string   LogoRightPath { get; set; } = "";
    }

    public static class PdfReportGenerator
    {
        // ── Brand colours (from DOCX) ──────────────────────────────────────────
        private static readonly BaseColor GreenDark   = new BaseColor(0x03, 0x70, 0x48); // footer bar  #037048
        private static readonly BaseColor GreenLight  = new BaseColor(0x92, 0xD0, 0x50); // table header #92D050
        private static readonly BaseColor GreenHeader = new BaseColor(0x1F, 0x7A, 0x45); // school name text
        private static readonly BaseColor White       = BaseColor.WHITE;
        private static readonly BaseColor Black       = BaseColor.BLACK;
        private static readonly BaseColor RowAlt      = new BaseColor(0xF2, 0xF9, 0xF2); // subtle zebra

        // ── Fonts ──────────────────────────────────────────────────────────────
        // iTextSharp ships with built-in Times/Helvetica; use those so no external
        // font files are required.  Swap to a registered font if you embed custom ones.
        private static readonly Font FontBase      = new Font(Font.FontFamily.TIMES_ROMAN, 10, Font.NORMAL, Black);
        private static readonly Font FontBold      = new Font(Font.FontFamily.TIMES_ROMAN, 10, Font.BOLD,   Black);
        private static readonly Font FontSmall     = new Font(Font.FontFamily.TIMES_ROMAN,  8, Font.NORMAL, Black);
        private static readonly Font FontSmallIt   = new Font(Font.FontFamily.TIMES_ROMAN,  8, Font.ITALIC, White);
        private static readonly Font FontSchool    = new Font(Font.FontFamily.TIMES_ROMAN, 16, Font.BOLD,   GreenHeader);
        private static readonly Font FontTitle     = new Font(Font.FontFamily.TIMES_ROMAN, 12, Font.BOLD,   Black);
        private static readonly Font FontHeader    = new Font(Font.FontFamily.TIMES_ROMAN, 10, Font.BOLD,   Black);
        private static readonly Font FontPrepared  = new Font(Font.FontFamily.TIMES_ROMAN, 10, Font.BOLD | Font.UNDERLINE, Black);

        // ── Page margins (points; 72 pt = 1 inch) ─────────────────────────────
        private const float MarginL = 54f;  // ~0.75 in
        private const float MarginR = 54f;
        private const float MarginT = 36f;  // ~0.5 in
        private const float MarginB = 72f;  // space for footer bar

        public static byte[] Generate(
            List<Dictionary<string, string>> data,
            PdfReportConfig config)
        {
            if (config == null) throw new ArgumentNullException(nameof(config));

            using (var ms = new MemoryStream())
            {
                var doc = new Document(PageSize.LETTER, MarginL, MarginR, MarginT, MarginB);
                var writer = PdfWriter.GetInstance(doc, ms);

                // ── Page event: footer bar drawn on every page ─────────────────
                writer.PageEvent = new FooterEvent(config);

                doc.Open();

                // ── 1. Header block ────────────────────────────────────────────
                AddHeader(doc, writer, config);

                // ── 2. Report title ────────────────────────────────────────────
                var titlePara = new Paragraph(config.Title, FontTitle)
                {
                    Alignment = Element.ALIGN_CENTER,
                    SpacingBefore = 10,
                    SpacingAfter  =  8
                };
                doc.Add(titlePara);

                // ── 3. Data table ──────────────────────────────────────────────
                AddDataTable(doc, data, config);

                // ── 4. Prepared-by block ───────────────────────────────────────
                AddPreparedBy(doc, config);

                doc.Close();
                return ms.ToArray();
            }
        }

        // ══════════════════════════════════════════════════════════════════════
        // HEADER  (school seal left | school name | guidance logo right)
        // ══════════════════════════════════════════════════════════════════════
        private static void AddHeader(Document doc, PdfWriter writer, PdfReportConfig config)
        {
            float usableWidth = doc.PageSize.Width - MarginL - MarginR;

            // Outer table: 3 columns – left logo | school text | right logo
            var tbl = new PdfPTable(3)
            {
                TotalWidth        = usableWidth,
                LockedWidth       = true,
                SpacingAfter      = 6,
                HorizontalAlignment = Element.ALIGN_CENTER
            };
            tbl.SetWidths(new float[] { 12f, 76f, 12f });

            // ── Left logo (SPAMAST seal) ───────────────────────────────────────
            var leftLogoCell = BuildLogoCell(config.LogoLeftPath, "~/Images/logo_left.png", 70);
            tbl.AddCell(leftLogoCell);

            // ── School name text ───────────────────────────────────────────────
            var textCell = new PdfPCell
            {
                Border          = Rectangle.NO_BORDER,
                VerticalAlignment = Element.ALIGN_MIDDLE,
                HorizontalAlignment = Element.ALIGN_CENTER,
                PaddingLeft     = 4,
                PaddingRight    = 4
            };
            textCell.AddElement(new Paragraph("SOUTHERN PHILIPPINES AGRI-BUSINESS AND", FontSchool)
                { Alignment = Element.ALIGN_CENTER, Leading = 20 });
            textCell.AddElement(new Paragraph("MARINE AND AQUATIC SCHOOL OF TECHNOLOGY", FontSchool)
                { Alignment = Element.ALIGN_CENTER, Leading = 20 });
            tbl.AddCell(textCell);

            // ── Right logo (guidance / iReady logo) ───────────────────────────
            var rightLogoCell = BuildLogoCell(config.LogoRightPath, "~/Images/logo_right.png", 70);
            tbl.AddCell(rightLogoCell);

            doc.Add(tbl);

            // ── Horizontal rule under header (dark green line) ─────────────────
            var canvas = writer.DirectContent;
            canvas.SetColorStroke(GreenDark);
            canvas.SetLineWidth(2f);
            float y = doc.TopMargin + doc.PageSize.Height - doc.TopMargin - 85f; // approximate
            // We'll let the table spacing handle positioning; just add a visual separator paragraph
            var sep = new Paragraph(" ")
            {
                SpacingBefore = 0,
                SpacingAfter  = 4,
                Leading       = 4
            };
            sep.Add(new Chunk(new iTextSharp.text.pdf.draw.LineSeparator(1.5f, 100f, GreenDark, Element.ALIGN_CENTER, -2)));
            doc.Add(sep);
        }

        private static PdfPCell BuildLogoCell(string configuredPath, string defaultRelPath, float size)
        {
            var cell = new PdfPCell
            {
                Border              = Rectangle.NO_BORDER,
                VerticalAlignment   = Element.ALIGN_MIDDLE,
                HorizontalAlignment = Element.ALIGN_CENTER,
                Padding             = 2
            };

            // Try to load the image; if unavailable, render an empty placeholder cell
            string physPath = ResolveImagePath(configuredPath, defaultRelPath);
            if (!string.IsNullOrEmpty(physPath) && File.Exists(physPath))
            {
                try
                {
                    var img = Image.GetInstance(physPath);
                    img.ScaleToFit(size, size);
                    cell.AddElement(img);
                    return cell;
                }
                catch { /* fall through to empty cell */ }
            }

            // Placeholder when image is missing
            cell.AddElement(new Paragraph(""));
            return cell;
        }

        private static string ResolveImagePath(string configured, string defaultRelPath)
        {
            if (!string.IsNullOrWhiteSpace(configured))
            {
                if (Path.IsPathRooted(configured)) return configured;
                try { return HttpContext.Current?.Server.MapPath(configured) ?? ""; } catch { return ""; }
            }
            try { return HttpContext.Current?.Server.MapPath(defaultRelPath) ?? ""; } catch { return ""; }
        }

        // ══════════════════════════════════════════════════════════════════════
        // DATA TABLE  (green header row + data rows)
        // ══════════════════════════════════════════════════════════════════════
        private static void AddDataTable(
            Document doc,
            List<Dictionary<string, string>> data,
            PdfReportConfig config)
        {
            int colCount = config.Headers.Length;
            if (colCount == 0) return;

            float usableWidth = doc.PageSize.Width - MarginL - MarginR;
            var tbl = new PdfPTable(colCount)
            {
                TotalWidth  = usableWidth,
                LockedWidth = true,
                SpacingAfter = 12,
                HeaderRows  = 1   // repeat header on each page
            };

            // Column widths
            float[] widths = config.ColWidths.Length == colCount
                ? config.ColWidths
                : EqualWidths(colCount);
            tbl.SetWidths(widths);

            // ── Header row (green background) ──────────────────────────────────
            var headerFont = new Font(Font.FontFamily.TIMES_ROMAN, 10, Font.BOLD, Black);
            foreach (var h in config.Headers)
            {
                var cell = new PdfPCell(new Phrase(h, headerFont))
                {
                    BackgroundColor     = GreenLight,
                    HorizontalAlignment = Element.ALIGN_CENTER,
                    VerticalAlignment   = Element.ALIGN_MIDDLE,
                    Padding             = 5,
                    BorderColor         = Black,
                    BorderWidth         = 0.5f
                };
                tbl.AddCell(cell);
            }

            // ── Data rows ──────────────────────────────────────────────────────
            if (data == null || data.Count == 0)
            {
                // Show "No records" spanning all columns
                var emptyCell = new PdfPCell(new Phrase("No records found.", FontSmall))
                {
                    Colspan             = colCount,
                    HorizontalAlignment = Element.ALIGN_CENTER,
                    VerticalAlignment   = Element.ALIGN_MIDDLE,
                    Padding             = 8,
                    BorderColor         = Black,
                    BorderWidth         = 0.5f
                };
                tbl.AddCell(emptyCell);
            }
            else
            {
                int rowIdx = 0;
                foreach (var row in data)
                {
                    bool isAlt = rowIdx % 2 != 0;
                    var bg = isAlt ? RowAlt : White;

                    foreach (var header in config.Headers)
                    {
                        string val = row.TryGetValue(header, out var v) ? v : "";
                        var cell = new PdfPCell(new Phrase(val, FontBase))
                        {
                            BackgroundColor = bg,
                            VerticalAlignment = Element.ALIGN_MIDDLE,
                            Padding         = 4,
                            PaddingLeft     = 5,
                            BorderColor     = new BaseColor(0xCC, 0xCC, 0xCC),
                            BorderWidth     = 0.5f
                        };
                        tbl.AddCell(cell);
                    }
                    rowIdx++;
                }
            }

            doc.Add(tbl);
        }

        // ══════════════════════════════════════════════════════════════════════
        // PREPARED BY BLOCK
        // ══════════════════════════════════════════════════════════════════════
        private static void AddPreparedBy(Document doc, PdfReportConfig config)
        {
            doc.Add(new Paragraph("Prepared by:", FontBase) { SpacingBefore = 10 });
            doc.Add(new Paragraph(" ") { Leading = 8 });

            var name = string.IsNullOrWhiteSpace(config.PreparedBy)
                ? "Guidance Staff"
                : config.PreparedBy.ToUpper();

            doc.Add(new Paragraph(name, FontPrepared));
            doc.Add(new Paragraph("School Psychometrician", FontBase));

            if (!string.IsNullOrWhiteSpace(config.LicNo))
                doc.Add(new Paragraph("Lic. No.: " + config.LicNo, FontBase));
        }

        // ══════════════════════════════════════════════════════════════════════
        // HELPERS
        // ══════════════════════════════════════════════════════════════════════
        private static float[] EqualWidths(int count)
        {
            var w = new float[count];
            for (int i = 0; i < count; i++) w[i] = 1f;
            return w;
        }

        // ══════════════════════════════════════════════════════════════════════
        // PAGE EVENT – draws the green footer bar on every page
        // ══════════════════════════════════════════════════════════════════════
        private class FooterEvent : PdfPageEventHelper
        {
            private readonly PdfReportConfig _config;
            // Footer bar height
            private const float BarH = 36f;

            public FooterEvent(PdfReportConfig config) { _config = config; }

            public override void OnEndPage(PdfWriter writer, Document doc)
            {
                var cb = writer.DirectContent;

                float pageW = doc.PageSize.Width;
                float pageH = doc.PageSize.Height;

                // ── Green footer bar (trapezoid approximation – flat rectangle) ──
                float barY  = 18f;   // distance from bottom edge
                float barX  = MarginL - 10;
                float barW  = pageW - (MarginL - 10) - (MarginR - 10);

                cb.SaveState();
                cb.SetColorFill(GreenDark);
                cb.Rectangle(barX, barY, barW, BarH);
                cb.Fill();
                cb.RestoreState();

                // ── Footer text (white italic, 8pt) ───────────────────────────
                var footerFont = new Font(Font.FontFamily.TIMES_ROMAN, 7.5f, Font.ITALIC, White);

                // Left column: address
                var leftText  = "Address: Southern Philippines Agri-Business and Marine and Aquatic\n" +
                                "         School of Technology\n" +
                                "         Ipil Street, Brgy. Poblacion, Malita, Davao Occidental\n" +
                                "         Philippines 8012";

                // Right column: contact
                var rightText = "Facebook Page: /SPAMASTofficial\n" +
                                "Website:  www2.spamast.edu.ph\n" +
                                "Email:    op@spamast.edu.ph";

                // Draw left text
                var colTbl = new PdfPTable(2) { TotalWidth = barW, LockedWidth = true };
                colTbl.SetWidths(new float[] { 55f, 45f });

                var leftCell = new PdfPCell(new Phrase(leftText, footerFont))
                {
                    Border              = Rectangle.NO_BORDER,
                    VerticalAlignment   = Element.ALIGN_MIDDLE,
                    BackgroundColor     = GreenDark,
                    Padding             = 3
                };
                var rightCell = new PdfPCell(new Phrase(rightText, footerFont))
                {
                    Border              = Rectangle.NO_BORDER,
                    VerticalAlignment   = Element.ALIGN_MIDDLE,
                    BackgroundColor     = GreenDark,
                    Padding             = 3
                };
                colTbl.AddCell(leftCell);
                colTbl.AddCell(rightCell);

                colTbl.WriteSelectedRows(0, -1, barX, barY + BarH - 1, cb);

                // ── Page number (top-right) ────────────────────────────────────
                var pageNumFont = new Font(Font.FontFamily.TIMES_ROMAN, 8, Font.NORMAL, Black);
                var pagePhrase  = new Phrase($"Page {writer.PageNumber}", pageNumFont);
                ColumnText.ShowTextAligned(cb, Element.ALIGN_RIGHT,
                    pagePhrase,
                    pageW - MarginR,
                    pageH - MarginT / 2f,
                    0);
            }
        }
    }
}

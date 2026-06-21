<%@ Page Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="Iready.Guidance.Pages.Reports" %>


<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">Reports</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.8.2/jspdf.plugin.autotable.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/docx/8.5.0/docx.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/FileSaver.js/2.0.5/FileSaver.min.js"></script>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

    .rp-wrap { font-family: 'Plus Jakarta Sans', sans-serif; color: var(--text-primary); }
    .pg-hdr { margin-bottom: 22px; }
    .pg-hdr h1 { font-size: 1.6rem; font-weight: 800; letter-spacing: -.5px; color: var(--text-primary); }
    .pg-hdr p  { color: var(--ink70); font-size: .875rem; margin-top: 4px; }

    .report-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(290px, 1fr)); gap: 18px; }
    .report-card {
        background: var(--panel-bg); border: 1.5px solid var(--border-color);
        border-left-width: 4px; border-radius: var(--r-md); padding: 22px;
        display: flex; flex-direction: column;
        transition: box-shadow .2s, border-color .2s, transform .2s;
        animation: cardIn .35s ease both;
    }
    .report-card:hover {
        box-shadow: 0 8px 32px rgba(0,0,0,0.1);
        border-color: rgba(128,128,128,0.2); transform: translateY(-2px);
    }
    @keyframes cardIn { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:none} }

    .card-blue { border-left-color: #3b6ef8; } .card-green { border-left-color: #16a34a; }
    .card-amber { border-left-color: #d97706; } .card-violet { border-left-color: #7c3aed; }

    .card-icon { width: 42px; height: 42px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 1.05rem; margin-bottom: 13px; }
    .card-blue   .card-icon { background: #eef2ff; color: #3b6ef8; }
    .card-green  .card-icon { background: #f0fdf4; color: #16a34a; }
    .card-amber  .card-icon { background: #fffbeb; color: #d97706; }
    .card-violet .card-icon { background: #f5f3ff; color: #7c3aed; }

    .card-title { font-size: .97rem; font-weight: 700; color: var(--text-primary); margin-bottom: 5px; }
    .card-desc  { font-size: .81rem; color: var(--ink70); line-height: 1.55; margin-bottom: 14px; flex: 1; }

    .card-fields { display: flex; flex-wrap: wrap; gap: 5px; margin-bottom: 16px; }
    .field-chip { font-size: .68rem; font-weight: 600; padding: 3px 8px; border-radius: 6px; border: 1px solid; }
    .card-blue   .field-chip { background: #eef2ff; color: #3b6ef8; border-color: #c7d4fd; }
    .card-green  .field-chip { background: #f0fdf4; color: #16a34a; border-color: #bbf7d0; }
    .card-amber  .field-chip { background: #fffbeb; color: #d97706; border-color: #fde68a; }
    .card-violet .field-chip { background: #f5f3ff; color: #7c3aed; border-color: #ddd6fe; }

    .btn-trigger-hub {
        width: 100%; display: flex; align-items: center; justify-content: center; gap: 8px;
        padding: 10px; border-radius: 8px; border: none;
        font-family: 'Plus Jakarta Sans', sans-serif; font-size: .8rem; font-weight: 700;
        cursor: pointer; transition: background .2s, transform .1s;
    }
    .card-blue   .btn-trigger-hub { background: #3b6ef8; color: #fff; }
    .card-green  .btn-trigger-hub { background: #16a34a; color: #fff; }
    .card-amber  .btn-trigger-hub { background: #d97706; color: #fff; }
    .card-violet .btn-trigger-hub { background: #7c3aed; color: #fff; }
    .btn-trigger-hub:hover { opacity: 0.9; } .btn-trigger-hub:active { transform: scale(0.98); }

    .hub-overlay {
        position: fixed; top: 0; left: 0; width: 100%; height: 100%;
        background: rgba(15,23,42,0.35); backdrop-filter: blur(5px);
        display: flex; align-items: center; justify-content: center;
        z-index: 10000; opacity: 0; pointer-events: none;
        transition: opacity 0.2s; padding: 16px;
    }
    .hub-overlay.active { opacity: 1; pointer-events: auto; }

    .hub-window {
        background: var(--panel-bg); border-radius: var(--r-md);
        width: 100%; max-width: 920px;
        box-shadow: 0 8px 32px rgba(0,0,0,0.1);
        border: 1px solid var(--border-color); overflow: hidden;
        transform: scale(0.97); transition: transform 0.2s;
        display: flex; flex-direction: column; max-height: 90vh;
    }
    .hub-overlay.active .hub-window { transform: scale(1); }

    .hub-header {
        padding: 16px 22px; border-bottom: 1px solid var(--border-color);
        display: flex; align-items: center; justify-content: space-between;
        background: var(--bg-color); flex-shrink: 0;
    }
    .hub-header h3 { font-size: 1.05rem; font-weight: 800; display: flex; align-items: center; gap: 8px; margin: 0; color: var(--text-primary); }
    .hub-close { background: transparent; border: none; font-size: 1.3rem; color: var(--ink70); cursor: pointer; padding: 4px; line-height: 1; }
    .hub-close:hover { color: var(--text-primary); }

    .hub-split-container { display: flex; flex: 1; overflow: hidden; }

    .hub-preview-sidebar {
        flex: 1.2; background: #cbd5e1; padding: 24px;
        display: flex; flex-direction: column; align-items: center;
        justify-content: start; overflow-y: auto; gap: 12px;
        box-shadow: inset -10px 0 20px -15px rgba(0,0,0,0.15);
    }
    .paper-sheet {
        background: #ffffff; width: 100%; max-width: 440px; min-height: 560px;
        box-shadow: 0 10px 25px rgba(15,23,42,0.15); border-radius: 4px;
        padding: 40px; display: flex; flex-direction: column; position: relative; color: #0f172a;
    }
    .p-icon { font-size: 2rem; margin-bottom: 14px; color: #0f172a; }
    .p-title {
        font-size: 1.5rem; font-weight: 800; color: #0f172a;
        text-transform: uppercase; border-bottom: 2px solid #0f172a;
        padding-bottom: 8px; margin-bottom: 12px; letter-spacing: -0.5px;
    }
    .p-desc { font-size: 0.88rem; line-height: 1.5; color: #334155; margin-bottom: 24px; }
    .p-section-lbl { font-size: 0.72rem; font-weight: 700; text-transform: uppercase; color: #64748b; letter-spacing: 0.5px; margin-bottom: 8px; }
    .p-list { margin: 0 0 auto 0; padding-left: 18px; }
    .p-list li { font-size: 0.88rem; color: #1e293b; padding: 3px 0; font-weight: 500; list-style-type: square; }
    .p-footer {
        border-top: 1px dashed #cbd5e1; padding-top: 14px; margin-top: 40px;
        font-size: 0.72rem; line-height: 1.5; color: #64748b; font-weight: 500;
    }

    .hub-control-panel {
        flex: 1; padding: 24px; overflow-y: auto; display: flex; flex-direction: column;
        border-left: 1px solid var(--border-color); background: var(--panel-bg);
    }
    .hub-section-title { font-size: 0.76rem; font-weight: 800; text-transform: uppercase; letter-spacing: 0.6px; color: var(--ink70); margin-bottom: 10px; }
    .hub-datepicker-wrap { margin-bottom: 24px; }
    .hub-input-date {
        width: 100%; font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 0.9rem; font-weight: 600; color: var(--text-primary);
        padding: 11px 14px; border-radius: 8px;
        border: 1.5px solid var(--border-color); background: var(--bg-color); outline: none;
    }
    .hub-input-date:focus { border-color: #3b6ef8; background: var(--panel-bg); box-shadow: 0 0 0 3px rgba(59,110,248,0.1); }

    .hub-options-grid { display: flex; flex-direction: column; gap: 10px; }
    .hub-opt-card {
        background: var(--panel-bg); border: 1.5px solid var(--border-color);
        border-radius: 8px; padding: 12px 14px; text-align: left;
        cursor: pointer; display: flex; align-items: center; gap: 14px;
        transition: border-color 0.15s, background 0.15s;
    }
    .hub-opt-card:hover { border-color: rgba(128,128,128,0.3); background: var(--bg-color); }
    .hub-opt-icon { width: 38px; height: 38px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 1.05rem; }
    .hub-opt-info { flex: 1; }
    .hub-opt-title { font-size: 0.86rem; font-weight: 700; color: var(--text-primary); margin-bottom: 1px; }
    .hub-opt-meta { font-size: 0.72rem; color: var(--ink70); }

    .opt-csv  .hub-opt-icon { background: #eef2ff; color: #3b6ef8; }
    .opt-pdf  .hub-opt-icon { background: #fef2f2; color: #ef4444; }
    .opt-docx .hub-opt-icon { background: #f0fdf4; color: #16a34a; }
    .opt-prnt .hub-opt-icon { background: #f1f5f9; color: #1e293b; }

    #toastWrap { position: fixed; bottom: 24px; right: 24px; display: flex; flex-direction: column; gap: 8px; z-index: 10005; }
    .toast {
        display: flex; align-items: center; gap: 9px;
        padding: 11px 18px; border-radius: 8px;
        font-family: 'Plus Jakarta Sans', sans-serif; font-size: .84rem; font-weight: 600;
        box-shadow: 0 8px 32px rgba(0,0,0,0.1); min-width: 210px;
        animation: toastIn .2s ease;
    }
    @keyframes toastIn { from{opacity:0;transform:translateY(8px)} to{opacity:1;transform:none} }
    .toast.success { background: #16a34a; color: #fff; }

    @media (max-width: 768px) { .hub-split-container { flex-direction: column; } .hub-preview-sidebar { display: none; } }

    @media print {
        body *, .navbar, .sidebar, .header, #breadcrumb, .pg-hdr, .report-card, #toastWrap, .hub-overlay { display: none !important; }
        body, .rp-wrap, .report-grid, .report-card.print-active {
            display: block !important; position: absolute !important;
            left: 0 !important; top: 0 !important; width: 100% !important;
            margin: 0 !important; padding: 0 !important;
            border: none !important; box-shadow: none !important;
            background: #fff !important; transform: none !important; animation: none !important;
        }
        .report-card.print-active * { display: block !important; }
        .report-card.print-active .btn-trigger-hub { display: none !important; }
        .report-card.print-active .card-icon {
            font-size: 2.2rem !important; margin-bottom: 16px !important;
            background: transparent !important; width: auto !important; height: auto !important;
        }
        .report-card.print-active .card-title {
            font-size: 2.4rem !important; font-weight: 800 !important; color: #0f172a !important;
            margin-bottom: 12px !important; border-bottom: 3px solid #0f172a !important;
            padding-bottom: 10px !important; text-transform: uppercase; letter-spacing: -0.5px;
        }
        .report-card.print-active .card-desc {
            font-size: 1.15rem !important; color: #334155 !important; margin-bottom: 30px !important; line-height: 1.6 !important;
        }
        .report-card.print-active .card-fields { display: flex !important; flex-direction: column !important; gap: 10px !important; margin-top: 20px !important; }
        .report-card.print-active .field-chip {
            display: list-item !important; list-style-type: square !important; margin-left: 20px !important;
            font-size: 1.05rem !important; font-weight: 500 !important; padding: 2px 0 !important;
            background: transparent !important; border: none !important; color: #1e293b !important;
        }
        .report-card.print-active::after {
            content: "Document Report Summary Template \A Prepared By: " attr(data-by) " \A Date Generated: " attr(data-date);
            white-space: pre-wrap; display: block !important; margin-top: 80px !important;
            font-size: 0.9rem !important; line-height: 1.5 !important; color: #64748b !important;
            border-top: 1px dashed #cbd5e1 !important; padding-top: 15px !important;
        }
    }
</style>

<div id="toastWrap"></div>

<div class="rp-wrap">
    <div class="pg-hdr">
        <h1>Reports &amp; Export</h1>
        <p>Select a report category to generate and download.</p>
    </div>

    <div class="report-grid">

        <div class="report-card card-blue" id="rc-masterlist">
            <div class="card-icon"><i class="fa-solid fa-users"></i></div>
            <div class="card-title">Student Masterlist</div>
            <div class="card-desc">Complete directory of all enrolled students with program, year level, and account status.</div>
            <div class="card-fields">
                <span class="field-chip">School ID</span><span class="field-chip">Full Name</span>
                <span class="field-chip">Program</span><span class="field-chip">Year Level</span>
                <span class="field-chip">Email</span><span class="field-chip">Status</span>
            </div>
            <button type="button" class="btn-trigger-hub" onclick="openExportHub('masterlist')">
                <i class="fa-solid fa-sliders"></i> Generate Report
            </button>
        </div>

        <div class="report-card card-green" id="rc-assessment">
            <div class="card-icon"><i class="fa-solid fa-clipboard-list"></i></div>
            <div class="card-title">Assessment Results</div>
            <div class="card-desc">All psychological assessment outcomes with processor info, remarks, and processing date.</div>
            <div class="card-fields">
                <span class="field-chip">Student Name</span><span class="field-chip">School ID</span>
                <span class="field-chip">Status</span><span class="field-chip">Processed By</span>
                <span class="field-chip">Processed At</span><span class="field-chip">Remarks</span>
            </div>
            <button type="button" class="btn-trigger-hub" onclick="openExportHub('assessment')">
                <i class="fa-solid fa-sliders"></i> Generate Report
            </button>
        </div>

        <div class="report-card card-amber" id="rc-schedule">
            <div class="card-icon"><i class="fa-regular fa-calendar-check"></i></div>
            <div class="card-title">Schedule Requests</div>
            <div class="card-desc">Full history of counseling and interview requests with assigned date, time, and notes.</div>
            <div class="card-fields">
                <span class="field-chip">Student Name</span><span class="field-chip">Request Type</span>
                <span class="field-chip">Status</span><span class="field-chip">Submitted</span>
                <span class="field-chip">Assigned Date</span><span class="field-chip">Notes</span>
            </div>
            <button type="button" class="btn-trigger-hub" onclick="openExportHub('schedule')">
                <i class="fa-solid fa-sliders"></i> Generate Report
            </button>
        </div>

        <div class="report-card card-violet" id="rc-readiness">
            <div class="card-icon"><i class="fa-solid fa-user-check"></i></div>
            <div class="card-title">Internship Readiness</div>
            <div class="card-desc">Students cleared or not cleared for internship based on their psychological assessment status.</div>
            <div class="card-fields">
                <span class="field-chip">Student Name</span><span class="field-chip">Program</span>
                <span class="field-chip">Year Level</span><span class="field-chip">Assessment Status</span>
                <span class="field-chip">Readiness</span>
            </div>
            <button type="button" class="btn-trigger-hub" onclick="openExportHub('readiness')">
                <i class="fa-solid fa-sliders"></i> Generate Report
            </button>
        </div>

    </div>
</div>

<div class="hub-overlay" id="exportHubModal" onclick="closeExportHub(event)">
    <div class="hub-window" onclick="event.stopPropagation()">
        
        <div class="hub-header">
            <h3><i class="fa-solid fa-print"></i> Print &amp; Export Control Panel</h3>
            <button type="button" class="hub-close" onclick="closeExportHub()">&times;</button>
        </div>

        <div class="hub-split-container">
            
            <div class="hub-preview-sidebar">
                <div class="p-section-lbl" style="color: #475569;">Live Layout Preview Sheet</div>
                <div class="paper-sheet">
                    <div class="p-icon" id="paperIcon"><i class="fa-solid fa-users"></i></div>
                    <div class="p-title" id="paperTitle">Student Masterlist</div>
                    <div class="p-desc" id="paperDesc">Complete directory content description setup entry.</div>
                    
                    <div class="p-section-lbl">Captured Structure Metadata Fields</div>
                    <ul class="p-list" id="paperFields">
                        <li>Sample Metric Field Tag</li>
                    </ul>

                    <div class="p-footer" id="paperFooter">
                        Document Report Summary Template<br />
                        Prepared By: Guidance Staff<br />
                        Date Generated: Loading...
                    </div>
                </div>
            </div>

            <div class="hub-control-panel">
                
                <div class="hub-datepicker-wrap">
                    <div class="hub-section-title">1. Document Timestamp Override</div>
                    <input type="datetime-local" id="hubTargetTimestamp" class="hub-input-date" oninput="updateLivePreviewFooter()" />
                </div>

                <div class="hub-section-title">2. Select Output Media Channel</div>
                <div class="hub-options-grid">
                    
                    <div class="hub-opt-card opt-csv" onclick="triggerHubAction('csv')">
                        <div class="hub-opt-icon"><i class="fa-solid fa-file-csv"></i></div>
                        <div class="hub-opt-info">
                            <div class="hub-opt-title">Comma-Separated (CSV)</div>
                            <div class="hub-opt-meta">Raw spreadsheet schema layout table</div>
                        </div>
                    </div>

                    <div class="hub-opt-card opt-pdf" onclick="triggerHubAction('pdf')">
                        <div class="hub-opt-icon"><i class="fa-solid fa-file-pdf"></i></div>
                        <div class="hub-opt-info">
                            <div class="hub-opt-title">Portable Document (PDF)</div>
                            <div class="hub-opt-meta">Formatted document with school header</div>
                        </div>
                    </div>

                    <div class="hub-opt-card opt-docx" onclick="triggerHubAction('docx')">
                        <div class="hub-opt-icon"><i class="fa-solid fa-file-word"></i></div>
                        <div class="hub-opt-info">
                            <div class="hub-opt-title">Microsoft Word (DOCX)</div>
                            <div class="hub-opt-meta">Editable document format</div>
                        </div>
                    </div>

                    <div class="hub-opt-card opt-prnt" onclick="triggerHubAction('print')">
                        <div class="hub-opt-icon"><i class="fa-solid fa-print"></i></div>
                        <div class="hub-opt-info">
                            <div class="hub-opt-title">Native System Print Layout</div>
                            <div class="hub-opt-meta">Direct browser print</div>
                        </div>
                    </div>

                </div>

            </div>

        </div>

    </div>
</div>

<!-- Hidden image to preload the logo for PDF generation -->
<img id="pdfLogo" src="<%= ResolveUrl("~/Logo.png") %>" style="display:none" />

<script>
    var PREPARED_BY = '<%= Session["FullName"] ?? "Guidance Staff" %>';
    var currentActiveReportKey = '';

    var METHOD_MAP = {
        masterlist: 'Exportmasterlist',
        assessment: 'Exportassessment',
        schedule: 'Exportschedule',
        readiness: 'Exportreadiness'
    };

    var COLUMN_WIDTHS = {
        masterlist: [22, 44, 16, 16, 52, 28, 24],
        assessment: [44, 22, 16, 28, 52, 28, 24],
        schedule: [44, 22, 28, 28, 52, 28, 24],
        readiness: [44, 16, 44, 16, 44, 16, 44]
    };

    // Preload the logo image once (base64)
    var logoBase64 = null;
    function preloadLogo(callback) {
        if (logoBase64) {
            callback(logoBase64);
            return;
        }
        var img = new Image();
        img.crossOrigin = 'Anonymous';  // same-origin anyway
        img.onload = function () {
            var canvas = document.createElement('canvas');
            canvas.width = img.width;
            canvas.height = img.height;
            var ctx = canvas.getContext('2d');
            ctx.drawImage(img, 0, 0);
            logoBase64 = canvas.toDataURL('image/png');
            callback(logoBase64);
        };
        img.onerror = function () {
            // If logo fails to load, just continue without it
            callback(null);
        };
        // Use the already loaded hidden img element as source
        var logoImg = document.getElementById('pdfLogo');
        if (logoImg && logoImg.src && logoImg.src.length > 0) {
            img.src = logoImg.src;
        } else {
            callback(null);
        }
    }

    function openExportHub(reportKey) {
        currentActiveReportKey = reportKey;
        var card = document.getElementById('rc-' + reportKey);
        if (!card) return;

        var title = card.querySelector('.card-title').innerText;
        var desc = card.querySelector('.card-desc').innerText;
        var iconHtml = card.querySelector('.card-icon').innerHTML;

        var chips = card.querySelectorAll('.field-chip');
        var listHtml = '';
        chips.forEach(function (chip) {
            listHtml += '<li>' + chip.innerText + '</li>';
        });

        document.getElementById('paperIcon').innerHTML = iconHtml;
        document.getElementById('paperTitle').innerText = title;
        document.getElementById('paperDesc').innerText = desc;
        document.getElementById('paperFields').innerHTML = listHtml;

        var now = new Date();
        now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
        document.getElementById('hubTargetTimestamp').value = now.toISOString().slice(0, 16);

        updateLivePreviewFooter();
        document.getElementById('exportHubModal').classList.add('active');
    }

    function updateLivePreviewFooter() {
        var rawInputValue = document.getElementById('hubTargetTimestamp').value;
        var formattedTimestamp = new Date(rawInputValue).toLocaleDateString('en-US', {
            year: 'numeric', month: 'long', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });

        document.getElementById('paperFooter').innerHTML =
            'Document Report Summary Template<br />' +
            'Prepared By: ' + PREPARED_BY + '<br />' +
            'Date Generated: ' + formattedTimestamp;
    }

    function closeExportHub(e) {
        document.getElementById('exportHubModal').classList.remove('active');
    }

    function triggerHubAction(formatType) {
        var rawInputValue = document.getElementById('hubTargetTimestamp').value;
        var formattedTimestamp = new Date(rawInputValue).toLocaleDateString('en-US', {
            year: 'numeric', month: 'long', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });

        closeExportHub();

        if (formatType === 'print') {
            executeNativePrintLayout(currentActiveReportKey, formattedTimestamp);
        } else {
            var methodName = METHOD_MAP[currentActiveReportKey];
            if (!methodName) {
                showToast('Unknown report type.', true);
                return;
            }
            fetchDataAndExport(methodName, formatType, formattedTimestamp);
        }
    }

    function fetchDataAndExport(methodName, format, customDate) {
        showToast('Fetching data…', false);
        $.ajax({
            type: 'POST',
            url: 'Reports.aspx/' + methodName,
            contentType: 'application/json',
            data: JSON.stringify({ dateFrom: '', dateTo: '' }),
            success: function (r) {
                var rows = r.d || [];
                if (rows.length === 0) {
                    showToast('No data available for this report.', true);
                    return;
                }
                if (format === 'csv') downloadCSV(rows);
                else if (format === 'pdf') {
                    preloadLogo(function (logoDataUrl) {
                        downloadPDF(rows, customDate, logoDataUrl);
                    });
                }
                else if (format === 'docx') downloadDOCX(rows, customDate);
                showToast(format.toUpperCase() + ' exported — ' + rows.length + ' rows', false);
            },
            error: function () {
                showToast('Failed to fetch data from server.', true);
            }
        });
    }

    function getHeadersFromRow(row) {
        return Object.keys(row);
    }

    function downloadCSV(rows) {
        var headers = getHeadersFromRow(rows[0]);
        var csv = "\uFEFF" + headers.join(',') + '\n';
        rows.forEach(function (r) {
            var vals = headers.map(function (h) {
                return '"' + (r[h] || '').replace(/"/g, '""') + '"';
            });
            csv += vals.join(',') + '\n';
        });
        var blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
        saveAs(blob, currentActiveReportKey + '.csv');
    }

    function downloadPDF(rows, customDate, logoDataUrl) {
        var headers = getHeadersFromRow(rows[0]);
        var body = rows.map(function (r) {
            return headers.map(function (h) { return r[h] || ''; });
        });

        var doc = new jspdf.jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });

        // Header bar
        doc.setFillColor(5, 46, 28);
        doc.rect(0, 0, 297, 22, 'F');

        // Title left
        doc.setTextColor(255, 255, 255);
        doc.setFontSize(13); doc.setFont(undefined, 'bold');
        doc.text('SPAMAST Guidance — ' + currentActiveReportKey.toUpperCase() + ' Report', 14, 10);

        // Logo right (if available)
        if (logoDataUrl) {
            try {
                var pageWidthMM = 297;                       // A4 landscape width
                var headerHeightMM = 25;                     // Height of the dark header bar
                var logoWidthPercent = 25;                   // <-- CHANGE THIS to resize (13 = 13% of page)
                var logoMaxWidthMM = (logoWidthPercent / 100) * pageWidthMM;

                // Get original image dimensions to maintain aspect ratio
                var img = new Image();
                img.src = logoDataUrl;
                var logoWidthMM = logoMaxWidthMM;
                var logoHeightMM = (img.height / img.width) * logoWidthMM;

                // If the logo is taller than the header, scale it down to fit
                if (logoHeightMM > headerHeightMM) {
                    logoHeightMM = headerHeightMM;
                    logoWidthMM = (img.width / img.height) * headerHeightMM;
                }

                // Position from the right edge
                var rightMarginPercent = 3;                  // Distance from right edge as %
                var rightMarginMM = (rightMarginPercent / 100) * pageWidthMM;
                var logoX = pageWidthMM - logoWidthMM - rightMarginMM;
                var logoY = (headerHeightMM - logoHeightMM) / 2;   // Vertically centred in header

                doc.addImage(logoDataUrl, 'PNG', logoX, logoY, logoWidthMM, logoHeightMM);
            } catch (e) { /* ignore if logo fails */ }
        }

        // Sub‑header
        doc.setFontSize(8); doc.setFont(undefined, 'normal');
        doc.text('Generated: ' + customDate + '  |  Total: ' + rows.length + ' rows', 14, 17);

        var widths = COLUMN_WIDTHS[currentActiveReportKey] || headers.map(function () { return 30; });

        doc.autoTable({
            startY: 26,
            head: [headers],
            body: body,
            styles: { fontSize: 8, cellPadding: 3, textColor: [226, 232, 240] },
            headStyles: {
                fillColor: [16, 185, 129], textColor: [255, 255, 255],
                fontStyle: 'bold', halign: 'left'
            },
            alternateRowStyles: { fillColor: [20, 30, 48] },
            bodyStyles: { fillColor: [15, 23, 42] },
            columnStyles: widths.reduce(function (acc, w, i) {
                acc[i] = { cellWidth: w };
                return acc;
            }, {}),
            didDrawPage: function (d) {
                var pg = doc.getNumberOfPages();
                // Footer left: Generated by
                doc.setFontSize(7); doc.setTextColor(100, 116, 139);
                doc.text('Generated by: ' + PREPARED_BY, 14, 205);
                // Footer right: page number
                doc.text('Page ' + d.pageNumber + ' of ' + pg, 283, 205, { align: 'right' });
                doc.text('SPAMAST Guidance Office', 14, 200); // Slightly above
            }
        });

        doc.save(currentActiveReportKey + '.pdf');
    }

    function downloadDOCX(rows, customDate) {
        var headers = getHeadersFromRow(rows[0]);
        var doc = new docx.Document({
            sections: [{
                children: [
                    new docx.Paragraph({
                        text: currentActiveReportKey.toUpperCase() + ' Report',
                        heading: docx.HeadingLevel.HEADING_1
                    }),
                    new docx.Table({
                        rows: [
                            new docx.TableRow({
                                children: headers.map(function (h) {
                                    return new docx.TableCell({
                                        children: [new docx.Paragraph({ text: h, bold: true })]
                                    });
                                })
                            }),
                            ...rows.map(function (r) {
                                return new docx.TableRow({
                                    children: headers.map(function (h) {
                                        return new docx.TableCell({
                                            children: [new docx.Paragraph({ text: r[h] || '' })]
                                        });
                                    })
                                });
                            })
                        ]
                    })
                ]
            }]
        });
        docx.Packer.toBlob(doc).then(function (blob) {
            saveAs(blob, currentActiveReportKey + '.docx');
        });
    }

    function executeNativePrintLayout(reportKey, customDateStr) {
        var card = document.getElementById('rc-' + reportKey);
        if (!card) return;

        card.setAttribute('data-by', PREPARED_BY);
        card.setAttribute('data-date', customDateStr);
        card.classList.add('print-active');

        window.print();

        setTimeout(function () {
            card.classList.remove('print-active');
        }, 800);
    }

    function showToast(msg, isError) {
        var container = document.getElementById('toastWrap');
        var toast = document.createElement('div');
        toast.className = 'toast success';
        if (isError) toast.style.background = '#ef4444';
        toast.innerHTML = '<i class="fa-solid fa-circle-check"></i> ' + msg;
        container.appendChild(toast);
        setTimeout(function () { toast.remove(); }, 3500);
    }
</script>
</asp:Content>
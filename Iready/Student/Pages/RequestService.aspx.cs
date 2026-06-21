using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Web;
using System.Web.Services;
using System.Web.UI;

namespace Iready.Student.Pages
{
    public partial class Counseling : Page
    {
        private const int MaxNotesLength = 4000;

        private static string GetConn() =>
            ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
            ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "student")
                Response.Redirect("~/Login.aspx");
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> SubmitServiceRequest(
            string requestType, string counselingReason, string preferredDate, string notes)
        {
            if (HttpContext.Current.Session["UserID"] == null ||
                HttpContext.Current.Session["Role"]?.ToString() != "student")
                return Fail("Session expired. Please log in again.");

            // Whitelist validation
            var allowedTypes = new List<string> { "counseling", "psych_exam", "internship" };
            if (string.IsNullOrWhiteSpace(requestType) || !allowedTypes.Contains(requestType.Trim().ToLower()))
                return Fail("Invalid service type.");

            string cleanType = requestType.Trim().ToLower();
            string cleanReason = null;

            if (cleanType == "counseling")
            {
                var allowedReasons = new List<string> { "academic", "personal", "career", "other" };
                if (string.IsNullOrWhiteSpace(counselingReason) ||
                    !allowedReasons.Contains(counselingReason.Trim().ToLower()))
                    return Fail("Please select a valid reason for counselling.");
                cleanReason = counselingReason.Trim().ToLower();
            }

            notes = (notes ?? "").Trim();
            if (notes.Length > MaxNotesLength)
                notes = notes.Substring(0, MaxNotesLength);

            object dateParam = DBNull.Value;
            if (!string.IsNullOrWhiteSpace(preferredDate))
            {
                if (!DateTime.TryParse(preferredDate, out var parsedDate))
                    return Fail("Invalid date format.");
                if (parsedDate.Date < DateTime.Today)
                    return Fail("Preferred date cannot be in the past.");
                dateParam = parsedDate.Date;
            }

            int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();

                    // Insert into unified requests table
                    const string sql = @"
                        INSERT INTO requests
                            (user_id, request_type, counseling_reason, preferred_date, notes, status, submitted_at)
                        VALUES
                            (@uid, @type, @reason, @date, @notes, 'pending', NOW())";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@type", cleanType);
                        cmd.Parameters.AddWithValue("@reason", (object)cleanReason ?? DBNull.Value);
                        cmd.Parameters.AddWithValue("@date", dateParam);
                        cmd.Parameters.AddWithValue("@notes", notes);
                        cmd.ExecuteNonQuery();
                    }

                    // Notify all active guidance staff
                    string label = cleanType == "counseling" ? "Counseling Session" :
                                   cleanType == "psych_exam" ? "Psychological Examination" :
                                   "Internship Mapping";

                    const string notifySql = @"
                        INSERT INTO notifications (user_id, title, message, type, is_read, created_at)
                        SELECT user_id, 'New Service Request',
                               CONCAT('A new ', @label, ' request has been submitted and requires review.'),
                               'schedule', 0, NOW()
                        FROM users
                        WHERE role = 'guidance' AND status = 'active'";

                    using (var cmd = new MySqlCommand(notifySql, conn))
                    {
                        cmd.Parameters.AddWithValue("@label", label);
                        cmd.ExecuteNonQuery();
                    }
                }

                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return Fail("Unable to submit request. Please try again later. (" + ex.Message + ")");
            }
        }

        private static Dictionary<string, object> Fail(string msg) =>
            new Dictionary<string, object> { { "success", false }, { "error", msg } };
    }
}
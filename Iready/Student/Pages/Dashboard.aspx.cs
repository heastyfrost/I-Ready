using Iready.Guidance.Pages;
using Iready.Shared;
using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Web.Services;
using System.Web.UI;
namespace Iready.Student.Pages
{
    public partial class Dashboard : Page
    {
        // ADD THESE 4 LINES HERE TO FIX THE CONTEXT ERRORS:
        protected global::System.Web.UI.WebControls.Label lblStudentName;
        protected global::System.Web.UI.WebControls.Label lblStatusBadge;
        protected global::System.Web.UI.WebControls.Literal litFeedbackText;
        protected global::System.Web.UI.WebControls.Button btnOpenRequest;

        private static string GetConn() =>
            System.Configuration.ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
            ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Security verification framework check
            if (Session["Role"] == null || Session["Role"].ToString() != "student")
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Assign greeting strings initialized at safe state
                lblStudentName.Text = Session["FullName"]?.ToString() ?? "Student";

                // Read and initialize real-time contextual database parameters onto layout controls
                RenderStudentClearanceDetails();
            }
        }

        private void RenderStudentClearanceDetails()
        {
            if (Session["UserID"] == null) return;
            int userId = Convert.ToInt32(Session["UserID"]);

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    string sql = "SELECT assessment_status, feedback_narrative FROM users WHERE user_id = @uid";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string status = reader["assessment_status"]?.ToString() ?? "PENDING";
                                string narrative = reader["feedback_narrative"]?.ToString() ?? "";

                                // Dynamically override UI CSS Classes based on Database record configurations
                                if (status.Equals("READY", StringComparison.OrdinalIgnoreCase) || status.Equals("APPROVED", StringComparison.OrdinalIgnoreCase) || status.Equals("CLEARED", StringComparison.OrdinalIgnoreCase))
                                {
                                    lblStatusBadge.Text = "Cleared / Ready";
                                    lblStatusBadge.CssClass = "status-badge ready";
                                }
                                else
                                {
                                    lblStatusBadge.Text = "Pending Result";
                                    lblStatusBadge.CssClass = "status-badge pending";
                                }

                                if (!string.IsNullOrWhiteSpace(narrative))
                                {
                                    litFeedbackText.Text = narrative;
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception)
            {
                // Handled gracefully to prevent display faults during compilation pipeline errors
                lblStatusBadge.Text = "Status Unavailable";
                lblStatusBadge.CssClass = "status-badge pending";
            }
        }

        protected void btnOpenRequest_Click(object sender, EventArgs e)
        {
            Response.Redirect("RequestSchedule.aspx");
        }

        // ==========================================
        // ENDPOINTS REQUESTED BY STUDENT MASTER UI
        // ==========================================

        [WebMethod(EnableSession = true)]
        public static int GetUnreadNotificationCount()
        {
            if (System.Web.HttpContext.Current.Session["UserID"] == null) return 0;
            int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    // Assumes a notifications column template framework mapping
                    string sql = "SELECT COUNT(*) FROM notifications WHERE user_id = @uid AND is_read = 0";
                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        return Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }
            }
            catch
            {
                return 0; // Soft fallback value handles configuration changes seamlessly
            }
        }

        [WebMethod(EnableSession = true)]
        public static void KeepSessionAlive()
        {
            // Empty method interceptor keeps background runtime engines verified and authenticated
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> GetDashboardData()
        {
            var result = new Dictionary<string, object>();
            if (System.Web.HttpContext.Current.Session["UserID"] == null)
                return new Dictionary<string, object> { { "error", "Unauthorized" } };

            int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    string sqlStatus = "SELECT assessment_status, feedback_narrative FROM users WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(sqlStatus, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        using (var r = cmd.ExecuteReader())
                        {
                            if (r.Read())
                            {
                                result["status"] = r["assessment_status"].ToString();
                                result["narrative"] = r["feedback_narrative"]?.ToString() ?? "Waiting for evaluation...";
                            }
                        }
                    }

                    string sqlNext = @"SELECT assigned_date, assigned_time FROM schedule_requests 
                                     WHERE user_id = @uid AND status = 'approved' 
                                     AND assigned_date >= CURDATE() ORDER BY assigned_date ASC LIMIT 1";
                    using (var cmd = new MySqlCommand(sqlNext, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var res = cmd.ExecuteScalar();
                        result["nextAppointment"] = (res != null) ? res.ToString() : "No upcoming appointments";
                    }
                }
            }
            catch (Exception ex) { result["error"] = ex.Message; }
            return result;
        }
    }
}
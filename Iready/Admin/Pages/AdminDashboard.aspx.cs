using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Admin.Pages
{
    public partial class AdminDashboard : System.Web.UI.Page
    {
        private readonly string _conn = "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        // ──────────────────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            // Session guard — Admin only
            if (Session["Role"] == null || Session["Role"].ToString() != "admin")
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            if (!IsPostBack)
            {
                LoadSummaryCards();
                LoadStudentLogs();          // Default tab on first load
            }
        }

        // ──────────────────────────────────────────────────────────────────
        // SUMMARY CARDS
        // ──────────────────────────────────────────────────────────────────
        private void LoadSummaryCards()
        {
            try
            {
                using (var conn = new MySqlConnection(_conn))
                {
                    conn.Open();

                    // Total registered students
                    lblTotalStudents.Text = Scalar(conn,
                        "SELECT COUNT(*) FROM users WHERE Role = 'Student'");

                    // Pending schedule requests (Queue Requests card)
                    lblPendingRequests.Text = Scalar(conn,
                        "SELECT COUNT(*) FROM schedule_requests WHERE Status = 'Pending'");

                    // Total assessments completed (Evaluations Run card)
                    lblTotalAssessments.Text = Scalar(conn,
                        "SELECT COUNT(*) FROM assessment_results");

                    // Psychologically Ready (Status: Stable card)
                    lblPsychReady.Text = Scalar(conn,
                        "SELECT COUNT(*) FROM assessment_results WHERE Classification = 'Psychologically Ready'");

                    // Needs Intervention (Intervention Triggers card)
                    lblNeedsIntervention.Text = Scalar(conn,
                        "SELECT COUNT(*) FROM assessment_results WHERE Classification = 'Needs Intervention'");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("LoadSummaryCards error: " + ex.Message);
            }
        }

        // ──────────────────────────────────────────────────────────────────
        // TAB SWITCHING
        // ──────────────────────────────────────────────────────────────────
        protected void btnStudentTab_Click(object sender, EventArgs e)
        {
            mvAuditLogs.ActiveViewIndex = 0;
            btnStudentTab.CssClass = "nav-link active";
            btnGuidanceTab.CssClass = "nav-link";
            LoadStudentLogs();
        }

        protected void btnGuidanceTab_Click(object sender, EventArgs e)
        {
            mvAuditLogs.ActiveViewIndex = 1;
            btnStudentTab.CssClass = "nav-link";
            btnGuidanceTab.CssClass = "nav-link active";
            LoadGuidanceLogs();
        }

        // ──────────────────────────────────────────────────────────────────
        // AUDIT LOG — STUDENT
        // Columns needed by GridView: Timestamp, Username, SchoolID, Action, IPAddress
        // ──────────────────────────────────────────────────────────────────
        private void LoadStudentLogs()
        {
            try
            {
                using (var conn = new MySqlConnection(_conn))
                {
                    conn.Open();

                    string sql = @"
                        SELECT  al.Timestamp,
                                u.FullName  AS Username,
                                u.SchoolID,
                                al.Action,
                                al.IPAddress
                        FROM    audit_logs al
                        JOIN    users u ON al.UserID = u.UserID
                        WHERE   al.UserRole = 'Student'
                        ORDER   BY al.Timestamp DESC
                        LIMIT   200";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        var adapter = new MySqlDataAdapter(cmd);
                        var dt = new DataTable();
                        adapter.Fill(dt);
                        gvStudentLogs.DataSource = dt;
                        gvStudentLogs.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("LoadStudentLogs error: " + ex.Message);
            }
        }

        // ──────────────────────────────────────────────────────────────────
        // AUDIT LOG — GUIDANCE STAFF
        // Columns needed by GridView: Timestamp, Username, Action, Details
        // ──────────────────────────────────────────────────────────────────
        private void LoadGuidanceLogs()
        {
            try
            {
                using (var conn = new MySqlConnection(_conn))
                {
                    conn.Open();

                    string sql = @"
                        SELECT  al.Timestamp,
                                u.FullName  AS Username,
                                al.Action,
                                al.Details
                        FROM    audit_logs al
                        JOIN    users u ON al.UserID = u.UserID
                        WHERE   al.UserRole = 'Guidance'
                        ORDER   BY al.Timestamp DESC
                        LIMIT   200";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        var adapter = new MySqlDataAdapter(cmd);
                        var dt = new DataTable();
                        adapter.Fill(dt);
                        gvGuidanceLogs.DataSource = dt;
                        gvGuidanceLogs.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("LoadGuidanceLogs error: " + ex.Message);
            }
        }

        // ──────────────────────────────────────────────────────────────────
        // HELPER — scalar COUNT query
        // ──────────────────────────────────────────────────────────────────
        private string Scalar(MySqlConnection conn, string sql)
        {
            using (var cmd = new MySqlCommand(sql, conn))
            {
                object result = cmd.ExecuteScalar();
                return result != null ? result.ToString() : "0";
            }
        }
    }
}
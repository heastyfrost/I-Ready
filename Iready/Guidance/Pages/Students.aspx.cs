using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Guidance.Pages
{
    public partial class Students : System.Web.UI.Page
    {
        private static string GetConn() =>
            ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
            ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";


        // ─────────────────────────────────────────────────────────────────────
        // Page Load — role guard
        // ─────────────────────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        // ─────────────────────────────────────────────────────────────────────
        // 1. GetAllStudents
        //    Returns every student row the page needs on first load.
        //    All filtering/searching is done client-side for instant UX.
        //    Returns a typed list so serialisation is clean and predictable.
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static List<object> GetAllStudents()
        {
            var list = new List<object>();

            using (var conn = new MySqlConnection(GetConn()))
            {
                const string sql = @"
                    SELECT  school_id,
                            full_name,
                            program,
                            year_level,
                            email,
                            COALESCE(assessment_status, 'pending') AS assessment_status,
                            COALESCE(status, 'active')             AS account_status
                    FROM    users
                    WHERE   role = 'student'
                    ORDER BY full_name ASC";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    conn.Open();
                    using (var r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            list.Add(new
                            {
                                school_id = r["school_id"].ToString(),
                                full_name = r["full_name"].ToString(),
                                program = r["program"] != DBNull.Value ? r["program"].ToString() : "",
                                year_level = r["year_level"] != DBNull.Value ? r["year_level"].ToString() : "",
                                email = r["email"] != DBNull.Value ? r["email"].ToString() : "",
                                assessment_status = r["assessment_status"].ToString(),
                                account_status = r["account_status"].ToString()
                            });
                        }
                    }
                }
            }
            return list;
        }

        // ─────────────────────────────────────────────────────────────────────
        // 2. UpdateStudentStatus
        //    Updates assessment_status and/or account_status for one student.
        //    Both fields are optional — only updates what is provided.
        //    Whitelist validation prevents garbage values reaching the DB.
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static object UpdateStudentStatus(string schoolId, string assessmentStatus, string accountStatus)
        {
            if (string.IsNullOrWhiteSpace(schoolId))
                return new { Success = false, Message = "School ID is required." };

            // Whitelists — only known values accepted
            var validAssess = new HashSet<string> { "pending", "ready", "counseling" };
            var validAcct = new HashSet<string> { "active", "inactive" };

            bool updateAssess = !string.IsNullOrWhiteSpace(assessmentStatus) && validAssess.Contains(assessmentStatus.ToLower());
            bool updateAcct = !string.IsNullOrWhiteSpace(accountStatus) && validAcct.Contains(accountStatus.ToLower());

            if (!updateAssess && !updateAcct)
                return new { Success = false, Message = "No valid status values provided." };

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    // Build SET clause dynamically — only touch columns that were sent
                    var setParts = new List<string>();
                    if (updateAssess) setParts.Add("assessment_status = @Assess");
                    if (updateAcct) setParts.Add("status = @Acct");

                    string sql = "UPDATE users SET " + string.Join(", ", setParts)
                               + " WHERE school_id = @SchoolId AND role = 'student'";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        if (updateAssess) cmd.Parameters.AddWithValue("@Assess", assessmentStatus.ToLower());
                        if (updateAcct) cmd.Parameters.AddWithValue("@Acct", accountStatus.ToLower());
                        cmd.Parameters.AddWithValue("@SchoolId", schoolId);

                        conn.Open();
                        int rows = cmd.ExecuteNonQuery();

                        if (rows == 0)
                            return new { Success = false, Message = "Student not found." };
                    }
                }
                return new { Success = true, Message = "Status updated." };
            }
            catch (Exception ex)
            {
                // Log ex to your preferred logger here
                return new { Success = false, Message = "Database error: " + ex.Message };
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // 3. GetStudentConcerns
        //    Fetches counseling concern records for one student.
        //    Assumes a table: guidance_concerns(school_id, concern_type, notes, created_at)
        //    Returns empty list (not null) if no records exist — safe for the frontend.
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static List<object> GetStudentConcerns(string schoolId)
        {
            var list = new List<object>();

            if (string.IsNullOrWhiteSpace(schoolId))
                return list;

            using (var conn = new MySqlConnection(GetConn()))
            {
                const string sql = @"
                    SELECT  concern_type,
                            notes,
                            created_at
                    FROM    guidance_concerns
                    WHERE   school_id = @SchoolId
                    ORDER BY created_at DESC
                    LIMIT   20";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@SchoolId", schoolId);

                    conn.Open();
                    using (var r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            list.Add(new
                            {
                                Type = r["concern_type"] != DBNull.Value
                                    ? r["concern_type"].ToString()
                                    : "General",
                                Note = r["notes"] != DBNull.Value
                                    ? r["notes"].ToString()
                                    : "",
                                Date = r["created_at"] != DBNull.Value
                                    ? Convert.ToDateTime(r["created_at"]).ToString("MMM dd, yyyy")
                                    : "—"
                            });
                        }
                    }
                }
            }
            return list;
        }
    }
}

using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Guidance.Pages
{
    public partial class Overview : System.Web.UI.Page
    {
            private static string GetConn() =>
                System.Configuration.ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
                ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        // ── Summary cards ────────────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, int> GetOverviewStats()
        {
            var result = new Dictionary<string, int>
            {
                { "totalStudents",      0 },
                { "pendingAssessments", 0 },
                { "passedAssessments",  0 },
                { "failedAssessments",  0 }
            };

            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT
                        COUNT(*) AS total,
                        SUM(CASE WHEN assessment_status IS NULL
                                   OR assessment_status = 'pending' THEN 1 ELSE 0 END) AS pending,
                        SUM(CASE WHEN assessment_status = 'ready'      THEN 1 ELSE 0 END) AS ready,
                        SUM(CASE WHEN assessment_status = 'counseling' THEN 1 ELSE 0 END) AS counseling
                    FROM users
                    WHERE role = 'student' AND status = 'active'";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var rdr = cmd.ExecuteReader())
                {
                    if (rdr.Read())
                    {
                        result["totalStudents"] = Convert.ToInt32(rdr["total"]);
                        result["pendingAssessments"] = Convert.ToInt32(rdr["pending"]);
                        result["passedAssessments"] = Convert.ToInt32(rdr["ready"]);
                        result["failedAssessments"] = Convert.ToInt32(rdr["counseling"]);
                    }
                }
            }
            return result;
        }

        // ── Program breakdown (bar chart + table) ───────────────────
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, object>> GetProgramBreakdown()
        {
            var list = new List<Dictionary<string, object>>();

            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT
                        program,
                        COUNT(*)                                                          AS total,
                        SUM(CASE WHEN assessment_status = 'ready'      THEN 1 ELSE 0 END) AS ready,
                        SUM(CASE WHEN assessment_status = 'counseling' THEN 1 ELSE 0 END) AS needs,
                        SUM(CASE WHEN assessment_status IS NULL
                                   OR assessment_status = 'pending'    THEN 1 ELSE 0 END) AS pending
                    FROM users
                    WHERE role = 'student' AND status = 'active'
                      AND program IS NOT NULL AND program <> ''
                    GROUP BY program
                    ORDER BY program ASC";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var rdr = cmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        list.Add(new Dictionary<string, object>
                        {
                            ["program"] = rdr["program"].ToString(),
                            ["total"] = Convert.ToInt32(rdr["total"]),
                            ["ready"] = Convert.ToInt32(rdr["ready"]),
                            ["needs"] = Convert.ToInt32(rdr["needs"]),
                            ["pending"] = Convert.ToInt32(rdr["pending"])
                        });
                    }
                }
            }
            return list;
        }

        // ── Monthly trend (line chart) ───────────────────────────────
        // Shows how many students were classified Ready vs Needs Intervention
        // per month based on when their psych_scores record was created.
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> GetTrendsData()
        {
            var labels = new List<string>();
            var ready = new List<int>();
            var needs = new List<int>();

            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();

                for (int i = 5; i >= 0; i--)
                {
                    var month = DateTime.Now.AddMonths(-i);
                    labels.Add(month.ToString("MMM yyyy"));

                    // Count students whose score was encoded in that month
                    // and whose current classification is ready
                    string qReady = @"
                        SELECT COUNT(*)
                        FROM psych_scores ps
                        JOIN users u ON ps.user_id = u.user_id
                        WHERE u.assessment_status = 'ready'
                          AND MONTH(ps.created_at) = @m
                          AND YEAR(ps.created_at)  = @y";

                    string qNeeds = @"
                        SELECT COUNT(*)
                        FROM psych_scores ps
                        JOIN users u ON ps.user_id = u.user_id
                        WHERE u.assessment_status = 'counseling'
                          AND MONTH(ps.created_at) = @m
                          AND YEAR(ps.created_at)  = @y";

                    using (var cmd = new MySqlCommand(qReady, conn))
                    {
                        cmd.Parameters.AddWithValue("@m", month.Month);
                        cmd.Parameters.AddWithValue("@y", month.Year);
                        ready.Add(Convert.ToInt32(cmd.ExecuteScalar()));
                    }

                    using (var cmd = new MySqlCommand(qNeeds, conn))
                    {
                        cmd.Parameters.AddWithValue("@m", month.Month);
                        cmd.Parameters.AddWithValue("@y", month.Year);
                        needs.Add(Convert.ToInt32(cmd.ExecuteScalar()));
                    }
                }
            }

            return new Dictionary<string, object>
            {
                ["labels"] = labels,
                ["ready"] = ready,
                ["needs"] = needs
            };
        }

        // ── Kept from original — still used if needed elsewhere ──────
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> GetRecentRequests()
        {
            var list = new List<Dictionary<string, string>>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT sr.request_id, u.full_name AS student_name, u.school_id,
                           sr.request_type,
                           DATE_FORMAT(sr.submitted_at, '%b %d, %Y') AS submitted_at
                    FROM schedule_requests sr
                    JOIN users u ON sr.user_id = u.user_id
                    WHERE sr.status = 'pending'
                    ORDER BY sr.submitted_at DESC
                    LIMIT 5";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var rdr = cmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        list.Add(new Dictionary<string, string>
                        {
                            ["request_id"] = rdr["request_id"].ToString(),
                            ["student_name"] = rdr["student_name"].ToString(),
                            ["school_id"] = rdr["school_id"].ToString(),
                            ["request_type"] = rdr["request_type"].ToString(),
                            ["submitted_at"] = rdr["submitted_at"].ToString()
                        });
                    }
                }
            }
            return list;
        }

        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> GetRecentActivity()
        {
            var list = new List<Dictionary<string, string>>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    (SELECT 'schedule' AS type,
                            CONCAT(u.full_name, '''s schedule request was ', sr.status) AS message,
                            DATE_FORMAT(sr.updated_at, '%b %d, %h:%i %p') AS time
                     FROM schedule_requests sr
                     JOIN users u ON sr.user_id = u.user_id
                     WHERE sr.status IN ('approved','rejected')
                     ORDER BY sr.updated_at DESC LIMIT 5)
                    UNION ALL
                    (SELECT 'score' AS type,
                            CONCAT('Scores encoded for ', u.full_name) AS message,
                            DATE_FORMAT(ps.created_at, '%b %d, %h:%i %p') AS time
                     FROM psych_scores ps
                     JOIN users u ON ps.user_id = u.user_id
                     ORDER BY ps.created_at DESC LIMIT 5)
                    ORDER BY time DESC
                    LIMIT 8";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var rdr = cmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        list.Add(new Dictionary<string, string>
                        {
                            ["type"] = rdr["type"].ToString(),
                            ["message"] = rdr["message"].ToString(),
                            ["time"] = rdr["time"].ToString()
                        });
                    }
                }
            }
            return list;
        }
    }
}

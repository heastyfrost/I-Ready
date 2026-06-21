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
    public partial class AssessmentResults : System.Web.UI.Page
    {
            private static string GetConn() =>
                System.Configuration.ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
                ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        // ── Main table ──────────────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> GetAllResults()
        {
            var list = new List<Dictionary<string, string>>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT u.full_name AS student_name,
                           u.school_id,
                           u.program,
                           COALESCE(u.assessment_status, 'pending') AS status,
                           ps.processed_by,
                           DATE_FORMAT(ps.processed_at, '%b %d, %Y') AS processed_at,
                           ps.remarks
                    FROM users u
                    LEFT JOIN psych_scores ps ON ps.user_id = u.user_id
                    WHERE u.role = 'student'
                    ORDER BY u.full_name ASC";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var rdr = cmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        list.Add(new Dictionary<string, string>
                        {
                            ["student_name"] = rdr["student_name"]?.ToString() ?? "",
                            ["school_id"] = rdr["school_id"]?.ToString() ?? "",
                            ["program"] = rdr["program"]?.ToString() ?? "",
                            ["status"] = rdr["status"]?.ToString() ?? "pending",
                            ["processed_by"] = rdr["processed_by"] != DBNull.Value ? rdr["processed_by"].ToString() : "",
                            ["processed_at"] = rdr["processed_at"] != DBNull.Value ? rdr["processed_at"].ToString() : "",
                            ["remarks"] = rdr["remarks"] != DBNull.Value ? rdr["remarks"].ToString() : ""
                        });
                    }
                }
            }
            return list;
        }

        // ── EQ & Personality result ──────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, string> GetEqResult(string schoolId)
        {
            var d = new Dictionary<string, string>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT u.full_name,
                           CONCAT(u.program, ' ', COALESCE(u.year_level, '')) AS course_year,
                           ps.eq_test_date,
                           ps.personality_test_date,
                           ps.eq_intra,  ps.eq_inter,  ps.eq_stress,
                           ps.eq_adapt,  ps.eq_total,  ps.eq_mood,  ps.eq_pos,
                           ps.pd_originality,        ps.pd_rule_consciousness,
                           ps.pd_openness_to_change, ps.pd_assertiveness,
                           ps.pd_social_confidence,  ps.pd_empathy,
                           ps.pd_communicativeness,  ps.pd_independence,
                           ps.pd_rationality,        ps.pd_competitiveness,
                           ps.pd_conscientiousness,  ps.pd_perfectionism,
                           ps.pd_decisiveness,       ps.pd_apprehension,
                           ps.bf_creativity,    ps.bf_agreeableness,
                           ps.bf_achievement,   ps.bf_extroversion,
                           ps.bf_resilience
                    FROM users u
                    LEFT JOIN psych_scores ps ON ps.user_id = u.user_id
                    WHERE u.school_id = @sid AND u.role = 'student'
                    LIMIT 1";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@sid", schoolId);
                    using (var rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            d["student_name"] = rdr["full_name"]?.ToString() ?? "";
                            d["course_year"] = rdr["course_year"]?.ToString().Trim() ?? "";

                            d["eq_test_date"] = rdr["eq_test_date"] != DBNull.Value
                                ? Convert.ToDateTime(rdr["eq_test_date"]).ToString("MMM dd, yyyy") : "";
                            d["personality_test_date"] = rdr["personality_test_date"] != DBNull.Value
                                ? Convert.ToDateTime(rdr["personality_test_date"]).ToString("MMM dd, yyyy") : "";

                            // EQ scales
                            foreach (var col in new[] {
                                "eq_intra","eq_inter","eq_stress","eq_adapt","eq_total","eq_mood","eq_pos" })
                                d[col] = rdr[col] != DBNull.Value ? rdr[col].ToString() : "";

                            // Primary dimensions
                            foreach (var col in new[] {
                                "pd_originality","pd_rule_consciousness","pd_openness_to_change",
                                "pd_assertiveness","pd_social_confidence","pd_empathy",
                                "pd_communicativeness","pd_independence","pd_rationality",
                                "pd_competitiveness","pd_conscientiousness","pd_perfectionism",
                                "pd_decisiveness","pd_apprehension" })
                                d[col] = rdr[col] != DBNull.Value ? rdr[col].ToString() : "";

                            // Big Five
                            foreach (var col in new[] {
                                "bf_creativity","bf_agreeableness","bf_achievement",
                                "bf_extroversion","bf_resilience" })
                                d[col] = rdr[col] != DBNull.Value ? rdr[col].ToString() : "";
                        }
                    }
                }
            }
            return d;
        }

        // ── Mental Ability result ────────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, string> GetMentalAbilityResult(string schoolId)
        {
            var d = new Dictionary<string, string>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT u.full_name,
                           CONCAT(u.program, ' ', COALESCE(u.year_level, '')) AS course_year,
                           ps.mental_test_date,
                           ps.ma_raw_score,
                           ps.ma_percentile,
                           ps.ma_verbal_interpretation
                    FROM users u
                    LEFT JOIN psych_scores ps ON ps.user_id = u.user_id
                    WHERE u.school_id = @sid AND u.role = 'student'
                    LIMIT 1";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@sid", schoolId);
                    using (var rdr = cmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            d["student_name"] = rdr["full_name"]?.ToString() ?? "";
                            d["course_year"] = rdr["course_year"]?.ToString().Trim() ?? "";
                            d["test_date"] = rdr["mental_test_date"] != DBNull.Value
                                ? Convert.ToDateTime(rdr["mental_test_date"]).ToString("MMM dd, yyyy") : "";
                            d["raw_score"] = rdr["ma_raw_score"] != DBNull.Value ? rdr["ma_raw_score"].ToString() : "";
                            d["percentile"] = rdr["ma_percentile"] != DBNull.Value ? rdr["ma_percentile"].ToString() : "";
                            d["verbal_interpretation"] = rdr["ma_verbal_interpretation"] != DBNull.Value ? rdr["ma_verbal_interpretation"].ToString() : "";
                        }
                    }
                }
            }
            return d;
        }

        // ── Update status + remarks ──────────────────────────────────
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> UpdateAssessment(string schoolId, string status, string remarks)
        {
            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();

                    string sql1 = "UPDATE users SET assessment_status = @status WHERE school_id = @sid AND role = 'student'";
                    using (var cmd = new MySqlCommand(sql1, conn))
                    {
                        cmd.Parameters.AddWithValue("@status", status);
                        cmd.Parameters.AddWithValue("@sid", schoolId);
                        cmd.ExecuteNonQuery();
                    }

                    string sql2 = @"
                        UPDATE psych_scores
                        SET remarks = @remarks, processed_at = NOW()
                        WHERE user_id = (SELECT user_id FROM users WHERE school_id = @sid)";
                    using (var cmd = new MySqlCommand(sql2, conn))
                    {
                        cmd.Parameters.AddWithValue("@remarks", remarks);
                        cmd.Parameters.AddWithValue("@sid", schoolId);
                        cmd.ExecuteNonQuery();
                    }
                }
                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return new Dictionary<string, object> { { "success", false }, { "error", ex.Message } };
            }
        }
    }
}
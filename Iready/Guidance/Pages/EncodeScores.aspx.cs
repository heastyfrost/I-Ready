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
    public partial class EncodeScores : System.Web.UI.Page
    {
        // Read connection ONCE from Web.config
        private static string GetConn() =>
            ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
            ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        // ── Student search (now with error handling) ──────────────────────
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> SearchStudents(string query)
        {
            var results = new List<Dictionary<string, string>>();
            if (string.IsNullOrWhiteSpace(query) || query.Length < 2)
                return results;

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    string sql = @"
                SELECT u.user_id, u.school_id, u.full_name, u.program, u.year_level,
                       MIN(r.request_id) AS request_id
                FROM users u
                INNER JOIN requests r ON r.user_id = u.user_id
                WHERE LOWER(TRIM(r.status)) = 'scheduled'
                  AND r.is_encoded = 0
                  AND r.request_type = 'psych_exam'
                  AND u.role = 'student'
                  AND u.status = 'active'
                  AND (u.full_name LIKE @q OR u.school_id LIKE @q)
                GROUP BY u.user_id
                ORDER BY u.full_name
                LIMIT 15";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@q", "%" + query + "%");
                        using (var rdr = cmd.ExecuteReader())
                        {
                            while (rdr.Read())
                            {
                                results.Add(new Dictionary<string, string>
                                {
                                    ["user_id"] = rdr["user_id"].ToString(),
                                    ["school_id"] = rdr["school_id"].ToString(),
                                    ["full_name"] = rdr["full_name"].ToString(),
                                    ["program"] = rdr["program"] != DBNull.Value ? rdr["program"].ToString() : "",
                                    ["year_level"] = rdr["year_level"] != DBNull.Value ? rdr["year_level"].ToString() : "",
                                    ["request_id"] = rdr["request_id"].ToString()
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("SearchStudents error: " + ex.Message);
            }

            return results;
        }

        // ── Save scores & mark request as encoded ────────────────────────
        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> SaveStudentScores(ScorePayload data)
        {
            try
            {
                if (data == null) return Fail("No data received.");

                string processedBy = HttpContext.Current.Session["FullName"]?.ToString() ?? "Guidance";

                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();

                    int userId;
                    using (var cmd = new MySqlCommand(
                        "SELECT user_id FROM users WHERE school_id = @sid AND role = 'student' LIMIT 1", conn))
                    {
                        cmd.Parameters.AddWithValue("@sid", data.schoolId);
                        var res = cmd.ExecuteScalar();
                        if (res == null) return Fail("Student not found.");
                        userId = Convert.ToInt32(res);
                    }

                    // Guard: must have a scheduled, not-yet-encoded psych_exam request
                    int requestId;
                    using (var cmd = new MySqlCommand(@"
    SELECT MIN(request_id)
    FROM requests
    WHERE user_id = @uid
      AND LOWER(TRIM(status)) = 'scheduled'
      AND is_encoded = 0
      AND request_type = 'psych_exam'
    LIMIT 1", conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var res = cmd.ExecuteScalar();
                        if (res == null)
                            return Fail("This student has no scheduled psychological exam pending encoding. " +
                                         "A new schedule request must be submitted and scheduled before scores can be encoded.");
                        requestId = Convert.ToInt32(res);
                    }

                    // ── Score calculations ──────────────────────────────
                    string maVerbal = GetVerbalInterpretation(data.maScore);
                    string eqIntra = GetEqLevel(data.eq_intra);
                    string eqInter = GetEqLevel(data.eq_inter);
                    string eqStress = GetEqLevel(data.eq_stress);
                    string eqAdapt = GetEqLevel(data.eq_adapt);
                    string eqMood = GetEqLevel(data.eq_mood);
                    string eqPos = GetEqLevel(data.eq_pos);
                    string eqTotal = GetEqLevel(data.eq_total);

                    string upsert = @"
                        INSERT INTO psych_scores (
                            user_id,
                            mental_test_date, ma_raw_score, ma_percentile, ma_verbal_interpretation,
                            eq_test_date, eq_intra, eq_inter, eq_stress, eq_adapt, eq_mood, eq_pos, eq_total,
                            personality_test_date,
                            pd_originality, pd_rule_consciousness, pd_openness_to_change,
                            pd_assertiveness, pd_social_confidence, pd_empathy, pd_communicativeness,
                            pd_independence, pd_rationality, pd_competitiveness, pd_conscientiousness,
                            pd_perfectionism, pd_decisiveness, pd_apprehension,
                            bf_creativity, bf_agreeableness, bf_achievement, bf_extroversion, bf_resilience,
                            overall_result, remarks, processed_by, processed_at, created_at
                        ) VALUES (
                            @uid,
                            @maDate, @maRaw, @maPct, @maVerbal,
                            @eqDate, @eqIntra, @eqInter, @eqStress, @eqAdapt, @eqMood, @eqPos, @eqTotal,
                            @pdDate,
                            @pdOrig, @pdRule, @pdOpen, @pdAssert, @pdSocial, @pdEmpathy, @pdComm,
                            @pdIndep, @pdRat, @pdComp, @pdConsc, @pdPerf, @pdDec, @pdApp,
                            @bfCreat, @bfAgree, @bfAchieve, @bfExtro, @bfResil,
                            @overall, @remarks, @processedBy, NOW(), NOW()
                        )
                        ON DUPLICATE KEY UPDATE
                            mental_test_date = @maDate, ma_raw_score = @maRaw,
                            ma_percentile = @maPct, ma_verbal_interpretation = @maVerbal,
                            eq_test_date = @eqDate, eq_intra = @eqIntra, eq_inter = @eqInter,
                            eq_stress = @eqStress, eq_adapt = @eqAdapt, eq_mood = @eqMood,
                            eq_pos = @eqPos, eq_total = @eqTotal,
                            personality_test_date = @pdDate,
                            pd_originality = @pdOrig, pd_rule_consciousness = @pdRule,
                            pd_openness_to_change = @pdOpen, pd_assertiveness = @pdAssert,
                            pd_social_confidence = @pdSocial, pd_empathy = @pdEmpathy,
                            pd_communicativeness = @pdComm, pd_independence = @pdIndep,
                            pd_rationality = @pdRat, pd_competitiveness = @pdComp,
                            pd_conscientiousness = @pdConsc, pd_perfectionism = @pdPerf,
                            pd_decisiveness = @pdDec, pd_apprehension = @pdApp,
                            bf_creativity = @bfCreat, bf_agreeableness = @bfAgree,
                            bf_achievement = @bfAchieve, bf_extroversion = @bfExtro,
                            bf_resilience = @bfResil,
                            overall_result = @overall, remarks = @remarks,
                            processed_by = @processedBy, processed_at = NOW()";

                    using (var cmd = new MySqlCommand(upsert, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@maDate", NullIfEmpty(data.maDate));
                        cmd.Parameters.AddWithValue("@maRaw", NullIfEmptyInt(data.maScore));
                        cmd.Parameters.AddWithValue("@maPct", GetPercentileLabel(data.maScore));
                        cmd.Parameters.AddWithValue("@maVerbal", maVerbal);
                        cmd.Parameters.AddWithValue("@eqDate", NullIfEmpty(data.eqDate));
                        cmd.Parameters.AddWithValue("@eqIntra", eqIntra);
                        cmd.Parameters.AddWithValue("@eqInter", eqInter);
                        cmd.Parameters.AddWithValue("@eqStress", eqStress);
                        cmd.Parameters.AddWithValue("@eqAdapt", eqAdapt);
                        cmd.Parameters.AddWithValue("@eqMood", eqMood);
                        cmd.Parameters.AddWithValue("@eqPos", eqPos);
                        cmd.Parameters.AddWithValue("@eqTotal", eqTotal);
                        cmd.Parameters.AddWithValue("@pdDate", NullIfEmpty(data.pdDate));
                        cmd.Parameters.AddWithValue("@pdOrig", data.pd_originality ?? "");
                        cmd.Parameters.AddWithValue("@pdRule", data.pd_rule_consciousness ?? "");
                        cmd.Parameters.AddWithValue("@pdOpen", data.pd_openness_to_change ?? "");
                        cmd.Parameters.AddWithValue("@pdAssert", data.pd_assertiveness ?? "");
                        cmd.Parameters.AddWithValue("@pdSocial", data.pd_social_confidence ?? "");
                        cmd.Parameters.AddWithValue("@pdEmpathy", data.pd_empathy ?? "");
                        cmd.Parameters.AddWithValue("@pdComm", data.pd_communicativeness ?? "");
                        cmd.Parameters.AddWithValue("@pdIndep", data.pd_independence ?? "");
                        cmd.Parameters.AddWithValue("@pdRat", data.pd_rationality ?? "");
                        cmd.Parameters.AddWithValue("@pdComp", data.pd_competitiveness ?? "");
                        cmd.Parameters.AddWithValue("@pdConsc", data.pd_conscientiousness ?? "");
                        cmd.Parameters.AddWithValue("@pdPerf", data.pd_perfectionism ?? "");
                        cmd.Parameters.AddWithValue("@pdDec", data.pd_decisiveness ?? "");
                        cmd.Parameters.AddWithValue("@pdApp", data.pd_apprehension ?? "");
                        cmd.Parameters.AddWithValue("@bfCreat", data.bf_creativity ?? "");
                        cmd.Parameters.AddWithValue("@bfAgree", data.bf_agreeableness ?? "");
                        cmd.Parameters.AddWithValue("@bfAchieve", data.bf_achievement ?? "");
                        cmd.Parameters.AddWithValue("@bfExtro", data.bf_extroversion ?? "");
                        cmd.Parameters.AddWithValue("@bfResil", data.bf_resilience ?? "");
                        cmd.Parameters.AddWithValue("@overall", data.classification ?? "pending");
                        cmd.Parameters.AddWithValue("@remarks", data.remarks ?? "");
                        cmd.Parameters.AddWithValue("@processedBy", processedBy);
                        cmd.ExecuteNonQuery();
                    }

                    // Update assessment_status on users
                    string statusVal = data.classification == "ready" ? "ready" : "counseling";
                    using (var cmd = new MySqlCommand(
                        "UPDATE users SET assessment_status = @s WHERE user_id = @uid", conn))
                    {
                        cmd.Parameters.AddWithValue("@s", statusVal);
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }

                    // Mark this request as encoded (prevents re-encoding)
                    using (var cmd = new MySqlCommand(
                        "UPDATE requests SET is_encoded = 1 WHERE request_id = @rid", conn))
                    {
                        cmd.Parameters.AddWithValue("@rid", requestId);
                        cmd.ExecuteNonQuery();
                    }

                    // Optional audit log
                    try
                    {
                        string auditSql = @"
                            INSERT INTO system_logs (user_id, action, details, created_at)
                            VALUES (@uid, 'Encoded psychological assessment scores', @desc, NOW())";
                        using (var cmd = new MySqlCommand(auditSql, conn))
                        {
                            cmd.Parameters.AddWithValue("@uid", userId);
                            cmd.Parameters.AddWithValue("@desc",
                                $"Scores encoded by {processedBy}. Classification: {statusVal}.");
                            cmd.ExecuteNonQuery();
                        }
                    }
                    catch { /* non-critical */ }
                }

                return new Dictionary<string, object> { ["success"] = true };
            }
            catch (Exception ex)
            {
                return Fail(ex.Message);
            }
        }

        // ── Helpers ─────────────────────────────────────────────────────
        private static string GetVerbalInterpretation(string rawStr)
        {
            if (string.IsNullOrWhiteSpace(rawStr)) return "";
            if (!double.TryParse(rawStr, out double raw)) return "";
            if (raw >= 95) return "Intellectually Superior";
            if (raw >= 75) return "Above the Average";
            if (raw >= 26) return "Average";
            if (raw >= 6) return "Below Average";
            return "Intellectually Impaired";
        }

        private static string GetPercentileLabel(string rawStr)
        {
            if (string.IsNullOrWhiteSpace(rawStr)) return "";
            if (!double.TryParse(rawStr, out double raw)) return "";
            if (raw >= 95) return "95th percentile and above";
            if (raw >= 75) return "75th-94th percentile";
            if (raw >= 26) return "26th-74th percentile";
            if (raw >= 6) return "6th-25th percentile";
            return "5th percentile and below";
        }

        private static string GetEqLevel(string rawStr)
        {
            if (string.IsNullOrWhiteSpace(rawStr)) return "";
            if (!double.TryParse(rawStr, out double raw)) return "";
            if (raw >= 75) return "high";
            if (raw >= 26) return "average";
            return "low";
        }

        private static object NullIfEmpty(string val) =>
            string.IsNullOrWhiteSpace(val) ? (object)DBNull.Value : val;

        private static object NullIfEmptyInt(string val)
        {
            if (string.IsNullOrWhiteSpace(val)) return DBNull.Value;
            if (int.TryParse(val, out int n)) return n;
            return DBNull.Value;
        }

        private static Dictionary<string, object> Fail(string msg) =>
            new Dictionary<string, object> { ["success"] = false, ["error"] = msg };

        public class ScorePayload
        {
            public string schoolId { get; set; }
            public string maDate { get; set; }
            public string maScore { get; set; }
            public string eqDate { get; set; }
            public string eq_intra { get; set; }
            public string eq_inter { get; set; }
            public string eq_stress { get; set; }
            public string eq_adapt { get; set; }
            public string eq_mood { get; set; }
            public string eq_pos { get; set; }
            public string eq_total { get; set; }
            public string pdDate { get; set; }
            public string pd_originality { get; set; }
            public string pd_rule_consciousness { get; set; }
            public string pd_openness_to_change { get; set; }
            public string pd_assertiveness { get; set; }
            public string pd_social_confidence { get; set; }
            public string pd_empathy { get; set; }
            public string pd_communicativeness { get; set; }
            public string pd_independence { get; set; }
            public string pd_rationality { get; set; }
            public string pd_competitiveness { get; set; }
            public string pd_conscientiousness { get; set; }
            public string pd_perfectionism { get; set; }
            public string pd_decisiveness { get; set; }
            public string pd_apprehension { get; set; }
            public string bf_creativity { get; set; }
            public string bf_agreeableness { get; set; }
            public string bf_achievement { get; set; }
            public string bf_extroversion { get; set; }
            public string bf_resilience { get; set; }
            public string classification { get; set; }
            public string remarks { get; set; }
        }
    }
}
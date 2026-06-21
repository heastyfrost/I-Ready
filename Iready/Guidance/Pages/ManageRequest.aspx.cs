    using MySql.Data.MySqlClient;
    using System;
    using System.Collections.Generic;
    using System.Linq;
    using System.Web;
    using System.Web.Services;
    using System.Web.UI;
    using System.Web.UI.WebControls;
using System.Configuration;

namespace Iready.Guidance.Pages
    {
        public partial class ScheduleRequests : System.Web.UI.Page
        {
        private static string GetConn() =>
             ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
             ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        // ── 1. Dashboard stats ──────────────────────────────────────
        [WebMethod]
        public static object GetDashboardStats()
        {
            int total = 0, pending = 0, scheduled = 0, completed = 0;

            using (var conn = new MySqlConnection(GetConn()))
            {
                string query = @"
                    SELECT COUNT(*) AS Total,
                           SUM(status = 'pending')    AS Pending,
                           SUM(status = 'scheduled')  AS Scheduled,
                           SUM(status = 'completed')  AS Completed
                    FROM requests";

                using (var cmd = new MySqlCommand(query, conn))
                {
                    conn.Open();
                    using (var reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            total = reader["Total"] != DBNull.Value ? Convert.ToInt32(reader["Total"]) : 0;
                            pending = reader["Pending"] != DBNull.Value ? Convert.ToInt32(reader["Pending"]) : 0;
                            scheduled = reader["Scheduled"] != DBNull.Value ? Convert.ToInt32(reader["Scheduled"]) : 0;
                            completed = reader["Completed"] != DBNull.Value ? Convert.ToInt32(reader["Completed"]) : 0;
                        }
                    }
                }
            }

            return new { Total = total, Pending = pending, Scheduled = scheduled, Completed = completed };
        }

        // ── 2. Filtered cases ──────────────────────────────────────
        [WebMethod]
        public static List<object> GetFilteredCases(string statusFilter)
        {
            var cases = new List<object>();
            if (string.IsNullOrWhiteSpace(statusFilter)) statusFilter = "All";

            using (var conn = new MySqlConnection(GetConn()))
            {
                string query = @"
                    SELECT r.request_id,
                           u.full_name AS StudentName,
                           r.request_type AS RequestType,
                           COALESCE(DATE_FORMAT(r.assigned_date, '%b %d, %Y'), 'Not Scheduled') AS ScheduleDate,
                           r.status AS Status
                    FROM requests r
                    JOIN users u ON u.user_id = r.user_id
                    WHERE u.role = 'student'";

                if (statusFilter != "All")
                    query += " AND r.status = @Status";

                query += " ORDER BY r.submitted_at DESC";

                using (var cmd = new MySqlCommand(query, conn))
                {
                    if (statusFilter != "All")
                        cmd.Parameters.AddWithValue("@Status", statusFilter.ToLower());

                    conn.Open();
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cases.Add(new
                            {
                                RequestId = reader["request_id"].ToString(),
                                StudentName = reader["StudentName"].ToString(),
                                RequestType = reader["RequestType"].ToString(),
                                ScheduleDate = reader["ScheduleDate"].ToString(),
                                Status = reader["Status"].ToString()
                            });
                        }
                    }
                }
            }
            return cases;
        }

        // ── 3. Case details ────────────────────────────────────────
        [WebMethod]
        public static object GetCaseDetails(string requestId)
        {
            if (string.IsNullOrWhiteSpace(requestId)) return null;

            object caseDetail = null;
            var history = new List<object>();

            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();

                string mainQuery = @"
                    SELECT r.request_id,
                           u.full_name AS StudentName,
                           u.email AS Email,
                           COALESCE(u.year_level, '—') AS YearLevel,
                           r.request_type AS RequestType,
                           COALESCE(DATE_FORMAT(r.assigned_date, '%b %d, %Y'), 'Not Scheduled') AS ScheduleDate,
                           r.assigned_date AS ScheduleDateRaw,
                           COALESCE(r.assigned_time, '') AS StartTime,
                           COALESCE(r.duration_minutes, 30) AS DurationMinutes,
                           r.status AS Status,
                           COALESCE(r.notes, '') AS Notes,
                           COALESCE(s.FullName, 'Unassigned') AS CounselorName
                    FROM requests r
                    JOIN users u ON u.user_id = r.user_id
                    LEFT JOIN staff s ON s.StaffId = r.assigned_counselor_id
                    WHERE r.request_id = @RequestId
                    LIMIT 1";

                using (var cmd = new MySqlCommand(mainQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@RequestId", requestId);
                    using (var reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            caseDetail = new
                            {
                                RequestId = reader["request_id"].ToString(),
                                StudentName = reader["StudentName"].ToString(),
                                RequestType = reader["RequestType"].ToString(),
                                ScheduleDate = reader["ScheduleDate"].ToString(),
                                Status = reader["Status"].ToString(),
                                Notes = reader["Notes"].ToString(),
                                YearLevel = reader["YearLevel"].ToString(),
                                Email = reader["Email"].ToString(),
                                CounselorName = reader["CounselorName"].ToString(),
                                StartTime = reader["StartTime"].ToString(),
                                DurationMinutes = reader["DurationMinutes"] != DBNull.Value
                                    ? Convert.ToInt32(reader["DurationMinutes"]) : 30
                            };
                        }
                    }
                }

                if (caseDetail == null) return null;

                // Session history
                string historyQuery = @"
                    SELECT SessionDate, Description
                    FROM guidance_session_history
                    WHERE request_id = @RequestId
                    ORDER BY SessionDate DESC";

                using (var cmd = new MySqlCommand(historyQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@RequestId", requestId);
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            bool isPast = reader["SessionDate"] != DBNull.Value &&
                                          Convert.ToDateTime(reader["SessionDate"]) < DateTime.Now;
                            history.Add(new
                            {
                                Date = reader["SessionDate"] != DBNull.Value
                                    ? Convert.ToDateTime(reader["SessionDate"]).ToString("MMM dd, yyyy")
                                    : "—",
                                Description = reader["Description"] != DBNull.Value
                                    ? reader["Description"].ToString()
                                    : "Session recorded",
                                IsPast = isPast
                            });
                        }
                    }
                }
            }

            dynamic detail = caseDetail;
            return new
            {
                ((dynamic)caseDetail).RequestId,
                ((dynamic)caseDetail).StudentName,
                ((dynamic)caseDetail).RequestType,
                ((dynamic)caseDetail).ScheduleDate,
                ((dynamic)caseDetail).Status,
                ((dynamic)caseDetail).Notes,
                ((dynamic)caseDetail).YearLevel,
                ((dynamic)caseDetail).Email,
                ((dynamic)caseDetail).CounselorName,
                ((dynamic)caseDetail).StartTime,
                ((dynamic)caseDetail).DurationMinutes,
                SessionHistory = history
            };
        }

        // ── 4. Update case status ──────────────────────────────────
        [WebMethod]
        public static object UpdateCaseStatus(string requestId, string newStatus)
        {
            var allowed = new HashSet<string> { "pending", "scheduled", "completed", "cancelled" };
            if (!allowed.Contains(newStatus.ToLower()))
                return new { Success = false, Message = "Invalid status value." };
            if (string.IsNullOrWhiteSpace(requestId))
                return new { Success = false, Message = "Request ID is required." };

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    string query = @"
                        UPDATE requests
                        SET status = @Status, updated_at = NOW()
                        WHERE request_id = @RequestId";

                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Status", newStatus.ToLower());
                        cmd.Parameters.AddWithValue("@RequestId", requestId);

                        conn.Open();
                        int rows = cmd.ExecuteNonQuery();

                        if (rows == 0)
                            return new { Success = false, Message = "Case not found." };
                    }
                }
                return new { Success = true, Message = "Status updated to " + newStatus };
            }
            catch (Exception ex)
            {
                return new { Success = false, Message = "Database error: " + ex.Message };
            }
        }

        // ── 5. ScheduleCase (NEW) — sets date, time, duration, and marks Scheduled ──
        [WebMethod]
        public static object ScheduleCase(string requestId, string scheduleDate, string startTime, int durationMinutes)
        {
            if (string.IsNullOrWhiteSpace(requestId))
                return new { Success = false, Message = "Request ID is required." };
            if (string.IsNullOrWhiteSpace(scheduleDate) || string.IsNullOrWhiteSpace(startTime))
                return new { Success = false, Message = "Date and start time are required." };
            if (durationMinutes <= 0)
                durationMinutes = 30;

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    using (var tx = conn.BeginTransaction())
                    {
                        // Update request
                        string upd = @"
                            UPDATE requests
                            SET status = 'scheduled',
                                assigned_date = @date,
                                assigned_time = @time,
                                duration_minutes = @duration,
                                updated_at = NOW()
                            WHERE request_id = @rid";

                        int rows;
                        using (var cmd = new MySqlCommand(upd, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@date", scheduleDate);
                            cmd.Parameters.AddWithValue("@time", startTime);
                            cmd.Parameters.AddWithValue("@duration", durationMinutes);
                            cmd.Parameters.AddWithValue("@rid", requestId);
                            rows = cmd.ExecuteNonQuery();
                        }

                        if (rows == 0)
                        {
                            tx.Rollback();
                            return new { Success = false, Message = "Case not found." };
                        }

                        // Get student user_id for notification
                        string getUid = "SELECT user_id FROM requests WHERE request_id = @rid";
                        int userId;
                        using (var cmd = new MySqlCommand(getUid, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@rid", requestId);
                            userId = Convert.ToInt32(cmd.ExecuteScalar());
                        }

                        // Insert notification
                        string notif = @"
                            INSERT INTO notifications (user_id, title, message, type, is_read, created_at)
                            VALUES (@uid, 'Session Scheduled',
                                    CONCAT('Your guidance session has been scheduled on ',
                                           DATE_FORMAT(@date, '%b %d, %Y'),
                                           ' at ', @time, ' for ', @duration, ' minutes.'),
                                    'schedule', 0, NOW())";

                        using (var cmd = new MySqlCommand(notif, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@uid", userId);
                            cmd.Parameters.AddWithValue("@date",
                                DateTime.Parse(scheduleDate).ToString("yyyy-MM-dd"));
                            cmd.Parameters.AddWithValue("@time", startTime);
                            cmd.Parameters.AddWithValue("@duration", durationMinutes);
                            cmd.ExecuteNonQuery();
                        }

                        tx.Commit();
                    }
                }
                return new { Success = true, Message = "Case scheduled and student notified." };
            }
            catch (Exception ex)
            {
                return new { Success = false, Message = "Error: " + ex.Message };
            }
        }

        // ── 6. Search cases ────────────────────────────────────────
        [WebMethod]
        public static List<object> SearchCases(string keyword, string statusFilter)
        {
            var cases = new List<object>();
            if (string.IsNullOrWhiteSpace(keyword)) return cases;
            if (string.IsNullOrWhiteSpace(statusFilter)) statusFilter = "All";

            using (var conn = new MySqlConnection(GetConn()))
            {
                string query = @"
                    SELECT r.request_id,
                           u.full_name AS StudentName,
                           r.request_type AS RequestType,
                           COALESCE(DATE_FORMAT(r.assigned_date, '%b %d, %Y - %h:%i %p'), 'Not Scheduled') AS ScheduleDate,
                           r.status AS Status
                    FROM requests r
                    JOIN users u ON u.user_id = r.user_id
                    WHERE u.full_name LIKE @Keyword";

                if (statusFilter != "All")
                    query += " AND r.status = @Status";

                query += " ORDER BY u.full_name ASC LIMIT 100";

                using (var cmd = new MySqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Keyword", "%" + keyword + "%");
                    if (statusFilter != "All")
                        cmd.Parameters.AddWithValue("@Status", statusFilter.ToLower());

                    conn.Open();
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cases.Add(new
                            {
                                RequestId = reader["request_id"].ToString(),
                                StudentName = reader["StudentName"].ToString(),
                                RequestType = reader["RequestType"].ToString(),
                                ScheduleDate = reader["ScheduleDate"].ToString(),
                                Status = reader["Status"].ToString()
                            });
                        }
                    }
                }
            }
            return cases;
        }
    }
}
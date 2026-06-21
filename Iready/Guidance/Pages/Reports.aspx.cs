using Iready.Guidance.Helpers;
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
    public partial class Reports : System.Web.UI.Page
    {
        private static string GetConn() =>
           ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
           ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        private static string BuildDateWhereClause(string column, string dateFrom, string dateTo)
        {
            var conditions = new List<string>();
            if (!string.IsNullOrWhiteSpace(dateFrom))
                conditions.Add($"{column} >= '{MySqlHelper.EscapeString(dateFrom)}'");
            if (!string.IsNullOrWhiteSpace(dateTo))
                conditions.Add($"{column} <= '{MySqlHelper.EscapeString(dateTo)} 23:59:59'");

            return conditions.Count == 0 ? "" : " WHERE " + string.Join(" AND ", conditions);
        }

        private static List<Dictionary<string, string>> RunQuery(string sql, MySqlConnection conn)
        {
            var list = new List<Dictionary<string, string>>();
            using (var cmd = new MySqlCommand(sql, conn))
            using (var r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    var row = new Dictionary<string, string>();
                    for (int i = 0; i < r.FieldCount; i++)
                        row[r.GetName(i)] = r[i]?.ToString() ?? "";
                    list.Add(row);
                }
            }
            return list;
        }

        // Masterlist – unchanged (uses users table)
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> Exportmasterlist(string dateFrom, string dateTo)
        {
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT school_id           AS 'School ID',
                           full_name           AS 'Full Name',
                           program             AS 'Program',
                           year_level          AS 'Year Level',
                           email               AS 'Email',
                           COALESCE(assessment_status,'pending') AS 'Assessment Status',
                           status              AS 'Account Status'
                    FROM users
                    WHERE role = 'student'
                    ORDER BY full_name";
                return RunQuery(sql, conn);
            }
        }

        // Assessment Results – unchanged (uses users + psych_scores)
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> Exportassessment(string dateFrom, string dateTo)
        {
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string dateClause = BuildDateWhereClause("ps.processed_at", dateFrom, dateTo);
                string sql = $@"
                    SELECT u.full_name                             AS 'Student Name',
                           u.school_id                             AS 'School ID',
                           u.program                               AS 'Program',
                           COALESCE(u.assessment_status,'pending') AS 'Status',
                           COALESCE(ps.processed_by, 'Not Processed') AS 'Processed By',
                           DATE_FORMAT(ps.processed_at,'%b %d, %Y') AS 'Processed At',
                           COALESCE(ps.remarks, '')                AS 'Remarks'
                    FROM users u
                    LEFT JOIN psych_scores ps ON ps.user_id = u.user_id
                    WHERE u.role = 'student'
                    {dateClause}
                    ORDER BY u.full_name";
                return RunQuery(sql, conn);
            }
        }

        // Schedule Requests – NOW USES unified `requests` table
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> Exportschedule(string dateFrom, string dateTo)
        {
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string dateClause = BuildDateWhereClause("r.submitted_at", dateFrom, dateTo);
                string sql = $@"
                    SELECT u.full_name                             AS 'Student Name',
                           u.school_id                             AS 'School ID',
                           r.request_type                          AS 'Request Type',
                           r.status                                AS 'Status',
                           DATE_FORMAT(r.submitted_at,'%b %d, %Y') AS 'Submitted',
                           DATE_FORMAT(r.assigned_date,'%b %d, %Y') AS 'Assigned Date',
                           COALESCE(r.assigned_time, '')           AS 'Assigned Time',
                           COALESCE(r.notes, '')                   AS 'Notes'
                    FROM requests r
                    JOIN users u ON r.user_id = u.user_id
                    {dateClause}
                    ORDER BY r.submitted_at DESC";
                return RunQuery(sql, conn);
            }
        }

        // Internship Readiness – unchanged (uses users)
        [WebMethod(EnableSession = true)]
        public static List<Dictionary<string, string>> Exportreadiness(string dateFrom, string dateTo)
        {
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = @"
                    SELECT u.full_name                             AS 'Student Name',
                           u.school_id                             AS 'School ID',
                           u.program                               AS 'Program',
                           u.year_level                            AS 'Year Level',
                           COALESCE(u.assessment_status,'pending') AS 'Assessment Status',
                           CASE WHEN u.assessment_status = 'ready' THEN 'Cleared'
                                ELSE 'Not Cleared'
                           END AS 'Internship Readiness'
                    FROM users u
                    WHERE u.role = 'student'
                    ORDER BY u.full_name";
                return RunQuery(sql, conn);
            }
        }
    }
}
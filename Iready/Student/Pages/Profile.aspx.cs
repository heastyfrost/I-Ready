using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Services;
using System.Web.UI;

namespace Iready.Student.Pages
{
    public partial class Profile : Page
    {
        // Connection management systematically mapped to the target environment layout via Web.config configuration matrix
        private static string GetConnectionString()
        {
            if (ConfigurationManager.ConnectionStrings["IRDBConnectionString"] != null)
            {
                return ConfigurationManager.ConnectionStrings["IRDBConnectionString"].ConnectionString;
            }
            // Fallback emergency configuration parameters
            return "Server=localhost;Database=psi;Uid=root;Pwd=1234;";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "student")
            {
                Response.Redirect("~/Login.aspx");
            }
        }

        private static bool CheckEditingAuthorization(string program, string yearLevel)
        {
            return (yearLevel == "4") || (!string.IsNullOrEmpty(program) && program.ToUpper() == "ACT");
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> GetProfile()
        {
            var response = new Dictionary<string, object>();

            if (HttpContext.Current.Session["UserID"] == null)
            {
                response["sessionExpired"] = true;
                return response;
            }

            response["sessionExpired"] = false;
            int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);

            using (var conn = new MySqlConnection(GetConnectionString()))
            {
                conn.Open();
                string sql = "SELECT full_name, email, school_id, program, year_level, status FROM users WHERE user_id = @uid";
                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@uid", userId);
                    using (var reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            response["fullName"] = reader["full_name"].ToString();
                            response["email"] = reader["email"].ToString();
                            response["schoolId"] = reader["school_id"].ToString();
                            response["program"] = reader["program"]?.ToString() ?? "";
                            response["yearLevel"] = reader["year_level"]?.ToString() ?? "";
                            response["accountStatus"] = reader["status"].ToString();
                        }
                    }
                }
            }
            return response;
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> UpdateProfile(string email, string program, string yearLevel)
        {
            var result = new Dictionary<string, object>();
            try
            {
                if (HttpContext.Current.Session["UserID"] == null)
                    return new Dictionary<string, object> { { "success", false }, { "error", "Session monitoring boundary context timeout expiration." } };

                // Validate parameters structurally via native RegEx configurations before invoking DB transactions
                if (string.IsNullOrWhiteSpace(email) || !Regex.IsMatch(email, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
                {
                    return new Dictionary<string, object> { { "success", false }, { "error", "Invalid structural format criteria matching for system processing requirements." } };
                }

                int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);

                using (var conn = new MySqlConnection(GetConnectionString()))
                {
                    conn.Open();

                    // SERVER-SIDE PATCH: Confirm that the record states match allowed editing criteria
                    string authorizationSql = "SELECT program, year_level FROM users WHERE user_id = @uid";
                    string activeProgram = "";
                    string activeYear = "";

                    using (var checkCmd = new MySqlCommand(authorizationSql, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@uid", userId);
                        using (var reader = checkCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                activeProgram = reader["program"]?.ToString() ?? "";
                                activeYear = reader["year_level"]?.ToString() ?? "";
                            }
                        }
                    }

                    // Strict validation boundary check execution matching client state profile limitations
                    if (!CheckEditingAuthorization(activeProgram, activeYear))
                    {
                        return new Dictionary<string, object> { { "success", false }, { "error", "Unauthorized operation pipeline request context exception." } };
                    }

                    // Execute target modification data streams inside localized transactions safely
                    string updateSql = "UPDATE users SET email = @email, program = @program, year_level = @yearLevel WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(updateSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@email", email.Trim());
                        cmd.Parameters.AddWithValue("@program", program);
                        cmd.Parameters.AddWithValue("@yearLevel", yearLevel);
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }
                }
                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return new Dictionary<string, object> { { "success", false }, { "error", "Pipeline manipulation error exception caught: " + ex.Message } };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> ChangePassword(string currentPassword, string newPassword)
        {
            var result = new Dictionary<string, object>();
            try
            {
                if (HttpContext.Current.Session["UserID"] == null)
                    return new Dictionary<string, object> { { "success", false }, { "error", "Session reference expired." } };

                if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 6)
                {
                    return new Dictionary<string, object> { { "success", false }, { "error", "New criteria values fail standard system complexity parameters." } };
                }

                int userId = Convert.ToInt32(HttpContext.Current.Session["UserID"]);
                using (var conn = new MySqlConnection(GetConnectionString()))
                {
                    conn.Open();

                    string verifySql = "SELECT password FROM users WHERE user_id = @uid";
                    string storedPassword = "";
                    using (var cmd = new MySqlCommand(verifySql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var res = cmd.ExecuteScalar();
                        if (res != null) storedPassword = res.ToString();
                    }

                    // Strict matching check. 
                    // NOTE: Change plain-text validation check behavior below to string hash hashing matching functions for higher level security configurations.
                    if (storedPassword != currentPassword)
                    {
                        return new Dictionary<string, object> { { "success", false }, { "error", "Current account credentials provided mismatch verification records." } };
                    }

                    string updateSql = "UPDATE users SET password = @newPwd WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(updateSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@newPwd", newPassword);
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }
                }
                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return new Dictionary<string, object> { { "success", false }, { "error", "System management operational barrier error: " + ex.Message } };
            }
        }
    }
}
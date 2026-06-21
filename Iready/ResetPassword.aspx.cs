using MySql.Data.MySqlClient;
using System;
using System.Security.Cryptography;
using System.Text;
using System.Web.Services;
using System.Web.UI;

namespace Iready
{
    public partial class ResetPassword : Page
    {
        private static readonly string connString =
            "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        // ─────────────────────────────────────────────────────────────────────
        // Page Load — validate the token from the URL query string
        // ─────────────────────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            string token = (Request.QueryString["token"] ?? "").Trim();

            // No token in URL
            if (string.IsNullOrEmpty(token))
            {
                ShowInvalid();
                return;
            }

            // Validate token against DB
            using (var conn = new MySqlConnection(connString))
            {
                conn.Open();
                const string sql = @"
                    SELECT id FROM password_reset_tokens
                    WHERE  token = @token
                      AND  expires_at > NOW()
                    LIMIT  1";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@token", token);
                    var result = cmd.ExecuteScalar();

                    if (result == null)
                    {
                        ShowInvalid();
                        return;
                    }
                }
            }

            // Token is valid — set hidden field and show the form
            hfToken.Value = token;
            invalidPanel.Visible = false;
            resetForm.Visible = true;
        }

        // ─────────────────────────────────────────────────────────────────────
        // WebMethod — called by JS PageMethods.ResetPassword(token, password)
        // Returns "success" or an error message string
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod]
        public static string ResetPasswords(string token, string newPassword)
        {
            if (string.IsNullOrWhiteSpace(token))
                return "Invalid request. Please request a new reset link.";

            if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 8)
                return "Password must be at least 8 characters.";

            try
            {
                using (var conn = new MySqlConnection(connString))
                {
                    conn.Open();

                    // 1. Look up the token and get user_id
                    int userId = 0;
                    const string tokenSql = @"
                SELECT user_id FROM password_reset_tokens
                WHERE  token = @token
                  AND  expires_at > NOW()
                LIMIT  1";

                    using (var cmd = new MySqlCommand(tokenSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@token", token);
                        var result = cmd.ExecuteScalar();

                        if (result == null)
                            return "This reset link has expired. Please request a new one.";

                        userId = Convert.ToInt32(result);
                    }

                    // 2. Hash new password with SHA256 (NOT BCrypt)
                    string newHash = Convert.ToBase64String(
                        SHA256.Create().ComputeHash(Encoding.UTF8.GetBytes(newPassword))
                    );

                    using (var tx = conn.BeginTransaction())
                    {
                        try
                        {
                            // 3. Update password in users table
                            const string updateUser = @"
                        UPDATE users
                        SET    password   = @pwd,
                               updated_at = NOW()
                        WHERE  user_id = @uid";

                            using (var cmd = new MySqlCommand(updateUser, conn, tx))
                            {
                                cmd.Parameters.AddWithValue("@pwd", newHash);
                                cmd.Parameters.AddWithValue("@uid", userId);
                                cmd.ExecuteNonQuery();
                            }

                            // 4. Delete used token
                            const string deleteToken = @"
                        DELETE FROM password_reset_tokens WHERE user_id = @uid";

                            using (var cmd = new MySqlCommand(deleteToken, conn, tx))
                            {
                                cmd.Parameters.AddWithValue("@uid", userId);
                                cmd.ExecuteNonQuery();
                            }

                            tx.Commit();
                        }
                        catch
                        {
                            tx.Rollback();
                            throw;
                        }
                    }

                    return "success";
                }
            }
            catch (Exception ex)
            {
                return "Error: " + ex.Message;
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // Helper
        // ─────────────────────────────────────────────────────────────────────
        private void ShowInvalid()
        {
            invalidPanel.Visible = true;
            resetForm.Visible = false;
        }
    }
}

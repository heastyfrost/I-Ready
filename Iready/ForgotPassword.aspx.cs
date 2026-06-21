using MailKit.Net.Smtp;
using MailKit.Security;
using MimeKit;
using MySql.Data.MySqlClient;
using System;
using System.Web.Configuration;
using System.Configuration;
using System.Web.Services;
using System.Web.UI;

namespace Iready
{
    public partial class ForgotPassword : Page
    {
        private static readonly string connString =
            "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        protected void Page_Load(object sender, EventArgs e) { }

        // ─────────────────────────────────────────────────────────────────────
        // 1. FIND ACCOUNT
        //    Returns: account_id (string) | "notfound" | "error:<message>"
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod]
        public static string FindAccount(string identifier)
        {
            if (string.IsNullOrWhiteSpace(identifier))
                return "notfound";

            try
            {
                using (var conn = new MySqlConnection(connString))
                {
                    conn.Open();

                    // Search in accounts table by email OR school_id, students only
                    const string sql = @"
    SELECT user_id
    FROM   users
    WHERE  (email = @id OR school_id = @id)
      AND  role = 'student'
    LIMIT  1";


                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@id", identifier.Trim());
                        var result = cmd.ExecuteScalar();
                        return result != null ? result.ToString() : "notfound";
                    }
                }
            }
            catch (Exception ex)
            {
                return "error:" + ex.Message;
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // 2. SEND OTP EMAIL
        //    Returns: "OK" | "ERROR: <message>"
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod]
        public static string SendOtpEmail(int userId)
        {
            if (userId <= 0)
                return "ERROR: Invalid user.";

            try
            {
                string email;

                using (var conn = new MySqlConnection(connString))
                {
                    conn.Open();

                    // Get registered email
                    const string getEmail = "SELECT email FROM users WHERE user_id = @uid LIMIT 1";
                    using (var cmd = new MySqlCommand(getEmail, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        email = cmd.ExecuteScalar()?.ToString();
                    }

                    if (string.IsNullOrEmpty(email))
                        return "ERROR: No email address found for this account.";

                    // Generate a cryptographically better 6-digit OTP
                    var rng = new System.Security.Cryptography.RNGCryptoServiceProvider();
                    var bytes = new byte[4];
                    rng.GetBytes(bytes);
                    int raw = Math.Abs(BitConverter.ToInt32(bytes, 0));
                    string otp = (raw % 900000 + 100000).ToString(); // always 6 digits

                    // Upsert OTP into password_reset_otp table
                    // Table must have: user_id (unique/PK), otp_code, expires_at
                    const string upsert = @"
                        INSERT INTO password_reset_otp (user_id, otp_code, expires_at)
                        VALUES (@uid, @otp, DATE_ADD(NOW(), INTERVAL 10 MINUTE))
                        ON DUPLICATE KEY UPDATE
                            otp_code   = VALUES(otp_code),
                            expires_at = VALUES(expires_at)";

                    using (var cmd = new MySqlCommand(upsert, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@otp", otp);
                        cmd.ExecuteNonQuery();
                    }

                    // Send email via MailKit
                    SendEmail(email, otp);
                }

                return "OK";
            }
            catch (Exception ex)
            {
                return "ERROR: " + ex.Message;
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // 3. VERIFY OTP
        //    Returns: <resetToken (32-char guid)> | error message string
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod]
        public static string VerifyOtp(int userId, string otp)
        {
            if (userId <= 0) return "error: Invalid session. Please start over.";
            if (string.IsNullOrWhiteSpace(otp) || otp.Trim().Length != 6)
                return "Invalid OTP format. Please enter the 6-digit code.";

            try
            {
                using (var conn = new MySqlConnection(connString))
                {
                    conn.Open();

                    // Check OTP is valid and not expired
                    const string check = @"
                        SELECT id
                        FROM   password_reset_otp
                        WHERE  user_id   = @uid
                          AND  otp_code  = @otp
                          AND  expires_at > NOW()
                        LIMIT  1";

                    using (var cmd = new MySqlCommand(check, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@otp", otp.Trim());
                        var row = cmd.ExecuteScalar();

                        if (row == null)
                            return "Invalid or expired OTP. Please request a new one.";
                    }

                    // Delete used OTP
                    const string del = "DELETE FROM password_reset_otp WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(del, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }

                    // Issue a reset token (valid 15 min)
                    return IssueResetToken(conn, userId);
                }
            }
            catch (Exception ex)
            {
                return "error: " + ex.Message;
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // 4. VERIFY PERSONAL INFO
        //    Returns: <resetToken (32-char guid)> | error message string
        // ─────────────────────────────────────────────────────────────────────
        [WebMethod]
        public static string VerifyPersonal(int userId, string answer)
        {
            if (userId <= 0) return "error: Invalid session. Please start over.";
            if (string.IsNullOrWhiteSpace(answer)) return "Please provide your answer.";

            try
            {
                using (var conn = new MySqlConnection(connString))
                {
                    conn.Open();

                    // Match against security_answer, birthdate (YYYY-MM-DD), or phone
                    const string sql = @"
                        SELECT profile_id
                        FROM   user_profiles
                        WHERE  account_id = @uid
                          AND (
                                security_answer                    = @ans
                             OR DATE_FORMAT(birthdate, '%Y-%m-%d') = @ans
                             OR phone                              = @ans
                          )
                        LIMIT 1";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.Parameters.AddWithValue("@ans", answer.Trim());
                        var row = cmd.ExecuteScalar();

                        if (row == null)
                            return "Personal information does not match our records.";
                    }

                    // Issue a reset token (valid 15 min)
                    return IssueResetToken(conn, userId);
                }
            }
            catch (Exception ex)
            {
                return "error: " + ex.Message;
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // PRIVATE HELPERS
        // ─────────────────────────────────────────────────────────────────────

        /// <summary>
        /// Inserts a one-time reset token into password_reset_tokens and returns it.
        /// Token is a 32-character lowercase hex GUID (no hyphens).
        /// </summary>
        private static string IssueResetToken(MySqlConnection conn, int userId)
        {
            // Remove any old tokens for this user first
            const string cleanup = "DELETE FROM password_reset_tokens WHERE user_id = @uid";
            using (var cmd = new MySqlCommand(cleanup, conn))
            {
                cmd.Parameters.AddWithValue("@uid", userId);
                cmd.ExecuteNonQuery();
            }

            string token = Guid.NewGuid().ToString("N"); // 32 hex chars, no hyphens

            const string insert = @"
                INSERT INTO password_reset_tokens (user_id, token, expires_at)
                VALUES (@uid, @token, DATE_ADD(NOW(), INTERVAL 15 MINUTE))";

            using (var cmd = new MySqlCommand(insert, conn))
            {
                cmd.Parameters.AddWithValue("@uid", userId);
                cmd.Parameters.AddWithValue("@token", token);
                cmd.ExecuteNonQuery();
            }

            return token; // JS checks: length == 32 && no spaces && no error prefix
        }

        /// <summary>
        /// Sends the OTP email using MailKit + settings from web.config.
        /// Uses STARTTLS on port 587 (SmtpEnableSsl = false in web.config).
        /// </summary>
        private static void SendEmail(string toEmail, string otp)
        {
            string smtpHost = System.Web.Configuration.WebConfigurationManager
                           .AppSettings["SmtpServer"];
            string smtpPortS = System.Web.Configuration.WebConfigurationManager
                                   .AppSettings["SmtpPort"];
            string smtpUser = System.Web.Configuration.WebConfigurationManager
                                   .AppSettings["SmtpUser"];
            string smtpPass = System.Web.Configuration.WebConfigurationManager
                                   .AppSettings["SmtpPass"];
            string sslStr = System.Web.Configuration.WebConfigurationManager
                                   .AppSettings["SmtpEnableSsl"];

            // This will tell you exactly which one is null
            if (smtpHost == null) throw new Exception("SmtpServer is null in web.config");
            if (smtpPortS == null) throw new Exception("SmtpPort is null in web.config");
            if (smtpUser == null) throw new Exception("SmtpUser is null in web.config");
            if (smtpPass == null) throw new Exception("SmtpPass is null in web.config");
            if (sslStr == null) throw new Exception("SmtpEnableSsl is null in web.config");

            int smtpPort = int.Parse(smtpPortS);
            bool enableSsl = bool.Parse(sslStr);

            // MailKit: false = STARTTLS (correct for port 587)
            //          true  = SSL/TLS  (correct for port 465)
            var socketOpts = SecureSocketOptions.StartTls;

            var message = new MimeMessage();
            message.From.Add(new MailboxAddress("I-Ready Support", smtpUser));
            message.To.Add(new MailboxAddress("", toEmail));
            message.Subject = "Your I-Ready Password Reset Code";

            // Plain-text body
            var bodyText = new TextPart("plain")
            {
                Text = $@"Hello,
 
Your one-time password reset code is:
 
  {otp}
 
This code expires in 10 minutes. Do not share it with anyone.
 
If you did not request a password reset, you can safely ignore this email.
 
— I-Ready Support"
            };

            // HTML body (nicer email clients)
            var bodyHtml = new TextPart("html")
            {
                Text = $@"<!DOCTYPE html>
<html>
<head><meta charset='UTF-8'></head>
<body style='font-family:Segoe UI,Arial,sans-serif;background:#f4f4f4;margin:0;padding:0;'>
  <table width='100%' cellpadding='0' cellspacing='0' style='padding:40px 20px;'>
    <tr><td align='center'>
      <table width='480' cellpadding='0' cellspacing='0'
             style='background:#fff;border-radius:20px;overflow:hidden;box-shadow:0 4px 24px rgba(0,0,0,0.10);'>
        <tr>
          <td style='background:linear-gradient(135deg,#052e1c,#0a5c38);padding:32px 40px;text-align:center;'>
            <h1 style='color:#fff;font-size:24px;margin:0;letter-spacing:-0.5px;'>I-Ready</h1>
            <p style='color:rgba(255,255,255,0.6);font-size:13px;margin:6px 0 0;'>Guidance Portal</p>
          </td>
        </tr>
        <tr>
          <td style='padding:40px;text-align:center;'>
            <p style='color:#5a6874;font-size:15px;margin:0 0 28px;'>
              Use the code below to reset your password. It expires in <strong>10 minutes</strong>.
            </p>
            <div style='background:#edfaf4;border-radius:16px;padding:28px;margin-bottom:28px;'>
              <span style='font-size:42px;font-weight:800;letter-spacing:10px;color:#0a5c38;'>
                {otp}
              </span>
            </div>
            <p style='color:#9ca3af;font-size:12px;margin:0;line-height:1.6;'>
              If you did not request this, you can safely ignore this email.<br>
              Do not share this code with anyone.
            </p>
          </td>
        </tr>
        <tr>
          <td style='background:#f8faf9;padding:20px 40px;text-align:center;
                     border-top:1px solid #e5e7eb;'>
            <p style='color:#9ca3af;font-size:12px;margin:0;'>
              &copy; {DateTime.Now.Year} I-Ready Guidance Portal
            </p>
          </td>
        </tr>
      </table>
    </td></tr>
  </table>
</body>
</html>"
            };

            // Send both plain and HTML (email client picks best)
            var alternative = new Multipart("alternative");
            alternative.Add(bodyText);
            alternative.Add(bodyHtml);
            message.Body = alternative;

            using (var client = new SmtpClient())
            {
                client.Connect(smtpHost, smtpPort, SecureSocketOptions.StartTls);
                client.Authenticate(smtpUser, smtpPass);
                client.Send(message);
                client.Disconnect(true);
            }
        }
    }
}
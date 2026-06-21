using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready
{
    public partial class Login1 : System.Web.UI.Page
    {
        private static readonly string connString =
             "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        // Hardcoded admin credentials (plain text — unchanged)
        private const string AdminEmail = "admin@iready.com";
        private const string AdminPassword = "admin123";
        private const string AdminFullName = "System Administrator";

        // ─────────────────────────────────────────────────────────────────────
        // Page Load
        // ─────────────────────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["Role"] != null)
            {
                RedirectByRole(Session["Role"].ToString());
                return;
            }

            if (!IsPostBack)
            {
                // Restore student "Remember Me" cookie
                if (Request.Cookies["IReady_StudentUser"] != null)
                {
                    txtStudentUsername.Text = Request.Cookies["IReady_StudentUser"].Value;
                    chkRemember.Checked = true;
                }

                // Post-registration success banner
                if (Request.QueryString["registered"] == "1")
                    ShowError(studentErrorPanel, lblStudentError,
                        "✓ Registration successful! You can now log in.", isInfo: true);
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // STUDENT LOGIN
        // Checks accounts table (BCrypt) first, then falls back to
        // users.password (SHA256 or plain) for legacy seeded accounts.
        // ─────────────────────────────────────────────────────────────────────
        protected void btnStudentLogin_Click(object sender, EventArgs e)
        {
            string username = txtStudentUsername.Text.Trim();
            string password = txtStudentPassword.Text;

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                ShowError(studentErrorPanel, lblStudentError,
                    "Please enter your email/ID and password.");
                return;
            }

            using (var conn = new MySqlConnection(connString))
            {
                conn.Open();

                // 1. Fetch student profile from users table
                const string userSql = @"
                    SELECT user_id, full_name, email, school_id, status
                    FROM   users
                    WHERE  (email = @login OR school_id = @login)
                      AND  role = 'student'
                    LIMIT  1";

                int userId = 0;
                string fullName = "", email = "", schoolId = "", status = "";

                using (var cmd = new MySqlCommand(userSql, conn))
                {
                    cmd.Parameters.AddWithValue("@login", username);
                    using (var r = cmd.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            ShowError(studentErrorPanel, lblStudentError,
                                "No student account found with that email or school ID.");
                            return;
                        }
                        userId = Convert.ToInt32(r["user_id"]);
                        fullName = r["full_name"].ToString();
                        email = r["email"].ToString();
                        schoolId = r["school_id"].ToString();
                        status = r["status"].ToString();
                    }
                }

                // 2. Check active status
                if (status != "active")
                {
                    ShowError(studentErrorPanel, lblStudentError,
                        "Your account is inactive. Please contact the guidance office.");
                    return;
                }

                // 3. Verify password
                //    Priority: accounts table (BCrypt) → users table (SHA256 / plain)
                bool passwordOk = false;

                // 3a. accounts table — new BCrypt registrations
                const string accountSql = @"
                    SELECT password_hash
                    FROM   accounts
                    WHERE  (email = @login OR school_id = @login)
                      AND  role = 'student'
                    LIMIT  1";

                using (var cmd = new MySqlCommand(accountSql, conn))
                {
                    cmd.Parameters.AddWithValue("@login", username);
                    var hashObj = cmd.ExecuteScalar();

                    if (hashObj != null)
                    {
                        string accountHash = hashObj.ToString();
                        try
                        {
                            passwordOk = accountHash.StartsWith("$2")
                                ? BCrypt.Net.BCrypt.Verify(password, accountHash)   // BCrypt
                                : HashPassword(password) == accountHash;            // SHA256
                        }
                        catch { passwordOk = false; }
                    }
                }

                // 3b. users table fallback — legacy seeded accounts
                if (!passwordOk)
                {
                    const string legacySql = @"
                        SELECT password FROM users WHERE user_id = @uid LIMIT 1";

                    using (var cmd = new MySqlCommand(legacySql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var legacyHash = cmd.ExecuteScalar()?.ToString();

                        if (!string.IsNullOrEmpty(legacyHash))
                        {
                            try
                            {
                                if (legacyHash.StartsWith("$2"))
                                    passwordOk = BCrypt.Net.BCrypt.Verify(password, legacyHash);
                                else
                                    // SHA256 base64 (seeded data) or plain text
                                    passwordOk = HashPassword(password) == legacyHash
                                                 || password == legacyHash;
                            }
                            catch { passwordOk = false; }
                        }
                    }
                }

                // 4. Grant or deny
                if (!passwordOk)
                {
                    ShowError(studentErrorPanel, lblStudentError,
                        "Incorrect password. Please try again.");
                    return;
                }

                // 5. Set session and redirect
                SetSession(userId.ToString(), fullName, email, "student", schoolId);
                HandleRememberMe(username);
                Response.Redirect("~/Student/Pages/Dashboard.aspx");
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // GUIDANCE LOGIN
        // Plain text password comparison (unchanged from original).
        // ─────────────────────────────────────────────────────────────────────
        protected void btnGuidanceLogin_Click(object sender, EventArgs e)
        {
            string email = txtGuidanceEmail.Text.Trim();
            string password = txtGuidancePassword.Text;

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                ShowError(guidanceErrorPanel, lblGuidanceError,
                    "Please enter your email and password.");
                return;
            }

            using (var conn = new MySqlConnection(connString))
            {
                conn.Open();
                const string sql = @"
                    SELECT user_id, full_name, email, status, password
                    FROM   users
                    WHERE  email = @email AND role = 'guidance'
                    LIMIT  1";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@email", email);
                    using (var r = cmd.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            ShowError(guidanceErrorPanel, lblGuidanceError,
                                "No guidance account found with that email.");
                            return;
                        }

                        bool passwordOk = password == r["password"].ToString();
                        bool isActive = r["status"].ToString() == "active";

                        if (passwordOk && isActive)
                        {
                            SetSession(
                                r["user_id"].ToString(),
                                r["full_name"].ToString(),
                                r["email"].ToString(),
                                "guidance"
                            );
                            Response.Redirect("~/Guidance/Pages/Overview.aspx");
                        }
                        else
                        {
                            ShowError(guidanceErrorPanel, lblGuidanceError,
                                "Invalid credentials or inactive account.");
                        }
                    }
                }
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // ADMIN LOGIN
        // Hardcoded credentials (unchanged from original).
        // ─────────────────────────────────────────────────────────────────────
        protected void btnAdminLogin_Click(object sender, EventArgs e)
        {
            string email = txtAdminEmail.Text.Trim();
            string password = txtAdminPassword.Text;

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                ShowError(adminErrorPanel, lblAdminError,
                    "Please enter your email and password.");
                return;
            }

            if (email == AdminEmail && password == AdminPassword)
            {
                Session["UserID"] = 1;
                Session["FullName"] = AdminFullName;
                Session["Email"] = AdminEmail;
                Session["Role"] = "admin";
                Session["UserInitial"] = "AD";
                Session["ShowWelcomeToast"] = true;
                Response.Redirect("~/Admin/Pages/AdminDashboard.aspx");
            }
            else
            {
                ShowError(adminErrorPanel, lblAdminError, "Invalid email or password.");
            }
        }

        // ─────────────────────────────────────────────────────────────────────
        // HELPERS
        // ─────────────────────────────────────────────────────────────────────

        private void SetSession(string userId, string fullName, string email,
                                string role, string schoolId = "")
        {
            Session["UserID"] = userId;
            Session["FullName"] = fullName;
            Session["Email"] = email;
            Session["Role"] = role;
            Session["SchoolID"] = schoolId;
            Session["UserInitial"] = GetInitials(fullName);
        }

        private void HandleRememberMe(string username)
        {
            if (chkRemember.Checked)
            {
                Response.Cookies.Add(new HttpCookie("IReady_StudentUser", username)
                {
                    Expires = DateTime.Now.AddDays(30)
                });
            }
            else if (Request.Cookies["IReady_StudentUser"] != null)
            {
                Response.Cookies.Add(new HttpCookie("IReady_StudentUser")
                {
                    Expires = DateTime.Now.AddDays(-1)
                });
            }
        }

        private void RedirectByRole(string role)
        {
            switch (role)
            {
                case "student": Response.Redirect("~/Student/Pages/Dashboard.aspx"); break;
                case "guidance": Response.Redirect("~/Guidance/Pages/Overview.aspx"); break;
                case "admin": Response.Redirect("~/Admin/Pages/AdminDashboard.aspx"); break;
            }
        }

        /// <summary>SHA-256 → Base64 — used for legacy password comparison only.</summary>
        private static string HashPassword(string password)
        {
            using (var sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                return Convert.ToBase64String(bytes);
            }
        }

        private static string GetInitials(string fullName)
        {
            var parts = fullName.Trim()
                                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            return parts.Length >= 2
                ? (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpper()
                : fullName.Substring(0, Math.Min(2, fullName.Length)).ToUpper();
        }

        private void ShowError(System.Web.UI.HtmlControls.HtmlGenericControl panel,
                               System.Web.UI.WebControls.Literal label,
                               string message, bool isInfo = false)
        {
            label.Text = message;
            panel.Visible = true;
            panel.Style["border-left-color"] = isInfo ? "#1aaa72" : "#dc2626";
        }
    }
}
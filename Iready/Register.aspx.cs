using BCrypt.Net;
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
    public partial class Register : System.Web.UI.Page
    {
        private static readonly string connString =
             "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        // ─────────────────────────────────────────────────────────────────────
        // Page Load — redirect if already logged in
        // ─────────────────────────────────────────────────────────────────────
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] != null)
            {
                string role = Session["Role"].ToString();
                if (role == "guidance")
                    Response.Redirect("~/Guidance/Pages/Overview.aspx");
                else if (role == "student")
                    Response.Redirect("~/Student/Pages/Dashboard.aspx");
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            // Collect & trim inputs
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim().ToLower();
            string schoolId = txtSchoolId.Text.Trim();
            string program = ddlProgram.SelectedValue;
            string yearLevel = ddlYearLevel.SelectedValue;
            string password = txtPassword.Text;
            string confirm = txtConfirmPassword.Text;

            // Server-side validation
            if (string.IsNullOrWhiteSpace(fullName) || fullName.Length < 2)
            { ShowError("Full name must be at least 2 characters."); return; }
            if (!IsValidEmail(email))
            { ShowError("Please enter a valid email address."); return; }
            if (string.IsNullOrWhiteSpace(schoolId) || schoolId.Length < 4)
            { ShowError("School ID is required."); return; }
            if (string.IsNullOrWhiteSpace(program))
            { ShowError("Please select a program."); return; }
            if (string.IsNullOrWhiteSpace(yearLevel))
            { ShowError("Please select a year level."); return; }
            if (password.Length < 8)
            { ShowError("Password must be at least 8 characters."); return; }
            if (password != confirm)
            { ShowError("Passwords do not match."); return; }

            string passwordHash = BCrypt.Net.BCrypt.HashPassword(password, workFactor: 12);

            using (var conn = new MySqlConnection(connString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        // 1. Check for duplicate email or school_id across BOTH tables
                        const string checkDupe = @"
                            SELECT
                                (SELECT COUNT(*) FROM users    WHERE email = @email OR school_id = @sid) +
                                (SELECT COUNT(*) FROM accounts WHERE email = @email OR school_id = @sid)
                            AS total";
                        using (var cmd = new MySqlCommand(checkDupe, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@email", email);
                            cmd.Parameters.AddWithValue("@sid", schoolId);
                            int dupes = Convert.ToInt32(cmd.ExecuteScalar());
                            if (dupes > 0)
                            {
                                ShowError("An account with that email or School ID already exists.");
                                return;
                            }
                        }

                        // 2. Insert into users table
                        const string insertUser = @"
                            INSERT INTO users
                                (full_name, email, school_id, program, year_level,
                                 password, role, assessment_status, status, created_at)
                            VALUES
                                (@fullname, @email, @sid, @program, @year,
                                 @pwd, 'student', 'pending', 'active', NOW())";

                        int newUserId;
                        using (var cmd = new MySqlCommand(insertUser, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@fullname", fullName);
                            cmd.Parameters.AddWithValue("@email", email);
                            cmd.Parameters.AddWithValue("@sid", schoolId);
                            cmd.Parameters.AddWithValue("@program", program);
                            cmd.Parameters.AddWithValue("@year", yearLevel);
                            cmd.Parameters.AddWithValue("@pwd", passwordHash);
                            cmd.ExecuteNonQuery();
                            newUserId = (int)cmd.LastInsertedId;
                        }

                        // 3. Insert into accounts table
                        const string insertAccount = @"
                            INSERT INTO accounts
                                (email, school_id, user_id, role, password_hash, created_at)
                            VALUES
                                (@email, @sid, @uid, 'student', @pwd, NOW())";

                        using (var cmd = new MySqlCommand(insertAccount, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@email", email);
                            cmd.Parameters.AddWithValue("@sid", schoolId);
                            cmd.Parameters.AddWithValue("@uid", newUserId);
                            cmd.Parameters.AddWithValue("@pwd", passwordHash);
                            cmd.ExecuteNonQuery();
                        }

                        // 4. Create an empty user_profiles row linked to the new user_id
                        const string insertProfile = @"
                            INSERT INTO user_profiles (user_id)
                            VALUES (@uid)";

                        using (var cmd = new MySqlCommand(insertProfile, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@uid", newUserId);
                            cmd.ExecuteNonQuery();
                        }

                        // 5. Commit everything
                        tx.Commit();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        if (ex.Message.Contains("Duplicate entry"))
                            ShowError("An account with that email or School ID already exists.");
                        else
                            ShowError("Registration failed. Please try again. (" + ex.Message + ")");
                        return;
                    }
                }
            }

            Response.Redirect("Login.aspx?registered=1");
        }

        private static bool IsValidEmail(string email)
        {
            try
            {
                var addr = new System.Net.Mail.MailAddress(email);
                return addr.Address == email;
            }
            catch { return false; }
        }

        private void ShowError(string message)
        {
            lblError.Text = HttpUtility.HtmlEncode(message);
            errorPanel.Style["display"] = "flex";
            errorPanel.Visible = true;
        }
    }
}
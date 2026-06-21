using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Admin.Pages
{
    public partial class Logs : System.Web.UI.Page
    {
        private static string GetConn() =>
            ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
            ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "admin")
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            if (!IsPostBack)
            {
                LoadCounselors();
            }
        }

        private void LoadCounselors()
        {
            using (var conn = new MySqlConnection(GetConn()))
            {
                string sql = @"
                    SELECT user_id, full_name, email, status
                    FROM users
                    WHERE role = 'guidance'
                    ORDER BY full_name";

                using (var cmd = new MySqlCommand(sql, conn))
                using (var da = new MySqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvCounselors.DataSource = dt;
                    gvCounselors.DataBind();
                }
            }
        }

        protected void btnAddCounselor_Click(object sender, EventArgs e)
        {
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim().ToLower();
            string password = txtPassword.Text;
            string confirm = txtConfirmPassword.Text;

            // Validation
            if (string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrWhiteSpace(password))
            {
                ShowMessage("Please fill all fields.", false);
                return;
            }
            if (password.Length < 8)
            {
                ShowMessage("Password must be at least 8 characters.", false);
                return;
            }
            if (password != confirm)
            {
                ShowMessage("Passwords do not match.", false);
                return;
            }

            try
            {
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    using (var tx = conn.BeginTransaction())
                    {
                        // Check if email already exists
                        string checkSql = "SELECT COUNT(*) FROM users WHERE email = @email";
                        using (var cmd = new MySqlCommand(checkSql, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@email", email);
                            int count = Convert.ToInt32(cmd.ExecuteScalar());
                            if (count > 0)
                            {
                                ShowMessage("A user with that email already exists.", false);
                                return;
                            }
                        }

                        // Generate a unique school_id for guidance staff
                        string generatedSchoolId = "GUID-" + Guid.NewGuid().ToString("N").Substring(0, 8).ToUpper();

                        // Insert into users table – now includes school_id
                        string insertUser = @"
                            INSERT INTO users (full_name, email, school_id, role, status, password, created_at)
                            VALUES (@name, @email, @sid, 'guidance', 'active', @pwd, NOW())";

                        int newUserId;
                        using (var cmd = new MySqlCommand(insertUser, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@name", fullName);
                            cmd.Parameters.AddWithValue("@email", email);
                            cmd.Parameters.AddWithValue("@sid", generatedSchoolId);
                            cmd.Parameters.AddWithValue("@pwd", password); // plain text – you can hash later
                            cmd.ExecuteNonQuery();
                            newUserId = (int)cmd.LastInsertedId;
                        }

                        // Insert into staff table for assignment purposes
                        string insertStaff = "INSERT INTO staff (FullName) VALUES (@name)";
                        using (var cmd = new MySqlCommand(insertStaff, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@name", fullName);
                            cmd.ExecuteNonQuery();
                        }

                        tx.Commit();
                    }
                }

                // Clear fields and refresh list
                txtFullName.Text = "";
                txtEmail.Text = "";
                txtPassword.Text = "";
                txtConfirmPassword.Text = "";
                LoadCounselors();
                ShowMessage("Counselor added successfully.", true);
            }
            catch (Exception ex)
            {
                ShowMessage("Error: " + ex.Message, false);
            }
        }

        protected void gvCounselors_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ToggleStatus")
            {
                int userId = Convert.ToInt32(e.CommandArgument);
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    // Toggle between active / inactive
                    string sql = @"
                        UPDATE users
                        SET status = IF(status = 'active', 'inactive', 'active')
                        WHERE user_id = @uid AND role = 'guidance'";

                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }
                }
                LoadCounselors();
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            alertBox.InnerText = message;
            alertBox.Attributes["class"] = "alert-msg " + (isSuccess ? "alert-success" : "alert-error");
            alertBox.Style["display"] = "block";
        }
    }
}
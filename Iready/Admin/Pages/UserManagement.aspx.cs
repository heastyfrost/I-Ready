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
    public partial class UserManagement : System.Web.UI.Page
    {
        private static readonly string connString =
             "Server=localhost;Database=psi;Uid=root;Pwd=1234";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                QueryMatrixDirectory();
                UpdateSummaryNodes();
            }
        }

        private void QueryMatrixDirectory()
        {
            // Matches your exact 'users' table structure and targets 'student' role allocations
            string query = @"SELECT 
                                school_id AS UserID, 
                                full_name AS FullName, 
                                email AS Email, 
                                CONCAT(program, ' ', year_level) AS Role, 
                                status AS Status 
                             FROM users 
                             WHERE role = 'student'";

            // Append filter mechanics dynamically based on user interaction
            if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                query += " AND (full_name LIKE @search OR email LIKE @search OR school_id LIKE @search)";

            // Adjust queries based on your UI filters (matching programmatic values if needed)
            if (!string.IsNullOrEmpty(ddlRole.SelectedValue))
                query += " AND program = @program";
            if (!string.IsNullOrEmpty(ddlStatus.SelectedValue))
                query += " AND status = @status";

            query += " ORDER BY full_name";

            using (MySqlConnection conn = new MySqlConnection(connString))
            {
                using (MySqlCommand cmd = new MySqlCommand(query, conn))
                {
                    if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                        cmd.Parameters.AddWithValue("@search", "%" + txtSearch.Text.Trim() + "%");
                    if (!string.IsNullOrEmpty(ddlRole.SelectedValue))
                        cmd.Parameters.AddWithValue("@program", ddlRole.SelectedValue);
                    if (!string.IsNullOrEmpty(ddlStatus.SelectedValue))
                        cmd.Parameters.AddWithValue("@status", ddlStatus.SelectedValue);

                    using (MySqlDataAdapter da = new MySqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvIdentityMatrix.DataSource = dt;
                        gvIdentityMatrix.DataBind();
                    }
                }
            }
        }

        private void UpdateSummaryNodes()
        {
            // Dynamic counter matching your actual field states
            string query = @"SELECT 
                                COUNT(*) as Total,
                                SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as Active,
                                SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as Pending 
                             FROM users WHERE role = 'student'";

            using (MySqlConnection conn = new MySqlConnection(connString))
            {
                using (MySqlCommand cmd = new MySqlCommand(query, conn))
                {
                    try
                    {
                        conn.Open();
                        using (MySqlDataReader dr = cmd.ExecuteReader())
                        {
                            if (dr.Read())
                            {
                                lblTotal.InnerText = dr["Total"] != DBNull.Value ? dr["Total"].ToString() : "0";
                                lblActive.InnerText = dr["Active"] != DBNull.Value ? dr["Active"].ToString() : "0";
                                lblPending.InnerText = dr["Pending"] != DBNull.Value ? dr["Pending"].ToString() : "0";
                            }
                        }
                    }
                    catch (Exception)
                    {
                        // Keeps metric interface stable if connection drops
                        lblTotal.InnerText = "0";
                        lblActive.InnerText = "0";
                        lblPending.InnerText = "0";
                    }
                }
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            QueryMatrixDirectory();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            QueryMatrixDirectory();
        }

        protected void gvIdentityMatrix_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ToggleState")
            {
                int index = Convert.ToInt32(e.CommandArgument);
                string userId = gvIdentityMatrix.DataKeys[index].Value.ToString();

                TableCell statusCell = gvIdentityMatrix.Rows[index].Cells[4];
                string currentStatus = statusCell.Text.Trim().ToLower();

                // Simple toggler switch engine matching standard casing constraints
                string nextStatus = (currentStatus == "active") ? "suspended" : "active";

                UpdateUserStatus(userId, nextStatus);
            }
            else if (e.CommandName == "PurgeNode")
            {
                string userId = e.CommandArgument.ToString();
                DeleteUserNode(userId);
            }
        }

        private void UpdateUserStatus(string userId, string targetStatus)
        {
            string sql = "UPDATE users SET status = @status WHERE school_id = @id";
            using (MySqlConnection conn = new MySqlConnection(connString))
            {
                using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@status", targetStatus);
                    cmd.Parameters.AddWithValue("@id", userId);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            QueryMatrixDirectory();
            UpdateSummaryNodes();

            ScriptManager.RegisterStartupScript(this, GetType(), "alert", "showToast('User state shifted to " + targetStatus + ".');", true);
        }

        private void DeleteUserNode(string userId)
        {
            string sql = "DELETE FROM users WHERE school_id = @id";
            using (MySqlConnection conn = new MySqlConnection(connString))
            {
                using (MySqlCommand cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@id", userId);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            QueryMatrixDirectory();
            UpdateSummaryNodes();
            ScriptManager.RegisterStartupScript(this, GetType(), "alert", "showToast('Target identity purged from matrix database.');", true);
        }
    }
}
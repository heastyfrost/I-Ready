using MySql.Data.MySqlClient;
using System;
using System.Configuration;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Guidance.Pages
{
    public partial class Profile : System.Web.UI.Page
    {
            private static string GetConn() =>
                ConfigurationManager.ConnectionStrings["IreadyConnection"]?.ConnectionString
                ?? "Server=localhost;Database=psi;Uid=root;Pwd=1234;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, string> GetProfile()
        {
            int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);
            var result = new Dictionary<string, string>();
            using (var conn = new MySqlConnection(GetConn()))
            {
                conn.Open();
                string sql = "SELECT full_name, email, role, status FROM users WHERE user_id = @uid";
                using (var cmd = new MySqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@uid", userId);
                    using (var r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            result["fullName"] = r["full_name"].ToString();
                            result["email"] = r["email"].ToString();
                            result["role"] = r["role"].ToString();
                            result["status"] = r["status"].ToString();
                        }
                    }
                }
            }
            return result;
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> UpdateProfile(string email)
        {
            try
            {
                int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    string sql = "UPDATE users SET email = @email WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@email", email);
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }
                }
                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return new Dictionary<string, object> { { "success", false }, { "error", ex.Message } };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Dictionary<string, object> ChangePassword(string currentPassword, string newPassword)
        {
            try
            {
                int userId = Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);
                using (var conn = new MySqlConnection(GetConn()))
                {
                    conn.Open();
                    string chk = "SELECT password FROM users WHERE user_id = @uid";
                    string stored = "";
                    using (var cmd = new MySqlCommand(chk, conn))
                    {
                        cmd.Parameters.AddWithValue("@uid", userId);
                        var res = cmd.ExecuteScalar();
                        if (res != null) stored = res.ToString();
                    }
                    if (stored != currentPassword)
                        return new Dictionary<string, object> { { "success", false }, { "error", "Current password is incorrect" } };
                    string upd = "UPDATE users SET password = @pwd WHERE user_id = @uid";
                    using (var cmd = new MySqlCommand(upd, conn))
                    {
                        cmd.Parameters.AddWithValue("@pwd", newPassword);
                        cmd.Parameters.AddWithValue("@uid", userId);
                        cmd.ExecuteNonQuery();
                    }
                }
                return new Dictionary<string, object> { { "success", true } };
            }
            catch (Exception ex)
            {
                return new Dictionary<string, object> { { "success", false }, { "error", ex.Message } };
            }
        }
    }
}
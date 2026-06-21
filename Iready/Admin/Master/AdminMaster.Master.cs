using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Admin.Master
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        // Declare the logout button control that lives in the .master file
        protected global::System.Web.UI.WebControls.Button btnLogout;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Never redirect if we are already on the Login page – breaks the loop
            if (Request.Url.AbsolutePath.ToLower().Contains("login.aspx"))
                return;

            // Admin-only guard – case‑sensitive "admin"
            if (Session["Role"] == null || Session["Role"].ToString() != "admin")
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}

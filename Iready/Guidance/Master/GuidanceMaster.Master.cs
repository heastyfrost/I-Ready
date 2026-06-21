using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Guidance.Master
{
    public partial class GuidanceMaster : System.Web.UI.MasterPage
    {
        // Ensure server control reference exists for the logout button
        protected System.Web.UI.WebControls.Button btnLogout;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null || Session["Role"].ToString() != "guidance")
                Response.Redirect("~/Login.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            if (Request.Cookies["IReady_StudentUser"] != null)
            {
                var c = new HttpCookie("IReady_StudentUser") { Expires = DateTime.Now.AddDays(-1) };
                Response.Cookies.Add(c);
            }
            Response.Redirect(ResolveUrl("~/Login.aspx"));
        }
    }
}
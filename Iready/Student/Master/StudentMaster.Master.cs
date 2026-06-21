using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready.Student.Master
{
    public partial class StudentMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Proteksyon: Siguraduhing logged in ang estudyante
            if (Session["Role"] == null || Session["Role"].ToString().ToLower() != "student")
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            if (!IsPostBack)
            {
                EvaluateGraduatingEligibility();
            }
        }

        private void EvaluateGraduatingEligibility()
        {
            // Enforce role and level restrictions cleanly on the server side
            if (Session["YearLevel"] != null)
            {
                string currentYear = Session["YearLevel"].ToString();

                // Papayagan lamang ang bagong Request Service button para sa mga 4th Year
                if (currentYear == "4" || currentYear.ToLower().Contains("4th"))
                {
                    btnRequestService.Visible = true;
                }
                else
                {
                    btnRequestService.Visible = false;
                }
            }
            else
            {
                // Strict secure state fallback structure
                btnRequestService.Visible = false;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Purge active user trace parameters from session memory
            Session.Clear();
            Session.Abandon();

            // Expire structural session identification cookies to prevent session replay attempts
            if (Request.Cookies["ASP.NET_SessionId"] != null)
            {
                HttpCookie authenticationCookie = new HttpCookie("ASP.NET_SessionId", "")
                {
                    Expires = DateTime.Now.AddDays(-2)
                };
                Response.Cookies.Add(authenticationCookie);
            }

            Response.Redirect("~/Login.aspx", true);
        }
    }
}
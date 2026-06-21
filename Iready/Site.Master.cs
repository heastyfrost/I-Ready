using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Iready
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string role = Session["Role"]?.ToString();
            if (string.IsNullOrEmpty(role))
                Response.Redirect("~/Login.aspx");

            string menuHtml = "";

            if (role == "guidance")
            {
                menuHtml = @"
                    <div class='nav-lbl'>Main</div>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/Overview.aspx""'>Overview</button>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/Students.aspx""'>Manage Students</button>
                    <div class='nav-lbl'>Assessments</div>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/AssessmentResults.aspx""'>Assessment Results</button>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/EncodeScores.aspx""'>Encode Scores</button>
                    <div class='nav-lbl'>Scheduling</div>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/ScheduleRequests.aspx""'>Schedule Requests</button>
                    <div class='nav-lbl'>Reports</div>
                    <button class='nav-btn' onclick='location.href=""Guidance/Pages/Reports.aspx""'>Reports & Export</button>
                ";
            }
            else if (role == "student")
            {
                menuHtml = @"
                    <div class='nav-lbl'>Main</div>
                    <button class='nav-btn' onclick='location.href=""Student/Pages/Dashboard.aspx""'>Dashboard</button>
                    <div class='nav-lbl'>Requests</div>
                    <button class='nav-btn' onclick='location.href=""Student/Pages/MySchedule.aspx""'>My Schedule</button>
                    <button class='nav-btn' onclick='location.href=""Student/Pages/RequestSchedule.aspx""'>Request Schedule</button>
                    <div class='nav-lbl'>Assessments</div>
                    <button class='nav-btn' onclick='location.href=""Student/Pages/MyScores.aspx""'>My Scores</button>
                    <div class='nav-lbl'>Account</div>
                    <button class='nav-btn' onclick='location.href=""Student/Pages/Profile.aspx""'>My Profile</button>
                ";
            }
            else if (role == "admin")
            {
                menuHtml = @"
                    <div class='nav-lbl'>Admin</div>
                    <button class='nav-btn' onclick='location.href=""Admin/Pages/Dashboard.aspx""'>Dashboard</button>
                    <button class='nav-btn' onclick='location.href=""Admin/Pages/Users.aspx""'>Manage Users</button>
                    <button class='nav-btn' onclick='location.href=""Admin/Pages/Settings.aspx""'>Settings</button>
                ";
            }

            dynamicMenu.Controls.Add(new LiteralControl(menuHtml));
        }
    }
}
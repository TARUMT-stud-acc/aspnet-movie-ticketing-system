using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;

namespace MovieTicketingSystem
{
    public class Global : System.Web.HttpApplication
    {

        protected void Application_Start(object sender, EventArgs e)
        {

        }

        protected void Session_Start(object sender, EventArgs e)
        {

        }

        protected void Application_BeginRequest(object sender, EventArgs e)
        {

        }

        protected void Application_AuthenticateRequest(object sender, EventArgs e)
        {

        }

        protected void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();

            // Log the error (for debugging or persistent storage)
            System.Diagnostics.Debug.WriteLine("Unhandled error: " + ex.Message);

            // Check if this is a 404 error - if so, let the custom error configuration handle it
            if (ex is HttpException httpEx && httpEx.GetHttpCode() == 404)
            {
                // Don't handle 404 errors here - let the custom error configuration handle them
                return;
            }

            // Clear the error so ASP.NET doesn't show its yellow screen of death
            Server.ClearError();

            // Redirect to your custom error page with error message as query parameter
            string errorMessage = "An unexpected error occurred. Please try again later.";
            Response.Redirect("~/error.aspx?msg=" + HttpUtility.UrlEncode(errorMessage));
        }


        protected void Session_End(object sender, EventArgs e)
        {

        }

        protected void Application_End(object sender, EventArgs e)
        {

        }
    }
}
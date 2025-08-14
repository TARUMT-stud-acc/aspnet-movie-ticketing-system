using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class UserMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                CheckUserAuthentication();
                SetPageTitle();
            }
        }

        /// <summary>
        /// Checks if user is authenticated and displays appropriate UI elements
        /// </summary>
        private void CheckUserAuthentication()
        {
            try
            {
                // Check if user is logged in via session or authentication
                if (Session["UserID"] != null && Session["UserName"] != null)
                {
                    // User is logged in
                    LoggedInPanel.Visible = true;
                    GuestPanel.Visible = false;
                    
                    // Display user name
                    UserNameLabel.Text = Session["UserName"].ToString();
                }
                else
                {
                    // User is not logged in
                    LoggedInPanel.Visible = false;
                    GuestPanel.Visible = true;
                }
            }
            catch (Exception ex)
            {
                // Log error and default to guest view
                LoggedInPanel.Visible = false;
                GuestPanel.Visible = true;
                // Log exception here if you have a logging system
            }
        }

        /// <summary>
        /// Sets the page title based on the current page
        /// </summary>
        private void SetPageTitle()
        {
            try
            {
                string pageName = System.IO.Path.GetFileNameWithoutExtension(Request.Path);
                string pageTitle = "CinemaHub - Movie Ticketing System";

                switch (pageName.ToLower())
                {
                    case "home":
                    case "default":
                        pageTitle = "CinemaHub - Your Premier Movie Experience";
                        break;
                    case "movies":
                        pageTitle = "Movies - CinemaHub";
                        break;
                    case "bookings":
                        pageTitle = "My Bookings - CinemaHub";
                        break;
                    case "forum":
                        pageTitle = "Community Forum - CinemaHub";
                        break;
                    case "profile":
                        pageTitle = "My Profile - CinemaHub";
                        break;
                    case "login":
                        pageTitle = "Login - CinemaHub";
                        break;
                    case "register":
                        pageTitle = "Register - CinemaHub";
                        break;
                    case "bookinghistory":
                        pageTitle = "Booking History - CinemaHub";
                        break;
                    case "changepassword":
                        pageTitle = "Change Password - CinemaHub";
                        break;
                    default:
                        pageTitle = $"{pageName} - CinemaHub";
                        break;
                }

                Page.Title = pageTitle;
            }
            catch (Exception ex)
            {
                // Default title if there's an error
                Page.Title = "CinemaHub - Movie Ticketing System";
            }
        }

        /// <summary>
        /// Handles logout button click event
        /// </summary>
        protected void LogoutButton_Click(object sender, EventArgs e)
        {
            try
            {
                // Clear session data
                Session.Clear();
                Session.Abandon();
                
                // Clear authentication cookies if using Forms Authentication
                if (Request.Cookies["ASP.NET_SessionId"] != null)
                {
                    Response.Cookies["ASP.NET_SessionId"].Expires = DateTime.Now.AddDays(-1);
                }

                // Redirect to home page
                Response.Redirect("~/Home.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                // Handle logout error
                // Log the error if you have a logging system
                // For now, redirect to home page anyway
                Response.Redirect("~/Home.aspx", false);
            }
        }

        /// <summary>
        /// Property to get/set the main content placeholder
        /// </summary>
        public ContentPlaceHolder MainContentPlaceHolder
        {
            get { return MainContent; }
        }

        /// <summary>
        /// Property to get the current user ID from session
        /// </summary>
        public int? CurrentUserID
        {
            get
            {
                if (Session["UserID"] != null && int.TryParse(Session["UserID"].ToString(), out int userID))
                {
                    return userID;
                }
                return null;
            }
        }

        /// <summary>
        /// Property to get the current user name from session
        /// </summary>
        public string CurrentUserName
        {
            get
            {
                return Session["UserName"]?.ToString() ?? string.Empty;
            }
        }

        /// <summary>
        /// Property to check if user is authenticated
        /// </summary>
        public bool IsUserAuthenticated
        {
            get
            {
                return Session["UserID"] != null && Session["UserName"] != null;
            }
        }

        /// <summary>
        /// Method to update user session data
        /// </summary>
        /// <param name="userID">User ID</param>
        /// <param name="userName">User Name</param>
        /// <param name="userEmail">User Email</param>
        public void UpdateUserSession(int userID, string userName, string userEmail = "")
        {
            try
            {
                Session["UserID"] = userID;
                Session["UserName"] = userName;
                
                if (!string.IsNullOrEmpty(userEmail))
                {
                    Session["UserEmail"] = userEmail;
                }

                // Update the display
                CheckUserAuthentication();
            }
            catch (Exception ex)
            {
                // Handle session update error
                throw new ApplicationException("Failed to update user session", ex);
            }
        }

        /// <summary>
        /// Method to show success message
        /// </summary>
        /// <param name="message">Success message to display</param>
        public void ShowSuccessMessage(string message)
        {
            // This method can be used by child pages to show success messages
            // You can implement a notification system here
            ScriptManager.RegisterStartupScript(this, this.GetType(), "successMessage",
                $"alert('Success: {message.Replace("'", "\\'")}');", true);
        }

        /// <summary>
        /// Method to show error message
        /// </summary>
        /// <param name="message">Error message to display</param>
        public void ShowErrorMessage(string message)
        {
            // This method can be used by child pages to show error messages
            ScriptManager.RegisterStartupScript(this, this.GetType(), "errorMessage",
                $"alert('Error: {message.Replace("'", "\\'")}');", true);
        }

        /// <summary>
        /// Method to redirect to login page if user is not authenticated
        /// </summary>
        public void RequireAuthentication()
        {
            if (!IsUserAuthenticated)
            {
                string returnUrl = HttpUtility.UrlEncode(Request.RawUrl);
                Response.Redirect($"~/Login.aspx?returnUrl={returnUrl}", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}
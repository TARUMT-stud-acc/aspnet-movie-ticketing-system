using System;
using System.Web.UI;

namespace MovieTicketingSystem
{
    public partial class Home : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Initialize home page data
                InitializeHomePage();
            }
        }

        private void InitializeHomePage()
        {
            // In a real application, you would load featured movies, upcoming releases, etc.
            // For now, we'll use the hardcoded data from the ASPX page
        }

        #region Button Click Handlers

        protected void BrowseMoviesBtn_Click(object sender, EventArgs e)
        {
            // Navigate to movies page
            Response.Redirect("~/MovieList.aspx");
        }

        protected void JoinForumBtn_Click(object sender, EventArgs e)
        {
            // Navigate to forum page
            Response.Redirect("~/Forum.aspx");
        }

        protected void ViewHistoryBtn_Click(object sender, EventArgs e)
        {
            // Navigate to post history page
            Response.Redirect("~/PostHistory.aspx");
        }

        protected void WriteReviewBtn_Click(object sender, EventArgs e)
        {
            // Navigate to review page (you can create this later)
            Response.Redirect("~/Forum.aspx");
        }

        protected void BookTicket_Click(object sender, EventArgs e)
        {
            // Navigate to booking page
            Response.Redirect("~/MovieList.aspx");
        }

        protected void ViewDetails_Click(object sender, EventArgs e)
        {
            // Navigate to movie details page
            Response.Redirect("~/MovieDetails.aspx");
        }

        protected void NotifyMe_Click(object sender, EventArgs e)
        {
            // Show notification that user will be notified when movie is available
            ScriptManager.RegisterStartupScript(this, GetType(), "NotifyMe", 
                "showNotification('You will be notified when tickets are available!', 'success');", true);
        }



        #endregion

        #region Utility Methods



        #endregion
    }
} 
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class error : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["ErrorMessage"] != null)
            {
                lblError.Text = Session["ErrorMessage"].ToString();
                lblError.Visible = true;

                // Clear so it doesn’t persist on refresh
                Session.Remove("ErrorMessage");
            }
            else
            {
                // Fallback message if someone navigates directly
                lblError.Text = "An unexpected error occurred. Please try again later.";
                lblError.Visible = true;
            }
        }

    }
}
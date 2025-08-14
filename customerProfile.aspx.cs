using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class customerProfile : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFirstName.Text = "John";
                txtLastName.Text = "Doe";
                txtPhone.Text = "012-3456789";
                txtEmail.Text = "john.doe@example.com";
            }
        }

        protected void btnEditProfile_Click(object sender, EventArgs e)
        {
            // Enable editing
            txtFirstName.ReadOnly = false;
            txtLastName.ReadOnly = false;
            txtPhone.ReadOnly = false;
            txtEmail.ReadOnly = false;

            // Toggle buttons
            mainButtons.Visible = false;
            editButtons.Visible = true;
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            // Disable editing
            txtFirstName.ReadOnly = true;
            txtLastName.ReadOnly = true;
            txtPhone.ReadOnly = true;
            txtEmail.ReadOnly = true;

            // Hide edit buttons, show main
            editButtons.Visible = false;
            mainButtons.Visible = true;
        }

        protected void btnSaveChanges_Click(object sender, EventArgs e)
        {
            // Disable editing
            txtFirstName.ReadOnly = true;
            txtLastName.ReadOnly = true;
            txtPhone.ReadOnly = true;
            txtEmail.ReadOnly = true;

            // Switch buttons back
            editButtons.Visible = false;
            mainButtons.Visible = true;
        }

        protected void btnDeleteAccount_Click(object sender, EventArgs e)
        {
            try
            {
                Session.Clear();
                Session.Abandon();

                // Redirect to login page
                Response.Redirect("~/login.aspx");
            }
            catch (Exception ex)
            {
                // Handle any errors
                ClientScript.RegisterStartupScript(this.GetType(), "alert",
                    "alert('An error occurred while deleting the account. Please try again.');", true);
            }
        }
    }
}
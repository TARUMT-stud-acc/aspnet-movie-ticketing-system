using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            UpdateFieldVisibility();
        }

        protected void UserType_CheckedChanged(object sender, EventArgs e)
        {
            UpdateFieldVisibility();
            ClearFields();
        }

        private void UpdateFieldVisibility()
        {
            if (rbAdmin.Checked)
            {
                pnlCustomerFields.Visible = false;
                pnlAdminFields.Visible = true;

                // Disable customer validators
                rfvEmail.Enabled = false;
                revEmail.Enabled = false;
                rfvPassword.Enabled = false;

                // Enable admin validators
                rfvAdminEmail.Enabled = true;       // Note: using rfvAdminID
                revAdminEmail.Enabled = true;       // Note: using revAdminID
                rfvAdminPassword.Enabled = true;
            }
            else
            {
                pnlCustomerFields.Visible = true;
                pnlAdminFields.Visible = false;

                // Enable customer validators
                rfvEmail.Enabled = true;
                revEmail.Enabled = true;
                rfvPassword.Enabled = true;

                // Disable admin validators
                rfvAdminID.Enabled = false;
                revAdminID.Enabled = false;
                rfvAdminPassword.Enabled = false;
            }
        }

        private void ClearFields()
        {
            txtEmail.Text = "";
            txtPassword.Text = "";
            txtAdminID.Text = "";
            txtAdminPassword.Text = "";
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (rbAdmin.Checked)
            {
                Response.Redirect("Dashboard.aspx");
            }
            else
            {
                Response.Redirect("Home.aspx");
            }
        }
    }
}
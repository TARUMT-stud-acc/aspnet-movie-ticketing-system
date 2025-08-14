using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class forgotPw : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                mvPasswordRecovery.ActiveViewIndex = 0;
                hfCurrentStep.Value = "1";
            }
        }

        protected void btnVerifyEmail_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 1;
            hfCurrentStep.Value = "2";

            string email = txtEmail.Text.Trim().ToLower();
            if (!string.IsNullOrEmpty(email) && email != "test@gmail.com" && email != "user@example.com")
            {
                lblEmailError.Visible = true;
            }
            else
            {
                lblEmailError.Visible = false;
            }
        }

        protected void btnVerifyAnswer_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 2;
            hfCurrentStep.Value = "3";

            string answer = txtSecurityAnswer.Text.Trim().ToLower();
            if (!string.IsNullOrEmpty(answer) && answer != "buddy" && answer != "fluffy" && answer != "max")
            {
                lblSecurityError.Visible = true;
            }
            else
            {
                lblSecurityError.Visible = false;
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 3;
            hfCurrentStep.Value = "4";
        }

        protected void btnBackToEmail_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 0;
            hfCurrentStep.Value = "1";
            lblSecurityError.Visible = false;
            lblEmailError.Visible = false;
        }

        protected void btnBackToSecurity_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 1;
            hfCurrentStep.Value = "2";
        }
    }
}
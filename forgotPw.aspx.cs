using static MovieTicketingSystem.MovieManagement;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class forgotPw : System.Web.UI.Page
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                mvPasswordRecovery.ActiveViewIndex = 0;
                hfCurrentStep.Value = "1";
                SessionManager.ClearSession();
                Session.Remove("RecoveryEmail");
                Session.Remove("RecoveryUserID");
            }
        }

        // Page-level error handling
        protected void Page_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();

            if (ex != null)
            {
                LogError("Page_Error", ex);

                // Clear the error
                Server.ClearError();

                // Set session error message and redirect to error page for critical errors
                Session["ErrorMessage"] = "A system error occurred. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        protected void btnVerifyEmail_Click(object sender, EventArgs e)
        {
            try
            {
                if (ValidateEmailInput())
                {
                    VerifyUserEmail();
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.EmailNotFound);
                ShowFieldError(errorMessage, lblEmailError);
            }
        }

        protected void btnVerifyAnswer_Click(object sender, EventArgs e)
        {
            try
            {
                if (ValidateSecurityAnswerInput())
                {
                    VerifySecurityAnswer();
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.SecurityAnswerIncorrect);
                ShowFieldError(errorMessage, lblSecurityError);
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            try
            {
                if (ValidateNewPasswordInput())
                {
                    UpdateUserPassword();
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.PasswordResetFailed);
                ShowErrorMessage(errorMessage);
            }
        }

        protected void btnBackToEmail_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 0;
            hfCurrentStep.Value = "1";
            lblEmailError.Visible = false;
            txtEmail.Text = "";
            Session.Remove("RecoveryEmail");
        }

        protected void btnBackToSecurity_Click(object sender, EventArgs e)
        {
            mvPasswordRecovery.ActiveViewIndex = 1;
            hfCurrentStep.Value = "2";
            lblSecurityError.Visible = false;
            txtSecurityAnswer.Text = "";
        }

        private bool ValidateEmailInput()
        {
            lblEmailError.Visible = false;
            string email = SecurityHelper.SanitizeInput(txtEmail.Text);

            if (string.IsNullOrWhiteSpace(email))
            {
                ShowFieldError("Please enter your email address.", lblEmailError);
                return false;
            }

            if (!SecurityHelper.IsValidEmail(email.Trim()))
            {
                ShowFieldError("Please enter a valid email address.", lblEmailError);
                return false;
            }

            return true;
        }

        private bool ValidateSecurityAnswerInput()
        {
            lblSecurityError.Visible = false;
            string answer = SecurityHelper.SanitizeInput(txtSecurityAnswer.Text);

            if (string.IsNullOrWhiteSpace(answer))
            {
                ShowFieldError("Please provide your security answer.", lblSecurityError);
                return false;
            }

            return true;
        }

        private bool ValidateNewPasswordInput()
        {
            string password = txtNewPassword.Text;
            string confirmPassword = txtConfirmNewPassword.Text;

            if (string.IsNullOrWhiteSpace(password))
            {
                ShowErrorMessage("New password is required.");
                return false;
            }

            string passwordStrength = SecurityHelper.CheckPasswordStrength(password);
            if (passwordStrength.StartsWith("Weak") || password.Length < 6)
            {
                ShowErrorMessage("Password must be at least 6 characters long and contain a mix of letters and numbers.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(confirmPassword))
            {
                ShowErrorMessage("Please confirm your new password.");
                return false;
            }

            if (password != confirmPassword)
            {
                ShowErrorMessage("Passwords do not match.");
                return false;
            }

            return true;
        }

        private void VerifyUserEmail()
        {
            string email = SecurityHelper.SanitizeInput(txtEmail.Text.Trim().ToLower());

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_GetUserByEmailSecure", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@Email", email);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Store email and user ID in session for next step
                                Session["RecoveryEmail"] = email;
                                Session["RecoveryUserID"] = reader["UserID"].ToString();

                                // Set security question for display - FIX: Get actual question from database
                                string securityQuestion = reader["SecurityQuestion"].ToString();
                                txtSecurityQuestionDisplay.Text = securityQuestion;

                                // Move to next step
                                mvPasswordRecovery.ActiveViewIndex = 1;
                                hfCurrentStep.Value = "2";
                                lblEmailError.Visible = false;
                            }
                            else
                            {
                                ShowFieldError("The email address is not registered in our system.", lblEmailError);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the actual error for debugging
                System.Diagnostics.Debug.WriteLine($"Database Error: {ex.Message}");
                ShowFieldError("Unable to verify email. Please try again later.", lblEmailError);
            }
        }

        private void VerifySecurityAnswer()
        {
            if (Session["RecoveryEmail"] == null)
            {
                ShowErrorMessage("Session expired. Please start over.");
                mvPasswordRecovery.ActiveViewIndex = 0;
                hfCurrentStep.Value = "1";
                return;
            }

            string email = Session["RecoveryEmail"].ToString();
            string securityAnswer = SecurityHelper.SanitizeInput(txtSecurityAnswer.Text.Trim());
            string encryptedAnswer = SecurityHelper.EncryptPassword(securityAnswer);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_ValidateSecurityAnswerSecure", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@Email", email);
                        cmd.Parameters.AddWithValue("@SecurityAnswer", encryptedAnswer);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Security answer is correct - move to password reset
                                mvPasswordRecovery.ActiveViewIndex = 2;
                                hfCurrentStep.Value = "3";
                                lblSecurityError.Visible = false;
                            }
                            else
                            {
                                ShowFieldError("The security answer provided is incorrect. Please try again.", lblSecurityError);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Database Error: {ex.Message}");
                ShowFieldError("Unable to verify security answer. Please try again later.", lblSecurityError);
            }
        }

        private void UpdateUserPassword()
        {
            if (Session["RecoveryEmail"] == null)
            {
                ShowErrorMessage("Session expired. Please start over.");
                mvPasswordRecovery.ActiveViewIndex = 0;
                hfCurrentStep.Value = "1";
                return;
            }

            string email = Session["RecoveryEmail"].ToString();
            string newPassword = txtNewPassword.Text.Trim();
            string encryptedPassword = SecurityHelper.EncryptPassword(newPassword);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_UpdatePasswordSecure", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@Email", email);
                        cmd.Parameters.AddWithValue("@NewPassword", encryptedPassword);
                        cmd.Parameters.AddWithValue("@UpdateDate", DateTime.Now);

                        conn.Open();
                        object result = cmd.ExecuteScalar();
                        int rowsAffected = result != null ? Convert.ToInt32(result) : 0;

                        if (rowsAffected > 0)
                        {
                            // Password updated successfully
                            mvPasswordRecovery.ActiveViewIndex = 3;
                            hfCurrentStep.Value = "4";

                            // Clear session data for security
                            Session.Remove("RecoveryEmail");
                            Session.Remove("RecoveryUserID");
                        }
                        else
                        {
                            ShowErrorMessage("Password reset failed. Please try again.");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Database Error: {ex.Message}");
                ShowErrorMessage("Unable to reset password. Please try again later.");
            }
        }

        private void ShowFieldError(string message, Label errorLabel)
        {
            errorLabel.Text = message;
            errorLabel.Visible = true;
        }

        private void ShowErrorMessage(string message)
        {
            string script = $"alert('{message.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
        }
    }
}
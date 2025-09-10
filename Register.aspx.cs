using static MovieTicketingSystem.MovieManagement;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class Register : System.Web.UI.Page
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Use the safe session clear for auth pages
                SessionManager.ClearSessionForAuth();
                txtFullName.Focus();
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

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            try
            {
                // Since CausesValidation=true, ASP.NET validators already ran
                if (!Page.IsValid)
                {
                    return; // Stop if client-side validation failed
                }

                if (ValidateRegistrationForm())
                {
                    RegisterNewUser();
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.RegistrationFailed);
                ShowErrorMessage(errorMessage);
            }
        }

        private bool ValidateRegistrationForm()
        {
            // Sanitize all inputs
            string fullName = SecurityHelper.SanitizeInput(txtFullName.Text);
            string email = SecurityHelper.SanitizeInput(txtEmail.Text);
            string password = txtPassword.Text;
            string confirmPassword = txtConfirmPassword.Text;
            string securityAnswer = SecurityHelper.SanitizeInput(txtSecurityAnswer.Text);

            // Validate Full Name
            if (string.IsNullOrWhiteSpace(fullName))
            {
                ShowErrorMessage("Full name is required.");
                return false;
            }

            if (!System.Text.RegularExpressions.Regex.IsMatch(fullName.Trim(), @"^[a-zA-Z\s]+$"))
            {
                ShowErrorMessage("Full name must only contain letters and spaces.");
                return false;
            }

            // Validate Email
            if (string.IsNullOrWhiteSpace(email))
            {
                ShowErrorMessage("Email address is required.");
                return false;
            }

            if (!SecurityHelper.IsValidEmail(email.Trim()))
            {
                ShowErrorMessage("Please enter a valid email address.");
                return false;
            }

            // Validate Password
            if (string.IsNullOrWhiteSpace(password))
            {
                ShowErrorMessage("Password is required.");
                return false;
            }

            string passwordStrength = SecurityHelper.CheckPasswordStrength(password);
            if (passwordStrength.StartsWith("Weak") || password.Length < 6)
            {
                ShowErrorMessage("Password must be at least 6 characters long and contain a mix of letters and numbers.");
                return false;
            }

            // Validate Confirm Password
            if (string.IsNullOrWhiteSpace(confirmPassword))
            {
                ShowErrorMessage("Please confirm your password.");
                return false;
            }

            if (password != confirmPassword)
            {
                ShowErrorMessage("Passwords do not match.");
                return false;
            }

            // Validate Security Question
            if (string.IsNullOrEmpty(ddlSecurityQuestion.SelectedValue))
            {
                ShowErrorMessage("Please select a security question.");
                return false;
            }

            // Validate Security Answer
            if (string.IsNullOrWhiteSpace(securityAnswer))
            {
                ShowErrorMessage("Security answer is required.");
                return false;
            }

            return true;
        }

        private void RegisterNewUser()
        {
            string fullName = SecurityHelper.SanitizeInput(txtFullName.Text.Trim());
            string email = SecurityHelper.SanitizeInput(txtEmail.Text.Trim().ToLower());
            string password = txtPassword.Text.Trim();
            string securityQuestion = GetSecurityQuestionText(ddlSecurityQuestion.SelectedValue);
            string securityAnswer = SecurityHelper.SanitizeInput(txtSecurityAnswer.Text.Trim());

            // Encrypt password and security answer using your SecurityHelper
            string encryptedPassword = SecurityHelper.EncryptPassword(password);
            string encryptedAnswer = SecurityHelper.EncryptPassword(securityAnswer);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    // Check if email already exists first
                    string checkEmailQuery = "SELECT COUNT(*) FROM Users WHERE Email = @Email";
                    using (SqlCommand checkCmd = new SqlCommand(checkEmailQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", email);
                        conn.Open();
                        int emailCount = (int)checkCmd.ExecuteScalar();

                        if (emailCount > 0)
                        {
                            ShowErrorMessage("Email address is already registered. Please use a different email or try logging in.");
                            return;
                        }
                    }

                    // Insert new user - matches your actual database schema
                    string insertQuery = @"INSERT INTO Users (UserName, Email, Password, UserType, SecurityQuestion, SecurityAnswer, RegistrationDate) 
                                  VALUES (@UserName, @Email, @Password, @UserType, @SecurityQuestion, @SecurityAnswer, @RegistrationDate)";

                    using (SqlCommand cmd = new SqlCommand(insertQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserName", fullName);
                        cmd.Parameters.AddWithValue("@Email", email);
                        cmd.Parameters.AddWithValue("@Password", encryptedPassword);
                        cmd.Parameters.AddWithValue("@UserType", "Customer"); // Default user type from your schema
                        cmd.Parameters.AddWithValue("@SecurityQuestion", securityQuestion);
                        cmd.Parameters.AddWithValue("@SecurityAnswer", encryptedAnswer);
                        cmd.Parameters.AddWithValue("@RegistrationDate", DateTime.Now);

                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            ShowSuccessMessage("Registration successful! Please login with your credentials.");
                            ClearRegistrationForm();

                            // Auto-redirect to login page after delay
                            string script = @"
                        setTimeout(function() {
                            window.location.href = 'login.aspx';
                        }, 3000);
                    ";
                            ClientScript.RegisterStartupScript(this.GetType(), "redirect", script, true);
                        }
                        else
                        {
                            ShowErrorMessage("Registration failed. Please try again.");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Use your ErrorHandler for proper error management
                ErrorHandler.ErrorCode errorCode = ErrorHandler.GetDatabaseErrorCode(ex);
                string errorMessage = ErrorHandler.HandleError(ex, errorCode);
                ShowErrorMessage(errorMessage);
            }
        }

        private string GetSecurityQuestionText(string value)
        {
            switch (value)
            {
                case "pet":
                    return "What was the name of your first pet?";
                case "town":
                    return "What is the name of the town where you were born?";
                case "school":
                    return "What is the name of your favourite game?";
                case "movie":
                    return "What was your favorite childhood movie?";
                default:
                    return "";
            }
        }

        private void ClearRegistrationForm()
        {
            txtFullName.Text = "";
            txtEmail.Text = "";
            txtPassword.Text = "";
            txtConfirmPassword.Text = "";
            ddlSecurityQuestion.SelectedIndex = 0;
            txtSecurityAnswer.Text = "";
        }

        private void ShowErrorMessage(string message)
        {
            // Temporarily show raw error for debugging (REMOVE IN PRODUCTION)
            string script = $"alert('DEBUG: {message.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);

            // Also show sanitized version
            string sanitizedMessage = ErrorHandler.SanitizeErrorMessage(message);
            string script2 = $"console.log('Sanitized: {sanitizedMessage}');";
            ClientScript.RegisterStartupScript(this.GetType(), "console", script2, true);
        }

        private void ShowSuccessMessage(string message)
        {
            string script = $@"
                alert('{message}');
            ";
            ClientScript.RegisterStartupScript(this.GetType(), "success", script, true);
        }
    }
}
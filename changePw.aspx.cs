using static MovieTicketingSystem.MovieManagement;
using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class changePw : System.Web.UI.Page
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in and is a customer
            if (!SessionManager.IsLoggedIn || !SessionManager.IsCustomer)
            {
                Response.Redirect("~/login.aspx", false);
                return;
            }

            if (!IsPostBack)
            {
                // Clear any error messages
                lblPasswordError.Visible = false;

                // Set focus to current password field
                txtCurrentPassword.Focus();
            }

            // Refresh session to prevent timeout
            SessionManager.RefreshSession();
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

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            // Clear previous messages
            lblPasswordMessage.Text = "";
            lblPasswordMessage.Visible = true;

            // Collect all errors
            string errorMessage = "";

            string currentPassword = txtCurrentPassword.Text.Trim();
            string newPassword = txtNewPassword.Text.Trim();
            string confirmPassword = txtConfirmNewPassword.Text.Trim();

            // Validate input fields
            if (string.IsNullOrWhiteSpace(currentPassword))
                errorMessage += "• Current password is required.<br/>";

            if (string.IsNullOrWhiteSpace(newPassword))
                errorMessage += "• New password is required.<br/>";
            else if (newPassword.Length < 6)
                errorMessage += "• New password must be at least 6 characters long.<br/>";

            if (string.IsNullOrWhiteSpace(confirmPassword))
                errorMessage += "• Please confirm your new password.<br/>";

            if (!string.IsNullOrEmpty(newPassword) && !string.IsNullOrEmpty(confirmPassword) && newPassword != confirmPassword)
                errorMessage += "• New passwords do not match.<br/>";

            if (!string.IsNullOrEmpty(currentPassword) && !string.IsNullOrEmpty(newPassword) && currentPassword == newPassword)
                errorMessage += "• New password must be different from your current password.<br/>";

            if (!string.IsNullOrEmpty(newPassword))
            {
                string strengthMessage = SecurityHelper.CheckPasswordStrength(newPassword);
                if (strengthMessage != "Strong" && strengthMessage != "Medium")
                    errorMessage += $"• {strengthMessage}<br/>";
            }

            // If there are errors, display them and stop
            if (!string.IsNullOrEmpty(errorMessage))
            {
                lblPasswordMessage.Text = errorMessage;
                lblPasswordMessage.ForeColor = System.Drawing.Color.Red;
                return;
            }

            try
            {
                int userID = Convert.ToInt32(SessionManager.UserID);

                // Verify current password and update to new password
                if (ChangeUserPassword(userID, currentPassword, newPassword))
                {
                    ClearPasswordFields();

                    // Show pop-up success message and redirect to previous page
                    string script = "alert('Your password has been changed successfully!');" +
                                    "window.location='customerProfile.aspx';";
                    ClientScript.RegisterStartupScript(this.GetType(), "PasswordChanged", script, true);
                }
                else
                {
                    lblPasswordMessage.Text = "Current password is incorrect. Please try again.";
                    lblPasswordMessage.ForeColor = System.Drawing.Color.Red;
                    ClearPasswordFields();
                }
            }
            catch (Exception ex)
            {
                string dbError = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                lblPasswordMessage.Text = dbError;
                lblPasswordMessage.ForeColor = System.Drawing.Color.Red;
                ClearPasswordFields();
            }
        }



        /// <summary>
        /// Validates password input requirements
        /// </summary>
        private bool ValidatePasswordInput()
        {
            bool isValid = true;
            string errorMessage = "";

            // Check current password
            if (string.IsNullOrWhiteSpace(txtCurrentPassword.Text))
            {
                errorMessage += "Current password is required.\n";
                isValid = false;
            }

            // Check new password
            if (string.IsNullOrWhiteSpace(txtNewPassword.Text))
            {
                errorMessage += "New password is required.\n";
                isValid = false;
            }
            else if (txtNewPassword.Text.Length < 6)
            {
                errorMessage += "New password must be at least 6 characters long.\n";
                isValid = false;
            }

            // Check confirm password
            if (string.IsNullOrWhiteSpace(txtConfirmNewPassword.Text))
            {
                errorMessage += "Please confirm your new password.\n";
                isValid = false;
            }

            if (!isValid)
            {
                ShowErrorMessage(errorMessage.TrimEnd('\n'));
            }

            return isValid;
        }

        /// <summary>
        /// Changes user password in database
        /// </summary>
        private bool ChangeUserPassword(int userID, string currentPassword, string newPassword)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    // First, verify current password
                    string verifyQuery = @"SELECT Password FROM Users 
                                         WHERE UserID = @UserID AND UserType = 'Customer'";

                    using (SqlCommand verifyCmd = new SqlCommand(verifyQuery, conn))
                    {
                        verifyCmd.Parameters.AddWithValue("@UserID", userID);

                        conn.Open();
                        object result = verifyCmd.ExecuteScalar();

                        if (result == null)
                        {
                            ShowErrorMessage("User account not found. Please login again.");
                            return false;
                        }

                        string storedPassword = result.ToString();

                        // Verify current password
                        if (!SecurityHelper.ValidatePassword(currentPassword, storedPassword))
                        {
                            return false; // Current password is incorrect
                        }
                    }

                    // Current password is correct, now update to new password
                    string updateQuery = @"UPDATE Users 
                                         SET Password = @NewPassword 
                                         WHERE UserID = @UserID AND UserType = 'Customer'";

                    using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn))
                    {
                        string encryptedNewPassword = SecurityHelper.EncryptPassword(newPassword);

                        updateCmd.Parameters.AddWithValue("@UserID", userID);
                        updateCmd.Parameters.AddWithValue("@NewPassword", encryptedNewPassword);

                        int rowsAffected = updateCmd.ExecuteNonQuery();
                        return rowsAffected > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the error but don't expose details to user
                ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                throw; // Re-throw to be handled by calling method
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            Response.Redirect("customerProfile.aspx", false);
        }

        protected void btnBackToDashboard_Click(object sender, EventArgs e)
        {
            Response.Redirect("customerProfile.aspx", false);
        }

        protected void btnGoToLogin_Click(object sender, EventArgs e)
        {
            try
            {
                // Clear session and redirect to login
                SessionManager.ClearSession();
                Response.Redirect("login.aspx", false);
            }
            catch (Exception)
            {
                // If session clear fails, still redirect
                Response.Redirect("login.aspx", false);
            }
        }

        /// Clear all password fields
        private void ClearPasswordFields()
        {
            txtCurrentPassword.Text = string.Empty;
            txtNewPassword.Text = string.Empty;
            txtConfirmNewPassword.Text = string.Empty;
        }

        /// Display error message to user
        private void ShowErrorMessage(string message)
        {
            lblPasswordMessage.Text = message;
            lblPasswordMessage.ForeColor = System.Drawing.Color.Red;
            lblPasswordMessage.Visible = true;
        }

        protected void txtCurrentPassword_TextChanged(object sender, EventArgs e)
        {
            lblPasswordMessage.Text = "";
        }
        protected void txtNewPassword_TextChanged(object sender, EventArgs e)
        {
            lblPasswordMessage.Text = "";
        }
        protected void txtConfirmNewPassword_TextChanged(object sender, EventArgs e)
        {
            lblPasswordMessage.Text = "";
        }

    }
}
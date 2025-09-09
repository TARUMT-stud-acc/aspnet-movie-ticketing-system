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

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            lblPasswordError.Visible = false;

            // Validate input fields
            if (!ValidatePasswordInput())
            {
                return;
            }

            try
            {
                int userID = Convert.ToInt32(SessionManager.UserID);
                string currentPassword = txtCurrentPassword.Text.Trim();
                string newPassword = txtNewPassword.Text.Trim();
                string confirmPassword = txtConfirmNewPassword.Text.Trim();

                // Validate passwords match
                if (newPassword != confirmPassword)
                {
                    ShowErrorMessage("New passwords do not match.");
                    return;
                }

                // Validate new password strength
                string strengthMessage = SecurityHelper.CheckPasswordStrength(newPassword);
                if (strengthMessage != "Strong" && strengthMessage != "Medium")
                {
                    ShowErrorMessage(strengthMessage);
                    return;
                }

                // Check if new password is different from current
                if (currentPassword == newPassword)
                {
                    ShowErrorMessage("New password must be different from your current password.");
                    return;
                }

                // Verify current password and update to new password
                if (ChangeUserPassword(userID, currentPassword, newPassword))
                {
                    // Password changed successfully
                    ClearPasswordFields();
                    mvChangePassword.ActiveViewIndex = 1; // Show success view
                }
                else
                {
                    lblPasswordError.Visible = true;
                    ClearPasswordFields();
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                ShowErrorMessage(errorMessage);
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

        /// <summary>
        /// Clear all password fields
        /// </summary>
        private void ClearPasswordFields()
        {
            txtCurrentPassword.Text = string.Empty;
            txtNewPassword.Text = string.Empty;
            txtConfirmNewPassword.Text = string.Empty;
        }

        /// <summary>
        /// Display error message to user
        /// </summary>
        private void ShowErrorMessage(string message)
        {
            string sanitizedMessage = ErrorHandler.SanitizeErrorMessage(message);
            string script = $"alert('Error: {sanitizedMessage.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
        }

        /// <summary>
        /// Display success message to user
        /// </summary>
        private void ShowSuccessMessage(string message)
        {
            string script = $"alert('{message.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
        }
    }
}
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class customerProfile : System.Web.UI.Page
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
                LoadCustomerProfile();
            }

            // Refresh session to prevent timeout
            SessionManager.RefreshSession();
        }

        /// <summary>
        /// Loads customer profile data from database
        /// </summary>
        private void LoadCustomerProfile()
        {
            try
            {
                int userID = Convert.ToInt32(SessionManager.UserID);

                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string query = @"SELECT UserID, UserName, Email, PhoneNumber 
                                   FROM Users 
                                   WHERE UserID = @UserID AND UserType = 'Customer'";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userID);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Populate form fields with database data
                                txtUserName.Text = reader["UserName"]?.ToString() ?? "";
                                txtEmail.Text = reader["Email"]?.ToString() ?? "";
                                txtPhone.Text = reader["PhoneNumber"]?.ToString() ?? "";
                            }
                            else
                            {
                                ShowErrorMessage("Profile not found. Please login again.");
                                SessionManager.ClearSession();
                                Response.Redirect("~/login.aspx", false);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                ShowErrorMessage(errorMessage);
            }
        }

        /// <summary>
        /// Enable editing mode
        /// </summary>
        protected void btnEditProfile_Click(object sender, EventArgs e)
        {
            try
            {
                // Enable editing for all fields
                txtUserName.ReadOnly = false;
                txtPhone.ReadOnly = false;
                txtEmail.ReadOnly = false;

                // Toggle buttons
                mainButtons.Visible = false;
                editButtons.Visible = true;

                // Store original values in ViewState for cancellation
                ViewState["OriginalUserName"] = txtUserName.Text;
                ViewState["OriginalPhone"] = txtPhone.Text;
                ViewState["OriginalEmail"] = txtEmail.Text;

                // Clear placeholder if phone is empty and update placeholder for editing
                if (string.IsNullOrEmpty(txtPhone.Text))
                {
                    txtPhone.Attributes["placeholder"] = "e.g., 0123456789 or 01123456789";
                }

                // Show edit instructions via JavaScript
                string script = "showEditInstructions();";
                ClientScript.RegisterStartupScript(this.GetType(), "showInstructions", script, true);
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError);
                ShowErrorMessage(errorMessage);
            }
        }

        /// <summary>
        /// Cancel editing and restore original values
        /// </summary>
        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            try
            {
                // Restore original values
                txtUserName.Text = ViewState["OriginalUserName"]?.ToString() ?? "";
                txtPhone.Text = ViewState["OriginalPhone"]?.ToString() ?? "";
                txtEmail.Text = ViewState["OriginalEmail"]?.ToString() ?? "";

                // Disable editing
                SetReadOnlyMode();

                // Hide edit instructions via JavaScript
                string script = "hideEditInstructions();";
                ClientScript.RegisterStartupScript(this.GetType(), "hideInstructions", script, true);
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError);
                ShowErrorMessage(errorMessage);

                // Reload profile data to ensure consistency
                LoadCustomerProfile();
                SetReadOnlyMode();
            }
        }

        /// <summary>
        /// Save changes to database
        /// </summary>
        protected void btnSaveChanges_Click(object sender, EventArgs e)
        {
            if (!ValidateProfileInput())
            {
                return;
            }

            try
            {
                int userID = Convert.ToInt32(SessionManager.UserID);
                string userName = SecurityHelper.SanitizeInput(txtUserName.Text.Trim());
                string email = SecurityHelper.SanitizeInput(txtEmail.Text.Trim().ToLower());
                string phone = SecurityHelper.SanitizeInput(txtPhone.Text.Trim());

                // Allow empty phone number (it's optional)
                if (string.IsNullOrEmpty(phone))
                {
                    phone = null;
                }

                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string updateQuery = @"UPDATE Users 
                                 SET UserName = @UserName, 
                                     Email = @Email, 
                                     PhoneNumber = @PhoneNumber 
                                 WHERE UserID = @UserID AND UserType = 'Customer'";

                    // First check if email is already taken by another user
                    string checkEmailQuery = @"SELECT COUNT(*) FROM Users 
                                     WHERE Email = @Email AND UserID != @UserID";

                    using (SqlCommand checkCmd = new SqlCommand(checkEmailQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", email);
                        checkCmd.Parameters.AddWithValue("@UserID", userID);

                        conn.Open();
                        int emailCount = Convert.ToInt32(checkCmd.ExecuteScalar());

                        if (emailCount > 0)
                        {
                            ShowErrorMessage("The email address is already registered to another account.");
                            return;
                        }
                    }

                    // Update the profile
                    using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn))
                    {
                        updateCmd.Parameters.AddWithValue("@UserID", userID);
                        updateCmd.Parameters.AddWithValue("@UserName", userName);
                        updateCmd.Parameters.AddWithValue("@Email", email);
                        updateCmd.Parameters.AddWithValue("@PhoneNumber", (object)phone ?? DBNull.Value);

                        int rowsAffected = updateCmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            // Update successful
                            SetReadOnlyMode();

                            // Update session data
                            SessionManager.Email = email;
                            SessionManager.UserName = userName;

                            ShowSuccessMessage("Profile updated successfully!");

                            // Hide edit instructions via JavaScript
                            string script = "hideEditInstructions();";
                            ClientScript.RegisterStartupScript(this.GetType(), "hideInstructions", script, true);
                        }
                        else
                        {
                            ShowErrorMessage("Failed to update profile. Please try again.");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                ShowErrorMessage(errorMessage);
            }
        }

        /// <summary>
        /// Delete customer account
        /// </summary>
        protected void btnDeleteAccount_Click(object sender, EventArgs e)
        {
            try
            {
                int userID = Convert.ToInt32(SessionManager.UserID);

                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    string deleteQuery = @"DELETE FROM Users 
                                         WHERE UserID = @UserID AND UserType = 'Customer'";

                    using (SqlCommand cmd = new SqlCommand(deleteQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userID);

                        conn.Open();
                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            // Account deleted successfully
                            SessionManager.ClearSession();
                            Response.Redirect("~/login.aspx?message=Account deleted successfully", false);
                        }
                        else
                        {
                            ShowErrorMessage("Failed to delete account. Please contact support.");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string errorMessage = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError);
                ShowErrorMessage(errorMessage);
            }
        }

        /// <summary>
        /// Handle logout functionality
        /// </summary>
        protected void btnLogout_Click(object sender, EventArgs e)
        {
            try
            {
                SessionManager.ClearSession();
                Response.Redirect("~/login.aspx", false);
            }
            catch (Exception)
            {
                try
                {
                    Session.Clear();
                    Session.Abandon();
                }
                catch { }

                Response.Redirect("~/login.aspx", false);
            }
        }

        /// <summary>
        /// Validates profile input fields
        /// </summary>
        private bool ValidateProfileInput()
        {
            bool isValid = true;
            string errorMessage = "";

            // Validate Username
            if (string.IsNullOrWhiteSpace(txtUserName.Text))
            {
                errorMessage += "Username is required.\n";
                isValid = false;
            }
            else if (txtUserName.Text.Trim().Length > 100)
            {
                errorMessage += "Username cannot exceed 100 characters.\n";
                isValid = false;
            }

            // Validate Email
            string email = txtEmail.Text.Trim();
            if (string.IsNullOrWhiteSpace(email))
            {
                errorMessage += "Email address is required.\n";
                isValid = false;
            }
            else if (!SecurityHelper.IsValidEmail(email))
            {
                errorMessage += "Please enter a valid email address.\n";
                isValid = false;
            }
            else if (email.Length > 100)
            {
                errorMessage += "Email address cannot exceed 100 characters.\n";
                isValid = false;
            }

            // Validate Phone Number with Malaysian rules
            string phoneError;
            if (!ValidatePhoneNumber(txtPhone.Text.Trim(), out phoneError))
            {
                errorMessage += phoneError + "\n";
                isValid = false;
            }

            if (!isValid)
            {
                ShowErrorMessage(errorMessage.TrimEnd('\n'));
            }

            return isValid;
        }

        private void SetReadOnlyMode()
        {
            txtUserName.ReadOnly = true;
            txtPhone.ReadOnly = true;
            txtEmail.ReadOnly = true;

            editButtons.Visible = false;
            mainButtons.Visible = true;

            // Restore placeholder for empty phone
            if (string.IsNullOrEmpty(txtPhone.Text))
            {
                txtPhone.Attributes["placeholder"] = "Add your phone number";
            }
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
        /// 
        private bool ValidatePhoneNumber(string phone, out string errorMessage)
        {
            errorMessage = "";

            if (string.IsNullOrEmpty(phone))
            {
                return true; // Phone is optional
            }

            phone = phone.Trim();

            // Check if phone number contains only digits
            if (!System.Text.RegularExpressions.Regex.IsMatch(phone, @"^\d+$"))
            {
                errorMessage = "Phone number must contain numbers only. No spaces, symbols, or letters allowed.";
                return false;
            }

            // Must start with 0
            if (!phone.StartsWith("0"))
            {
                errorMessage = "Phone number must start with 0.";
                return false;
            }

            // Check specific length requirements based on prefix
            if (phone.StartsWith("011"))
            {
                // 011 prefix must be exactly 11 digits
                if (phone.Length != 11)
                {
                    errorMessage = $"Phone numbers starting with 011 must be exactly 11 digits long. Your number has {phone.Length} digits.";
                    return false;
                }
            }
            else if (phone.StartsWith("01"))
            {
                // 01x (where x is not 1) must be exactly 10 digits
                if (phone.Length != 10)
                {
                    errorMessage = $"Phone numbers starting with 01 (except 011) must be exactly 10 digits long. Your number has {phone.Length} digits.";
                    return false;
                }
            }
            else if (phone.StartsWith("03"))
            {
                // 03x must be exactly 10 digits
                if (phone.Length != 10)
                {
                    errorMessage = $"Phone numbers starting with 03 must be exactly 10 digits long. Your number has {phone.Length} digits.";
                    return false;
                }
            }
            else
            {
                // For other prefixes, ensure reasonable length
                if (phone.Length < 10 || phone.Length > 11)
                {
                    errorMessage = "Phone number must be between 10-11 digits long.";
                    return false;
                }
            }

            return true;
        }
        private void ShowSuccessMessage(string message)
        {
            string script = $"alert('{message.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
        }
    }
}
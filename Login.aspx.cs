using static MovieTicketingSystem.MovieManagement;
using MovieTicketingSystem.Utilities;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.SessionState;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class Login : System.Web.UI.Page
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Clear any existing session data
                SessionManager.ClearSession();
                SetValidationGroups();
                UpdateFormVisibility();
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

        protected void UserType_CheckedChanged(object sender, EventArgs e)
        {
            UpdateFormVisibility();
            SetValidationGroups();
            HideErrorMessages(); // Hide error messages when switching user types
        }

        private void UpdateFormVisibility()
        {
            if (rbCustomer.Checked)
            {
                pnlCustomerFields.Visible = true;
                pnlAdminFields.Visible = false;
                pnlCustomerLinks.Visible = true;
            }
            else if (rbAdmin.Checked)
            {
                pnlCustomerFields.Visible = false;
                pnlAdminFields.Visible = true;
                pnlCustomerLinks.Visible = false;
            }
        }

        private void SetValidationGroups()
        {
            if (rbCustomer.Checked)
            {
                btnLogin.ValidationGroup = "CustomerLogin";
                rfvEmail.Enabled = true;
                revEmail.Enabled = true;
                rfvPassword.Enabled = true;
                rfvAdminEmail.Enabled = false;
                revAdminEmail.Enabled = false;
                rfvAdminPassword.Enabled = false;
            }
            else if (rbAdmin.Checked)
            {
                btnLogin.ValidationGroup = "AdminLogin";
                rfvEmail.Enabled = false;
                revEmail.Enabled = false;
                rfvPassword.Enabled = false;
                rfvAdminEmail.Enabled = true;
                revAdminEmail.Enabled = true;
                rfvAdminPassword.Enabled = true;
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            try
            {
                HideErrorMessages(); // Clear previous error messages

                if (rbAdmin.Checked)
                {
                    Page.Validate("AdminLogin");
                    if (!Page.IsValid)
                    {
                        return;
                    }
                    AuthenticateAdmin();
                }
                else if (rbCustomer.Checked)
                {
                    Page.Validate("CustomerLogin");
                    if (!Page.IsValid)
                    {
                        return;
                    }
                    AuthenticateCustomer();
                }
                else
                {
                    ShowErrorMessage("Please select login type (Customer or Admin).");
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage($"An error occurred during login. Please try again.");
                // Log the actual error for debugging (don't show to user)
                System.Diagnostics.Debug.WriteLine($"Login error: {ex.Message}");
            }
        }

        private void AuthenticateCustomer()
        {
            string email = SecurityHelper.SanitizeInput(txtEmail.Text.Trim().ToLower());
            string password = txtPassword.Text.Trim();
            string encryptedPassword = SecurityHelper.EncryptPassword(password);

            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand("sp_ValidateCustomerLoginSecure", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@Email", email);
                        cmd.Parameters.AddWithValue("@Password", encryptedPassword);

                        conn.Open();

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string userID = reader["UserID"].ToString();
                                string userName = reader["UserName"].ToString();
                                string userEmail = reader["Email"].ToString();
                                string userType = reader["UserType"].ToString();

                                SessionManager.SetUserSession(userID, userName, userEmail, userType);
                                SessionManager.SessionToken = SecurityHelper.GenerateSessionToken();
                                SessionManager.LoginTime = DateTime.Now;

                                Response.Redirect("~/Home.aspx", false);
                                Context.ApplicationInstance.CompleteRequest();
                            }
                            else
                            {
                                // Show validation error for incorrect credentials
                                ShowCustomerLoginError("Incorrect email or password. Please try again.");
                                ClearPasswordFields();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage("An error occurred during login. Please try again.");
                System.Diagnostics.Debug.WriteLine($"Customer authentication error: {ex.Message}");
            }
        }

        private void AuthenticateAdmin()
        {
            string adminEmail = txtAdminEmail.Text.Trim().ToLower();
            string password = txtAdminPassword.Text.Trim();

            try
            {
                if (adminEmail == "admin@cinemahub.com" && password == "hello")
                {
                    SessionManager.SetUserSession("4", "Admin User", adminEmail, "Admin");
                    SessionManager.SessionToken = SecurityHelper.GenerateSessionToken();
                    SessionManager.LoginTime = DateTime.Now;

                    Response.Redirect("~/Dashboard.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    // Show validation error for incorrect admin credentials
                    ShowAdminLoginError("Incorrect admin email or password. Please try again.");
                    ClearPasswordFields();
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage("An error occurred during admin login. Please try again.");
                System.Diagnostics.Debug.WriteLine($"Admin authentication error: {ex.Message}");
            }
        }

        private void ClearPasswordFields()
        {
            txtPassword.Text = "";
            txtAdminPassword.Text = "";
        }

        private void ShowCustomerLoginError(string message)
        {
            lblCustomerError.Text = message;
            lblCustomerError.Visible = true;
        }

        private void ShowAdminLoginError(string message)
        {
            lblAdminError.Text = message;
            lblAdminError.Visible = true;
        }

        private void ShowErrorMessage(string message)
        {
            lblGeneralError.Text = message;
            lblGeneralError.Visible = true;
        }

        private void HideErrorMessages()
        {
            lblCustomerError.Visible = false;
            lblAdminError.Visible = false;
            lblGeneralError.Visible = false;
        }
    }
}
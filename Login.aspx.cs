using MovieTicketingSystem.Utilities;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.SessionState;
using System.Web.UI;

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

        protected void UserType_CheckedChanged(object sender, EventArgs e)
        {
            UpdateFormVisibility();
            SetValidationGroups();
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
                if (rbAdmin.Checked)
                {
                    Page.Validate("AdminLogin");
                    if (!Page.IsValid)
                    {
                        ShowErrorMessage("Please fill in all required fields.");
                        return;
                    }
                    AuthenticateAdmin();
                }
                else if (rbCustomer.Checked)
                {
                    Page.Validate("CustomerLogin");
                    if (!Page.IsValid)
                    {
                        ShowErrorMessage("Please fill in all required fields.");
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
                ShowErrorMessage($"Error in login: {ex.Message}");
            }
        }

        private void AuthenticateCustomer()
        {
            string email = SecurityHelper.SanitizeInput(txtEmail.Text.Trim().ToLower());
            string password = txtPassword.Text.Trim();

            // DEBUG: Show what we're trying to authenticate
            string debugStart = $"DEBUG - Starting authentication:\\n" +
                               $"Email: '{email}'\\n" +
                               $"Password length: {password.Length}\\n" +
                               $"Raw password: '{password}'";
            ShowErrorMessage(debugStart);

            string encryptedPassword = SecurityHelper.EncryptPassword(password);

            // DEBUG: Show encrypted password
            string debugEncrypt = $"DEBUG - Encrypted password:\\n" +
                                 $"Hash: '{encryptedPassword}'";
            ShowErrorMessage(debugEncrypt);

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

                        ShowErrorMessage("DEBUG - Database connection opened, executing stored procedure");

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                ShowErrorMessage("DEBUG - Found matching user in database");

                                string userID = reader["UserID"].ToString();
                                string userName = reader["UserName"].ToString();
                                string userEmail = reader["Email"].ToString();
                                string userType = reader["UserType"].ToString();

                                string debugFound = $"DEBUG - User data from DB:\\n" +
                                                  $"UserID: '{userID}'\\n" +
                                                  $"UserName: '{userName}'\\n" +
                                                  $"Email: '{userEmail}'\\n" +
                                                  $"UserType: '{userType}'";
                                ShowErrorMessage(debugFound);

                                SessionManager.SetUserSession(userID, userName, userEmail, userType);
                                SessionManager.SessionToken = SecurityHelper.GenerateSessionToken();
                                SessionManager.LoginTime = DateTime.Now;

                                // Verify session was set
                                string sessionVerify = $"DEBUG - Session set:\\n" +
                                                     $"SessionManager.UserID: '{SessionManager.UserID}'\\n" +
                                                     $"SessionManager.IsLoggedIn: {SessionManager.IsLoggedIn}\\n" +
                                                     $"SessionManager.UserType: '{SessionManager.UserType}'";
                                ShowErrorMessage(sessionVerify);

                                Response.Redirect("~/Home.aspx", true);
                            }
                            else
                            {
                                ShowErrorMessage("DEBUG - NO matching user found in database");

                                // Let's check what's actually in the database
                                reader.Close();

                                string checkQuery = "SELECT TOP 1 UserID, Email, Password, UserType FROM Users WHERE Email = @Email";
                                using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                                {
                                    checkCmd.Parameters.AddWithValue("@Email", email);
                                    using (SqlDataReader checkReader = checkCmd.ExecuteReader())
                                    {
                                        if (checkReader.Read())
                                        {
                                            string dbPassword = checkReader["Password"].ToString();
                                            string dbUserType = checkReader["UserType"].ToString();

                                            string dbCheck = $"DEBUG - Found user in DB but password/type mismatch:\\n" +
                                                           $"DB Password: '{dbPassword}'\\n" +
                                                           $"Our Hash: '{encryptedPassword}'\\n" +
                                                           $"Match: {dbPassword.Equals(encryptedPassword)}\\n" +
                                                           $"DB UserType: '{dbUserType}'";
                                            ShowErrorMessage(dbCheck);
                                        }
                                        else
                                        {
                                            ShowErrorMessage($"DEBUG - Email '{email}' not found in database at all");
                                        }
                                    }
                                }

                                ShowErrorMessage("Invalid email or password. Please try again.");
                                ClearPasswordFields();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage($"DEBUG - Database error: {ex.Message}\\nStack: {ex.StackTrace}");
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
                    ShowErrorMessage("Invalid admin credentials. Please try again.");
                    ClearPasswordFields();
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage($"Admin login error: {ex.Message}");
            }
        }

        private void ClearPasswordFields()
        {
            txtPassword.Text = "";
            txtAdminPassword.Text = "";
        }

        private void ShowErrorMessage(string message)
        {
            string script = $"alert('{message.Replace("'", "\\'")}');";
            ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);
        }

        // TEMPORARY: Remove this method after debugging
        // Use this to generate the correct password hash for your database
        private void GeneratePasswordHash()
        {
            string password = "alice123"; // CHANGE THIS: Use the actual password
            string correctHash = SecurityHelper.EncryptPassword(password);

            ShowErrorMessage($"Password hash for '{password}': {correctHash}");

            // Use this hash in your database:
            // UPDATE Users SET Password = '{correctHash}' WHERE Email = 'alice@gmail.com';
        }
    }
}
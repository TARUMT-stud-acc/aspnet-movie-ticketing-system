<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="changePw.aspx.cs" Inherits="MovieTicketingSystem.changePw" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Cinema Change Password</title>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }

    body {
        font-family: 'Poppins', sans-serif;
        background-color: var(--dark-bg);
        min-height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 20px;
    }

    .change-password-title {
        color: var(--text-color);
        font-size: 40px;
        font-weight: bold;
        text-align: center;
        margin-bottom: 25px;
        letter-spacing: 1.5px;
        text-transform: uppercase;
    }

    .change-password-container {
        background-color: white;
        border-radius: var(--border-radius);
        box-shadow: 0 8px 25px rgba(255, 255, 255, 0.1);
        padding: 50px;
        width: 35vw;
        max-width: none;
        position: relative;
        margin: 0 auto;
    }

    .cinema-logo {
        text-align: center;
        margin-bottom: 25px;
    }

    .cinema-logo h1 {
        color: var(--primary-red);
        font-size: 1.8em;
        margin-bottom: 5px;
        font-weight: bold;
    }

    .cinema-logo p {
        color: var(--text-muted);
        font-size: 0.9em;
        margin-bottom: 8px;
    }

    .cinema-logo::before {
        content: "🔐";
        font-size: 2.2em;
        display: block;
        margin-bottom: 8px;
    }

    .form-group {
        margin-bottom: 25px;
        position: relative;
    }

    .form-group label {
        display: block;
        margin-bottom: 6px;
        color: #333333; /* black */
        font-weight: 600;
        font-size: 14px;
    }

    /* input field */
    .form-control {
        width: 100%;
        padding: 14px 16px;
        border: 2px solid var(--border-color);
        border-radius: var(--border-radius);
        font-size: 15px;
        transition: all 0.3s ease;
        background-color: #ffffff;
        color: #333333; /* black */
    }

    .form-control:focus {
        outline: none;
        border-color: #dc143c;
        box-shadow: 0 0 0 3px rgba(220, 20, 60, 0.15);
    }

    .form-control::placeholder {
        color: #999999;
    }

    .form-control.error {
        border-color: #e74c3c;
        background-color: #fdf2f2;
    }

    .validation-message {
        color: var(--primary-red);
        font-size: 12px;
        margin-top: 4px;
        display: block;
        font-weight: 500;
    }

    /* change password button */
    .btn-primary {
        width: 100%;
        padding: 12px;
        background: var(--primary-gradient);
        color: var(--text-color);
        border: none;
        border-radius: var(--border-radius);
        font-size: 15px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
        margin-bottom: 10px;
        text-transform: uppercase;
        letter-spacing: 0.5px;
    }

    .btn-primary:hover {
        background: var(--primary-gradient);
        transform: translateY(-1px);
        box-shadow: 0 4px 12px rgba(220, 20, 60, 0.4);
    }

    /* cancel button */
    .btn-secondary {
        width: 100%;
        padding: 12px;
        background-color: transparent;
        color: var(--text-muted);
        border: 2px solid #dddddd;
        border-radius: var(--border-radius);
        font-size: 15px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        text-decoration: none;
        display: inline-block;
        text-align: center;
    }

    .btn-secondary:hover {
       background: var(--primary-gradient);
        color: var(--text-color);
        transform: translateY(-1px);
    }

    .form-links {
        text-align: center;
        margin-top: 15px;
    }

    /* reset password and back to login link */
    .form-links a {
        color: var(--primary-red);
        text-decoration: none;
        font-weight: 500;
        transition: all 0.3s ease;
        font-size: 14px;
    }

    .form-links a:hover {
        text-decoration: underline;
    }

    .form-links p {
        color: var(--text-muted);
        margin: 8px 0;
        font-size: 14px;
    }

    .password-section {
        background-color: #f8f9fa;
        padding: 20px;
        border-radius: var(--border-radius);
        border: 1px solid var(--border-color);
        margin-bottom: 25px;
    }

    .password-section h4 {
        color: #333333; /* black */
        font-size: 16px;
        margin-bottom: 15px;
        font-weight: 600;
    }

    .success-message {
        background-color: #d4edda; /* light green */
        color: #155724; /* green */
        padding: 15px;
        border-radius: var(--border-radius);
        border: 1px solid #c3e6cb;
        margin-bottom: 20px;
        text-align: center;
        font-weight: 500;
    }

    .error-message {
        background-color: #f8d7da;
        color: #721c24;
        padding: 15px;
        border-radius: var(--border-radius);
        border: 1px solid #f5c6cb;
        margin-bottom: 20px;
        text-align: center;
        font-weight: 500;
    }

    @media (max-width: 768px) {
        .change-password-container {
            padding: 30px 25px;
            width: 90vw;
        }
        
        .change-password-title {
            font-size: 32px;
        }
    }
</style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="change-password-title">Change Password</h2>
<div class="change-password-container">
    <div class="cinema-logo">
        <h1>UPDATE PASSWORD</h1>
        <p>Secure Your Account</p>
    </div>

    <!-- MultiView Control for different states -->
    <asp:MultiView ID="mvPasswordChange" runat="server" ActiveViewIndex="0">
        
        <!-- View 1: Password Change Form -->
        <asp:View ID="vwPasswordForm" runat="server">

            <div class="password-section">
                <h4>Change Your Password</h4>
                
                <div class="form-group">
                    <label for="<%= txtCurrentPassword.ClientID %>" id="lblCurrentPw">Current Password <span style="color: var(--primary-red);">*</span></label>
                    <asp:TextBox ID="txtCurrentPassword" runat="server" CssClass="form-control" 
                               TextMode="Password" placeholder="Enter your current password"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvCurrentPassword" runat="server" 
                        ControlToValidate="txtCurrentPassword" 
                        ErrorMessage="Current password is required" 
                        CssClass="validation-message" 
                        Display="Dynamic"
                        ValidationGroup="PasswordChange" />
                </div>

                <div class="form-group">
                    <label for="<%= txtNewPassword.ClientID %>" id="lblNewPw">New Password <span style="color: var(--primary-red);">*</span></label>
                    <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" 
                               TextMode="Password" placeholder="Enter your new password"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server" 
                        ControlToValidate="txtNewPassword" 
                        ErrorMessage="New password is required" 
                        CssClass="validation-message" 
                        Display="Dynamic"
                        ValidationGroup="PasswordChange" />
                    <asp:RegularExpressionValidator ID="revNewPassword" runat="server" 
                        ControlToValidate="txtNewPassword" 
                        ErrorMessage="Password must be at least 6 characters and contain at least one number and one special character" 
                        ValidationExpression="^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{6,}$" 
                        CssClass="validation-message" 
                        Display="Dynamic"
                        ValidationGroup="PasswordChange" />
                </div>

                <div class="form-group">
                    <label for="<%= txtConfirmNewPassword.ClientID %>">Confirm New Password <span style="color: var(--primary-red);">*</span></label>
                    <asp:TextBox ID="txtConfirmNewPassword" runat="server" CssClass="form-control" 
                               TextMode="Password" placeholder="Confirm your new password"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvConfirmNewPassword" runat="server" 
                        ControlToValidate="txtConfirmNewPassword" 
                        ErrorMessage="Please confirm your new password" 
                        CssClass="validation-message" 
                        Display="Dynamic"
                        ValidationGroup="PasswordChange" />
                    <asp:CompareValidator ID="cvPasswordMatch" runat="server" 
                        ControlToValidate="txtConfirmNewPassword" 
                        ControlToCompare="txtNewPassword" 
                        ErrorMessage="New passwords do not match" 
                        CssClass="validation-message" 
                        Display="Dynamic"
                        ValidationGroup="PasswordChange" />
                </div>

                <!-- Display error message for wrong current password -->
                <asp:Label ID="lblPasswordError" runat="server" CssClass="error-message" 
                           Text="Current password is incorrect. Please try again." Visible="false"></asp:Label>

                <asp:Button ID="btnChangePassword" runat="server" Text="Change Password" CssClass="btn-primary" 
                          OnClick="btnChangePassword_Click" CausesValidation="false" />
                <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn-secondary" 
                          OnClick="btnCancel_Click" CausesValidation="false" />
            </div>
        </asp:View>

        <!-- View 2: Success Message -->
        <asp:View ID="vwSuccess" runat="server">
            <div class="success-message">
                <strong>Success!</strong> Your password has been changed successfully. Please remember your new password for future logins.
            </div>
            <asp:Button ID="btnBackToDashboard" runat="server" Text="Back to Profile" CssClass="btn-primary" 
                      OnClick="btnBackToDashboard_Click" CausesValidation="false" />
            <asp:Button ID="btnGoToLogin" runat="server" Text="Go to Login" CssClass="btn-secondary" 
                      OnClick="btnGoToLogin_Click" CausesValidation="false" />
        </asp:View>

    </asp:MultiView>

    <div class="form-links">
        <p>Need help? <a href="forgotPw.aspx">Reset Password</a> | <a href="login.aspx">Back to Login</a></p>
    </div>
</div>
</asp:Content>

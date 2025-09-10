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
        justify-content: center;
    }

    .change-password-title {
        color: var(--text-color);
        font-size: 40px;
        font-weight: bold;
        text-align: center;
        margin-bottom: 25px;
        letter-spacing: 1.5px;
        text-transform: uppercase;
        padding-top:40px;
    }

    .change-password-container {
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        border: 1px solid var(--border-color);
        box-shadow: 0 8px 25px rgba(0, 0, 0, 0.5);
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
        color: var(--text-color);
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
        content: "🔑";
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
        color: var(--text-color);
        font-weight: 600;
        font-size: 14px;
    }

    .form-control {
        width: 100%;
        padding: 14px 16px;
        border: 2px solid var(--border-color);
        border-radius: var(--border-radius);
        font-size: 15px;
        transition: all 0.3s ease;
        background-color: var(--darker-bg);
        color: var(--text-color);
    }

    .form-control:focus {
        outline: none;
        border-color: #dc143c;
        box-shadow: 0 0 0 3px rgba(220, 20, 60, 0.15);
    }

    .form-control::placeholder {
        color: var(--text-muted);
    }

    .error-message {
        color: var(--primary-red);
        font-size: 12px;
        margin-top: 4px;
        display: block;
        font-weight: 500;
    }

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
        font-family: 'Poppins', sans-serif;
    }

    .btn-primary:hover {
        background-color: #b91c3c;
        transform: translateY(-1px);
        box-shadow: 0 4px 12px rgba(220, 20, 60, 0.4);
    }

    .btn-secondary {
        width: 100%;
        padding: 12px;
        background-color: transparent;
        color: var(--primary-red);
        border: 2px solid var(--primary-red);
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
        font-family: 'Poppins', sans-serif;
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

    .form-links a {
        color: var(--primary-red);
        text-decoration: none;
        font-weight: 500;
        transition: all 0.3s ease;
        font-size: 14px;
    }

    .form-links a:hover {
        color: #b91c3c;
        text-decoration: underline;
    }

    .form-links p {
        color: var(--text-muted);
        margin: 8px 0;
        font-size: 14px;
    }

    .success-message {
        background-color: rgba(40, 167, 69, 0.2);
        color: #28a745;
        padding: 15px;
        border-radius: var(--border-radius);
        border: 1px solid #28a745;
        margin-bottom: 20px;
        text-align: center;
        font-weight: 500;
    }

    .password-strength {
        font-size: 12px;
        margin-top: 4px;
        padding: 4px 8px;
        border-radius: 4px;
    }

    .strength-weak { background-color: rgba(220, 53, 69, 0.2); color: #dc3545; }
    .strength-medium { background-color: rgba(255, 193, 7, 0.2); color: #ffc107; }
    .strength-strong { background-color: rgba(40, 167, 69, 0.2); color: #28a745; }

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

<script type="text/javascript">
    function checkPasswordStrength() {
        var password = document.getElementById('<%= txtNewPassword.ClientID %>').value;
        var strengthDiv = document.getElementById('passwordStrength');

        if (!strengthDiv) return;

        if (password.length === 0) {
            strengthDiv.style.display = 'none';
            return;
        }

        var strength = getPasswordStrength(password);
        strengthDiv.style.display = 'block';
        strengthDiv.className = 'password-strength strength-' + strength.level;
        strengthDiv.innerHTML = strength.message;
    }

    function getPasswordStrength(password) {
        if (password.length < 6) {
            return { level: 'weak', message: 'Password must be at least 6 characters long' };
        }

        var hasUpper = /[A-Z]/.test(password);
        var hasLower = /[a-z]/.test(password);
        var hasDigit = /\d/.test(password);
        var hasSpecial = /[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]/.test(password);

        if (hasUpper && hasLower && hasDigit && hasSpecial) {
            return { level: 'strong', message: 'Strong password' };
        } else if ((hasUpper || hasLower) && hasDigit) {
            return { level: 'medium', message: 'Medium strength - consider adding uppercase, special characters' };
        } else {
            return { level: 'weak', message: 'Weak - add uppercase, numbers, and special characters' };
        }
    }
</script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
    <h2 class="change-password-title">Change Password</h2>
<div class="change-password-container">
    <div class="cinema-logo">
        <h1>SECURE YOUR ACCOUNT</h1>
        <p>Update Your Password</p>
    </div>

    <asp:MultiView ID="mvChangePassword" runat="server" ActiveViewIndex="0">
        
        <asp:View ID="vwChangePasswordForm" runat="server">
            <div class="form-group">
                <label for="<%= txtCurrentPassword.ClientID %>">Current Password <span style="color: var(--primary-red);">*</span></label>
                <asp:TextBox ID="txtCurrentPassword" runat="server" CssClass="form-control" 
                           TextMode="Password" placeholder="Enter your current password"></asp:TextBox>
            </div>

            <div class="form-group">
                <label for="<%= txtNewPassword.ClientID %>">New Password <span style="color: var(--primary-red);">*</span></label>
                <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" 
                           TextMode="Password" placeholder="Enter your new password"
                           onkeyup="checkPasswordStrength()"></asp:TextBox>
                <div id="passwordStrength" class="password-strength" style="display: none;"></div>
            </div>

            <div class="form-group">
                <label for="<%= txtConfirmNewPassword.ClientID %>">Confirm New Password <span style="color: var(--primary-red);">*</span></label>
                <asp:TextBox ID="txtConfirmNewPassword" runat="server" CssClass="form-control" 
                             TextMode="Password" placeholder="Confirm your new password"></asp:TextBox>
            </div>
            
            <div class="button-group">
                 <asp:Label ID="lblPasswordError" runat="server" CssClass="error-message" 
                           Text="Current password is incorrect. Please try again." Visible="false"></asp:Label>
                <asp:Label ID="lblPasswordMessage" runat="server" CssClass="text-danger" Font-Bold="true" Font-Size="Small"/>


                <asp:Button ID="btnChangePassword" runat="server" Text="Change Password" CssClass="btn-primary" 
                          OnClick="btnChangePassword_Click" />
                <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn-secondary" 
                          OnClick="btnCancel_Click" CausesValidation="false" />
            </div>
        </asp:View>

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
        <p>Need help? <a href="forgotPw.aspx">Reset Password</a> | <a href="customerProfile.aspx">Back to Profile</a></p>
    </div>
</div>
</asp:Content>
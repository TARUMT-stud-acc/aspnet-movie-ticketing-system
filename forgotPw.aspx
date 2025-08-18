<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="forgotPw.aspx.cs" Inherits="MovieTicketingSystem.forgotPw" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Cinema Password Recovery</title>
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
        padding: 20px;
    }

    .forgot-password-title {
        color: var(--text-color);
        font-size: 40px;
        font-weight: bold;
        text-align: center;
        margin-bottom: 25px;
        letter-spacing: 1.5px;
        text-transform: uppercase;
    }

    .forgot-password-container {
        background-color: var(--card-bg);
        border-radius: 15px;
        box-shadow: 0 8px 25px rgba(0, 0, 0, 0.5);
        padding: 50px;
        width: 35vw;
        max-width: none;
        position: relative;
        margin: 0 auto;
        border: 1px solid var(--border-color);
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
        content: "🔒";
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
        color: #999999;
    }

    .form-control.error {
        border-color: #e74c3c;
        background-color: rgba(231, 76, 60, 0.1);
    }

    .form-control:disabled {
        background-color: #2a2a2a;
        color: #777;
        cursor: not-allowed;
    }

    .validation-message {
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

    .security-section,
    .new-password-section {
        background-color: var(--card-bg);
        padding: 20px;
        border-radius: var(--border-radius);
        border: 1px solid var(--border-color);
        margin-bottom: 25px;
    }

    .security-section h4,
    .new-password-section h4 {
        color: var(--text-color);
        font-size: 16px;
        margin-bottom: 15px;
        font-weight: 600;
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

    .success-message a {
    color: var(--primary-red);
}

    .step-indicator {
        display: flex;
        justify-content: center;
        margin-bottom: 25px;
    }

    .step {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        background-color: #444;
        color: var(--text-muted);
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        margin: 0 10px;
        font-size: 14px;
    }

    .step.active {
        background-color: var(--primary-red);
        color: var(--text-color);
    }

    .step.completed {
        background-color: #28a745;
        color: var(--text-color);
    }

    @media (max-width: 768px) {
        .forgot-password-container {
            padding: 30px 25px;
            width: 90vw;
        }
        
        .forgot-password-title {
            font-size: 32px;
        }
    }
</style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
     <h2 class="forgot-password-title">Password Recovery</h2>
 <div class="forgot-password-container">
     <div class="cinema-logo">
         <h1>RESET PASSWORD</h1>
         <p>Recover Your Account Access</p>
     </div>

     <div class="step-indicator">
         <div class="step active" id="step1">1</div>
         <div class="step" id="step2">2</div>
         <div class="step" id="step3">3</div>
     </div>

     <asp:MultiView ID="mvPasswordRecovery" runat="server" ActiveViewIndex="0">
         
         <asp:View ID="vwEmailVerification" runat="server">
             <div class="form-group">
                 <label for="<%= txtEmail.ClientID %>" id="lblEmail">Email Address <span style="color: var(--primary-red);">*</span></label>
                 <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" 
                            TextMode="Email" placeholder="Enter your registered email address"></asp:TextBox>
                 <asp:RequiredFieldValidator ID="rfvEmail" runat="server" 
                     ControlToValidate="txtEmail" 
                     ErrorMessage="Please enter your email address" 
                     CssClass="validation-message" 
                     Display="Dynamic"
                     ValidationGroup="DesignOnly" 
                     Enabled="true" />
                 <asp:RegularExpressionValidator ID="revEmail" runat="server" 
                     ControlToValidate="txtEmail" 
                     ErrorMessage="Please enter a valid email address" 
                     ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$" 
                     CssClass="validation-message" 
                     Display="Dynamic"
                     ValidationGroup="DesignOnly" 
                     Enabled="true" />
             </div>
             
             <asp:Label ID="lblEmailError" runat="server" CssClass="validation-message" 
                        Text="Email address not found in our records." Visible="false"></asp:Label>
             
             <asp:Button ID="btnVerifyEmail" runat="server" Text="Verify Email" CssClass="btn-primary" 
                       OnClick="btnVerifyEmail_Click" CausesValidation="false" />
         </asp:View>

         <asp:View ID="vwSecurityQuestion" runat="server">
             <div class="security-section">
                 <h4>Security Verification</h4>
                 <div class="form-group">
                     <label for="<%= txtSecurityQuestionDisplay.ClientID %>" id="lblQuestion">Your Security Question</label>
                     <asp:TextBox ID="txtSecurityQuestionDisplay" runat="server" CssClass="form-control" 
                                  ReadOnly="true" Enabled="false" Text="What was the name of your first pet?"></asp:TextBox>
                 </div>
                 <div class="form-group">
                     <label for="<%= txtSecurityAnswer.ClientID %>" id="lblQuestAns">Your Answer <span style="color: var(--primary-red);">*</span></label>
                     <asp:TextBox ID="txtSecurityAnswer" runat="server" CssClass="form-control" 
                                placeholder="Enter your security answer"></asp:TextBox>
                     <asp:RequiredFieldValidator ID="rfvSecurityAnswer" runat="server" 
                         ControlToValidate="txtSecurityAnswer" 
                         ErrorMessage="Please provide your security answer" 
                         CssClass="validation-message" 
                         Display="Dynamic"
                         ValidationGroup="DesignOnly" 
                         Enabled="true" />
                 </div>
                 
                 <asp:Label ID="lblSecurityError" runat="server" CssClass="validation-message" 
                            Text="Incorrect security answer. Please try again." Visible="false"></asp:Label>
                 
                 <asp:Button ID="btnVerifyAnswer" runat="server" Text="Verify Answer" CssClass="btn-primary" 
                           OnClick="btnVerifyAnswer_Click" CausesValidation="false" />
                 <asp:Button ID="btnBackToEmail" runat="server" Text="Back" CssClass="btn-secondary" 
                           OnClick="btnBackToEmail_Click" CausesValidation="false" />
             </div>
         </asp:View>

         <asp:View ID="vwNewPassword" runat="server">
             <div class="new-password-section">
                 <h4>Set New Password</h4>
                 <div class="form-group">
                     <label for="<%= txtNewPassword.ClientID %>" id="lblNewPw">New Password <span style="color: var(--primary-red);">*</span></label>
                     <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" 
                                TextMode="Password" placeholder="Enter your new password"></asp:TextBox>
                     <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server" 
                         ControlToValidate="txtNewPassword" 
                         ErrorMessage="New password is required" 
                         CssClass="validation-message" 
                         Display="Dynamic"
                         ValidationGroup="DesignOnly" 
                         Enabled="true" />
                      <asp:RegularExpressionValidator ID="revNewPassword" runat="server" 
                         ControlToValidate="txtNewPassword" 
                         ErrorMessage="Password must be at least 6 characters long" 
                         ValidationExpression="^.{6,}$" 
                         CssClass="validation-message" 
                         Display="Dynamic"
                         ValidationGroup="DesignOnly" 
                         Enabled="true" />
                 </div>
                 <div class="form-group">
                     <label for="<%= txtConfirmNewPassword.ClientID %>" id="lblConfirmNewPw">Confirm New Password <span style="color: var(--primary-red);">*</span></label>
                     <asp:TextBox ID="txtConfirmNewPassword" runat="server" CssClass="form-control" 
                                  TextMode="Password" placeholder="Confirm your new password"></asp:TextBox>
                     <asp:RequiredFieldValidator ID="rfvConfirmNewPassword" runat="server" 
                         ControlToValidate="txtConfirmNewPassword" 
                         ErrorMessage="Please confirm your new password" 
                         CssClass="validation-message" 
                         Display="Dynamic"
                         ValidationGroup="DesignOnly" 
                         Enabled="true" />
                     <asp:CompareValidator ID="cvNewPassword" runat="server" 
                         ControlToValidate="txtConfirmNewPassword" 
                         ControlToCompare="txtNewPassword" 
                         ErrorMessage="Passwords do not match" 
                         CssClass="validation-message" 
                         Display="Dynamic"
                         ValidationGroup="DesignOnly" 
                         Enabled="true" />
                 </div>
                 <asp:Button ID="btnResetPassword" runat="server" Text="Reset Password" CssClass="btn-primary" 
                           OnClick="btnResetPassword_Click" CausesValidation="false" />
                 <asp:Button ID="btnBackToSecurity" runat="server" Text="Back" CssClass="btn-secondary" 
                           OnClick="btnBackToSecurity_Click" CausesValidation="false" />
             </div>
         </asp:View>

         <asp:View ID="vwSuccess" runat="server">
             <div class="success-message">
                 <strong>Success!</strong> Your password has been reset successfully. You can now <a href="login.aspx">sign in</a> with your new password.
             </div>
             <a href="login.aspx" class="btn-primary" style="text-decoration: none; display: block; text-align: center;">Go to Login</a>
         </asp:View>

     </asp:MultiView>

     <div class="form-links">
         <p>Don't have an account? <a href="register.aspx">Register</a></p>
     </div>
 </div>

 <asp:HiddenField ID="hfCurrentStep" runat="server" Value="1" />
 
 <script type="text/javascript">
     // Simple script to update step indicators based on current step
     function updateStepIndicators() {
         var currentStep = document.getElementById('<%= hfCurrentStep.ClientID %>').value;
         for (var i = 1; i <= 3; i++) {
             var step = document.getElementById('step' + i);
             step.className = 'step';
             if (i < currentStep) {
                 step.className += ' completed';
             } else if (i == currentStep) {
                 step.className += ' active';
             }
         }
     }

     // Call on page load and after postbacks
     window.onload = updateStepIndicators;
     Sys.WebForms.PageRequestManager.getInstance().add_endRequest(updateStepIndicators);
 </script>
</asp:Content>
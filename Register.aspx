<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="MovieTicketingSystem.Register" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
     <title>Cinema Registration</title>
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

     .register-title {
         color: var(--text-color);
         font-size: 40px;
         font-weight: bold;
         text-align: center;
         margin-bottom: 25px;
         letter-spacing: 1.5px;
         text-transform: uppercase;
     }

     .register-container {
         background-color: var(--card-bg);
         border-radius: var(--border-radius);
         border: 2px solid var(--border-color);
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
         font-size: 2em;
         margin-bottom: 5px;
         font-weight: bold;
     }

     .cinema-logo p {
         color: var(--text-muted);
         font-size: 0.9em;
     }

     .cinema-logo::before {
         content: "🎟️";
         font-size: 2.5em;
         display: block;
         margin-bottom: 8px;
     }

     .form-group {
         margin-bottom: 20px;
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
         padding: 12px 14px;
         border: 2px solid var(--border-color);
         border-radius: var(--border-radius);
         font-size: 14px;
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

     .validation-message {
         color: var(--primary-red);
         font-size: 12px;
         margin-top: 4px;
         display: block;
         font-weight: 500;
     }

     .btn-register {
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
         margin-top: 20px;
         margin-bottom: 15px;
         text-transform: uppercase;
         letter-spacing: 0.5px;
         font-family: 'Poppins', sans-serif;
     }

     .btn-register:hover {
         background-color: #b91c3c;
         transform: translateY(-1px);
         box-shadow: 0 4px 12px rgba(220, 20, 60, 0.4);
     }

     .form-links {
         text-align: center;
         margin-top: 15px;
     }

     .form-links a {
         color: var(--primary-red);
         text-decoration: none;
         font-weight: 500;
         transition: color 0.3s ease;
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

     .security-questions-section {
         background-color: var(--card-bg);
         padding: 20px;
         border-radius: var(--border-radius);
         border: 1px solid var(--border-color);
         margin-top: 25px;
     }

     .security-questions-section h4 {
         color: var(--text-color);
         font-size: 16px;
         margin-bottom: 15px;
         font-weight: 600;
     }

     .password-requirements {
         font-size: 12px;
         color: var(--text-muted);
         margin-top: 5px;
         padding-left: 5px;
     }
 </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="register-title">Create Your Account</h2>
<div class="register-container">
    <div class="cinema-logo">
        <h1>JOIN CINEMAHUB</h1>
        <p>Your ultimate movie journey starts here!</p>
    </div>
    
    <div class="form-group">
        <label for="<%= txtFullName.ClientID %>" id="lblFullName">Full Name <span style="color: var(--primary-red);">*</span></label>
        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" 
                   placeholder="Enter your full name"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvFullName" runat="server" 
            ControlToValidate="txtFullName" 
            ErrorMessage="Full name is required" 
            CssClass="validation-message" 
            Display="Dynamic" />
        <asp:RegularExpressionValidator ID="revFullName" runat="server" 
            ControlToValidate="txtFullName" 
            ErrorMessage="Full name must only contain letters and spaces" 
            ValidationExpression="^[a-zA-Z\s]+$"
            CssClass="validation-message" 
            Display="Dynamic" />
    </div>

    <div class="form-group">
        <label for="<%= txtEmail.ClientID %>" id="lblEmail">Email Address <span style="color: var(--primary-red);">*</span></label>
        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" 
                   TextMode="Email" placeholder="Enter your email address"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" 
            ControlToValidate="txtEmail" 
            ErrorMessage="Email address is required" 
            CssClass="validation-message" 
            Display="Dynamic" />
        <asp:RegularExpressionValidator ID="revEmail" runat="server" 
            ControlToValidate="txtEmail" 
            ErrorMessage="Please enter a valid email address" 
            ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$" 
            CssClass="validation-message" 
            Display="Dynamic" />
    </div>

    <div class="form-group">
        <label for="<%= txtPassword.ClientID %>" id="lblPw">Password <span style="color: var(--primary-red);">*</span></label>
        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" 
                   TextMode="Password" placeholder="Enter your password"></asp:TextBox>
        <div class="password-requirements">At least 6 characters long</div>
        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" 
            ControlToValidate="txtPassword" 
            ErrorMessage="Password is required" 
            CssClass="validation-message" 
            Display="Dynamic" />
        <asp:RegularExpressionValidator ID="revPassword" runat="server" 
            ControlToValidate="txtPassword" 
            ErrorMessage="Password must be at least 6 characters long" 
            ValidationExpression="^.{6,}$" 
            CssClass="validation-message" 
            Display="Dynamic" />
    </div>

    <div class="form-group">
        <label for="<%= txtConfirmPassword.ClientID %>" id="lblConfirmPw">Confirm Password <span style="color: var(--primary-red);">*</span></label>
        <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" 
                     TextMode="Password" placeholder="Confirm your password"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server" 
            ControlToValidate="txtConfirmPassword" 
            ErrorMessage="Please confirm your password" 
            CssClass="validation-message" 
            Display="Dynamic" />
        <asp:CompareValidator ID="cvPassword" runat="server" 
            ControlToValidate="txtConfirmPassword" 
            ControlToCompare="txtPassword" 
            ErrorMessage="Passwords do not match" 
            CssClass="validation-message" 
            Display="Dynamic" />
    </div>

    <div class="security-questions-section">
        <h4>Security Question for Account Recovery</h4>
        <div class="form-group" style="margin-bottom: 20px;">
            <label for="<%= ddlSecurityQuestion.ClientID %>" id="lblQuest">Security Question <span style="color: var(--primary-red);">*</span></label>
            <asp:DropDownList ID="ddlSecurityQuestion" runat="server" CssClass="form-control">
                <asp:ListItem Text="Select a security question" Value="" />
                <asp:ListItem Text="What was the name of your first pet?" Value="pet" />
                <asp:ListItem Text="What is the name of the town where you were born?" Value="town" />
                <asp:ListItem Text="What is the name of your favourite game?" Value="school" />
                <asp:ListItem Text="What was your favorite childhood movie?" Value="movie" />
            </asp:DropDownList>
            <asp:RequiredFieldValidator ID="rfvSecurityQuestion" runat="server" 
                ControlToValidate="ddlSecurityQuestion" 
                ErrorMessage="Please select a security question" 
                InitialValue=""
                CssClass="validation-message" 
                Display="Dynamic" />
        </div>
        <div class="form-group" style="margin-bottom: 0;">
            <label for="<%= txtSecurityAnswer.ClientID %>" id="lblSetQuestAns">Security Answer <span style="color: var(--primary-red);">*</span></label>
            <asp:TextBox ID="txtSecurityAnswer" runat="server" CssClass="form-control" 
                       placeholder="Enter your answer"></asp:TextBox>
            <asp:RequiredFieldValidator ID="rfvSecurityAnswer" runat="server" 
                ControlToValidate="txtSecurityAnswer" 
                ErrorMessage="Security answer is required" 
                CssClass="validation-message" 
                Display="Dynamic" />
        </div>
    </div>

    <asp:Button ID="btnRegister" runat="server" Text="Submit" CssClass="btn-register" 
              OnClick="btnRegister_Click" CausesValidation="false" />

    <div class="form-links">
        <p>Already have an account? <a href="login.aspx">Log in</a></p>
    </div>
</div>
</asp:Content>
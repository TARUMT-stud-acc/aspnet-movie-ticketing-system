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
         color: white;
         font-size: 40px;
         font-weight: bold;
         text-align: center;
         margin-bottom: 25px;
         letter-spacing: 1.5px;
         text-transform: uppercase;
     }

     .register-container {
         background-color: white;
         border-radius: var(--border-radius);
         box-shadow: 0 8px 25px rgba(255, 255, 255, 0.1);
         padding: 40px 50px;
         width: 40vw;
         max-width: none;
         position: relative;
         margin: 0 auto;
     }

     .cinema-logo {
         text-align: center;
         margin-bottom: 25px;
     }

     .cinema-logo h1 {
         color: #dc143c;
         font-size: 1.8em;
         margin-bottom: 5px;
         font-weight: bold;
     }

     .cinema-logo p {
         color: #666666;
         font-size: 0.9em;
         margin-bottom: 8px;
     }

     .cinema-logo::before {
         content: "🍿";
         font-size: 2.2em;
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
         color: #333333;
         font-weight: 600;
         font-size: 14px;
     }

     .form-control {
         width: 100%;
         padding: 12px 16px;
         border: 2px solid #dddddd;
         border-radius: var(--border-radius);
         font-size: 15px;
         transition: all 0.3s ease;
         background-color: #ffffff;
         color: #333333;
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
         color: #e74c3c;
         font-size: 12px;
         margin-top: 4px;
         display: block;
         font-weight: 500;
     }

     .btn-register {
         width: 100%;
         padding: 12px;
        background: var(--primary-gradient);
         color: white;
         border: none;
         border-radius: var(--border-radius);
         font-size: 15px;
         font-weight: 600;
         cursor: pointer;
         transition: all 0.3s ease;
         margin-bottom: 15px;
         text-transform: uppercase;
         letter-spacing: 0.5px;
     }

     .btn-register:hover {
         background: var(--primary-gradient);
         transform: translateY(-1px);
         box-shadow: 0 4px 12px rgba(220, 20, 60, 0.4);
     }

     .btn-register:active {
         transform: translateY(0);
     }

     .form-links {
         text-align: center;
         margin-top: 15px;
     }

     .form-links a {
         color: #dc143c;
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
         color: #666666;
         margin: 8px 0;
         font-size: 14px;
     }

     .form-row {
         display: flex;
         gap: 15px;
     }

     .form-row .form-group {
         flex: 1;
     }

     .security-question-group {
         background-color: #f8f9fa;
         padding: 15px;
         border-radius: var(--border-radius);
         border: 1px solid #e9ecef;
         margin-bottom: 20px;
     }

     .security-question-group h4 {
         color: #333333;
         font-size: 14px;
         margin-bottom: 10px;
         font-weight: 600;
     }

     .password-strength {
         margin-top: 5px;
         font-size: 12px;
     }

     .strength-weak { color: #e74c3c; }
     .strength-medium { color: #f39c12; }
     .strength-strong { color: #27ae60; }

     @media (max-width: 768px) {
         .form-row {
             flex-direction: column;
             gap: 0;
         }
         
         .register-container {
             padding: 30px 25px;
         }
     }
 </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="register-title">Register</h2>
<div class="register-container">
    <div class="cinema-logo">
        <h1>JOIN US NOW</h1>
        <p>Sign up and start your movie journey today!</p>
    </div>

    <div class="form-row">
        <div class="form-group">
            <label for="<%= txtFirstName.ClientID %>" id="lblFirstName">First Name <span style="color: #dc143c;">*</span></label>
            <asp:TextBox ID="txtFirstName" runat="server" CssClass="form-control" 
                       placeholder="Enter your first name"></asp:TextBox>
            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" 
                ControlToValidate="txtFirstName" 
                ErrorMessage="First name is required" 
                CssClass="validation-message" 
                Display="Dynamic" />
        </div>
        <div class="form-group">
            <label for="<%= txtLastName.ClientID %>" id="lblLastName">Last Name <span style="color: #dc143c;">*</span></label>
            <asp:TextBox ID="txtLastName" runat="server" CssClass="form-control" 
                       placeholder="Enter your last name"></asp:TextBox>
            <asp:RequiredFieldValidator ID="rfvLastName" runat="server" 
                ControlToValidate="txtLastName" 
                ErrorMessage="Last name is required" 
                CssClass="validation-message" 
                Display="Dynamic" />
        </div>
    </div>

    <div class="form-group">
        <label for="<%= txtEmail.ClientID %>" id="lblSetEmail">Email Address <span style="color: #dc143c;">*</span></label>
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
        <label for="<%= txtPhone.ClientID %>" id="lblPhoneNo">Phone Number <span style="color: #dc143c;">*</span></label>
        <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" 
                   placeholder="Enter your phone number"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvPhone" runat="server" 
            ControlToValidate="txtPhone" 
            ErrorMessage="Phone number is required" 
            CssClass="validation-message" 
            Display="Dynamic" />
        <asp:RegularExpressionValidator ID="revPhone" runat="server" 
            ControlToValidate="txtPhone" 
            ErrorMessage="Please enter a valid phone number (at least 10 digits)" 
            ValidationExpression="^[\d\s\-\+\(\)]{10,}$" 
            CssClass="validation-message" 
            Display="Dynamic" />
    </div>

    <div class="form-group">
        <label for="<%= txtPassword.ClientID %>" id="lblSetPw">Password <span style="color: #dc143c;">*</span></label>
        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" 
                   TextMode="Password" placeholder="Create a password" onkeyup="checkPasswordStrength(this)"></asp:TextBox>
        <div class="password-strength" id="passwordStrength"></div>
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
        <label for="<%= txtConfirmPassword.ClientID %>" id="lblSetConfirmPw">Confirm Password <span style="color: #dc143c;">*</span></label>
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

    <div class="security-question-group">
        <h4>Security Question (For Password Recovery)</h4>
        <div class="form-group" style="margin-bottom: 15px;">
            <label for="<%= ddlSecurityQuestion.ClientID %>" id="lblChooseQuestion">Choose a Security Question <span style="color: #dc143c;">*</span></label>
            <asp:DropDownList ID="ddlSecurityQuestion" runat="server" CssClass="form-control">
                <asp:ListItem Text="Select a security question..." Value="" />
                <asp:ListItem Text="What was the name of your first pet?" Value="pet" />
                <asp:ListItem Text="What city were you born in?" Value="city" />
                <asp:ListItem Text="What was the name of your favourite game?" Value="school" />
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
            <label for="<%= txtSecurityAnswer.ClientID %>" id="lblSetQuestAns">Security Answer <span style="color: #dc143c;">*</span></label>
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

<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="customerProfile.aspx.cs" Inherits="MovieTicketingSystem.customerProfile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Customer Profile</title>
<style>
    body {
        background-color: var(--dark-bg);
        font-family: 'Poppins', sans-serif;
        color: var(--text-color);
        margin: 0;
        padding: 0;
    }

    .profile-container {
        width: 600px;
        margin: 50px auto;
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        padding: 40px;
        border-color: var(--border-color);
    }

    h2 {
        text-align: center;
        margin-bottom: 50px;
        color: var(--text-color);
        font-size: 35px;
    }

    .form-group {
        margin-bottom: 20px;
    }

    label {
        display: block;
        font-weight: bold;
        margin-bottom: 5px;
        color: var(--text-color);
    }

    .input-field {
        width: 100%;
        padding: 12px;
        border: none;
        border-radius: var(--border-radius);
        background-color: #333;
        color: var(--text-color);
        cursor: default; /* Prevent text cursor */
        user-select: none; /* Prevent text selection */
    }

    .input-field:focus {
        border: 2px solid var(--primary-red);
    }

    .input-field[readonly] {
        pointer-events: none; /* Disable all pointer interactions */
    }

    .button-group {
        display: flex;
        justify-content: center;
        gap: 20px;
        flex-wrap: wrap; 
        margin-top: 30px;
    }

    .btn {
        padding: 12px 24px;
        background-color: transparent;
        border: solid 1px;
        border-color: var(--primary-red);
        border-radius: var(--border-radius);
        color: var(--text-color);
        font-weight: bold;
        cursor: pointer;
        flex: 1;
        margin: 0 10px;
    }

    .btn:hover {
        background: var(--primary-gradient);
    }

    .btn-large {
        display: block;
        width: 100%;
        margin-top: 40px;
        padding: 16px;
        font-size: 18px;
        background: var(--primary-gradient);
        border: none;
        border-radius: var(--border-radius);
        color: var(--text-color);
        font-weight: bold;
        cursor: pointer;
        font-family: 'Poppins', sans-serif;
    }

    .btn-large:hover {
        background: var(--primary-gradient);
    }

    .text-danger {
        color: var(--primary-red);
        font-size: 13px;
        margin-top: 5px;
        display: block;
    }
</style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-container">
    <h2>Profile</h2>

    <!-- First Name -->
    <div class="form-group">
        <label id="lblFirstName">First Name</label>
        <asp:TextBox ID="txtFirstName" CssClass="input-field" runat="server" Text="John" ReadOnly="true"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvFirstName" runat="server"
            ControlToValidate="txtFirstName"
            CssClass="text-danger"
            ErrorMessage="First name is required"
            Display="Dynamic"
            ValidationGroup="EditProfile" />
    </div>

    <!-- Last Name -->
    <div class="form-group">
        <label id="lblLastName">Last Name</label>
        <asp:TextBox ID="txtLastName" CssClass="input-field" runat="server" Text="Doe" ReadOnly="true"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvLastName" runat="server"
            ControlToValidate="txtLastName"
            CssClass="text-danger"
            ErrorMessage="Last name is required"
            Display="Dynamic"
            ValidationGroup="EditProfile" />
    </div>

    <!-- Phone -->
    <div class="form-group">
        <label id="lblPhoneNo">Phone Number</label>
        <asp:TextBox ID="txtPhone" CssClass="input-field" runat="server" Text="0123456789" ReadOnly="true"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvPhone" runat="server"
            ControlToValidate="txtPhone"
            CssClass="text-danger"
            ErrorMessage="Phone number is required"
            Display="Dynamic"
            ValidationGroup="EditProfile" />
    </div>

    <!-- Email -->
    <div class="form-group">
        <label id="lblEmail">Email Address</label>
        <asp:TextBox ID="txtEmail" CssClass="input-field" runat="server" Text="john.doe@example.com" ReadOnly="true"></asp:TextBox>
        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
            ControlToValidate="txtEmail"
            CssClass="text-danger"
            ErrorMessage="Email address is required"
            Display="Dynamic"
            ValidationGroup="EditProfile" />
    </div>

    <!-- Buttons Row -->
    <div class="button-group">
        <asp:Panel ID="mainButtons" runat="server" CssClass="button-row">
        <asp:Button ID="btnEditProfile" runat="server" CssClass="btn" Text="Edit Profile" OnClick="btnEditProfile_Click" />
        <asp:Button ID="Button1" runat="server" CssClass="btn" Text="Change Password" PostBackUrl="~/changePw.aspx" />
        <asp:Button ID="btnDeleteAccount" runat="server" CssClass="btn" Text="Delete Account"
            OnClientClick="return confirm('Are you sure you want to delete your account? This action cannot be undone.');" 
            OnClick="btnDeleteAccount_Click" />
    </asp:Panel>
        <!-- EDIT MODE BUTTONS -->
        <asp:Panel ID="editButtons" runat="server" CssClass="button-row" Visible="false">
            <asp:Button ID="btnSaveChanges" runat="server" CssClass="btn" Text="Save Changes" OnClick="btnSaveChanges_Click" />
            <asp:Button ID="btnCancelEdit" runat="server" CssClass="btn" Text="Cancel" OnClick="btnCancelEdit_Click" />
        </asp:Panel>
    </div>

    <!-- Logout -->
    <asp:Button ID="btnLogout" runat="server" CssClass="btn-large" Text="LOGOUT" PostBackUrl="~/login.aspx" />
</div>
</asp:Content>
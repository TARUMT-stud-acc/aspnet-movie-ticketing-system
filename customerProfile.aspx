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
        margin-bottom: 25px;
    }

    label {
        display: block;
        font-weight: bold;
        margin-bottom: 8px;
        color: var(--text-color);
        font-size: 14px;
    }

    .input-field {
        width: 100%;
        padding: 12px;
        border: 2px solid var(--border-color);
        border-radius: var(--border-radius);
        background-color: var(--darker-bg);
        color: var(--text-color);
        font-size: 15px;
        transition: all 0.3s ease;
        box-sizing: border-box;
    }

    .input-field:focus {
        border-color: var(--primary-red);
        box-shadow: 0 0 0 3px rgba(220, 20, 60, 0.15);
        outline: none;
    }

    .input-field[readonly] {
        background-color: #2a2a2a;
        cursor: default;
        border-color: #444;
    }

    .input-field::placeholder {
        color: #888;
        font-style: italic;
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
        min-width: 120px;
        font-family: 'Poppins', sans-serif;
        transition: all 0.3s ease;
    }

    .btn:hover {
        background: var(--primary-gradient);
        transform: translateY(-1px);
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
        transition: all 0.3s ease;
    }

    .btn-large:hover {
        background: var(--primary-gradient);
        transform: translateY(-1px);
    }

    .text-danger {
        color: var(--primary-red);
        font-size: 13px;
        margin-top: 5px;
        display: block;
    }

    .info-note {
        background-color: rgba(220, 20, 60, 0.1);
        border: 1px solid var(--primary-red);
        border-radius: var(--border-radius);
        padding: 12px;
        margin-bottom: 20px;
        font-size: 14px;
        color: var(--text-color);
    }

    .phone-help-text {
        font-size: 12px; 
        color: #888; 
        margin-top: 5px;
    }

    /* Hide elements initially */
    .edit-only {
        display: none;
    }

    @media (max-width: 768px) {
        .profile-container {
            width: 90%;
            margin: 20px auto;
            padding: 30px 20px;
        }
        
        h2 {
            font-size: 28px;
        }
        
        .button-group {
            flex-direction: column;
        }
        
        .btn {
            margin: 5px 0;
        }
    }
</style>

<script type="text/javascript">
    // Only allow numbers to be entered
    function isNumberKey(evt) {
        var charCode = (evt.which) ? evt.which : evt.keyCode;
        // Allow backspace, delete, tab, escape, enter
        if (charCode == 8 || charCode == 9 || charCode == 27 || charCode == 13 ||
            charCode == 46) {
            return true;
        }
        // Allow only numbers (0-9)
        if (charCode >= 48 && charCode <= 57) {
            return true;
        }
        return false;
    }

    // Show/hide edit instructions
    function showEditInstructions() {
        var elements = document.querySelectorAll('.edit-only');
        elements.forEach(function (element) {
            element.style.display = 'block';
        });
    }

    function hideEditInstructions() {
        var elements = document.querySelectorAll('.edit-only');
        elements.forEach(function (element) {
            element.style.display = 'none';
        });
    }
</script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-container">
        <h2>Profile</h2>

        <!-- Edit instructions - only shown during edit mode -->
        <div class="info-note edit-only">
            You can update your personal information below. Make your changes and click "Save Changes".
        </div>

        <!-- Username -->
        <div class="form-group">
            <label for="<%= txtUserName.ClientID %>">Username <span style="color: var(--primary-red);">*</span></label>
            <asp:TextBox ID="txtUserName" CssClass="input-field" runat="server" ReadOnly="true" MaxLength="100"></asp:TextBox>
            <asp:RequiredFieldValidator ID="rfvUserName" runat="server"
                ControlToValidate="txtUserName"
                CssClass="text-danger"
                ErrorMessage="Username is required"
                Display="Dynamic"
                ValidationGroup="EditProfile" />
        </div>

        <!-- Phone Number -->
        <div class="form-group">
            <label for="<%= txtPhone.ClientID %>">Phone Number</label>
            <asp:TextBox ID="txtPhone" CssClass="input-field" runat="server" ReadOnly="true" 
                         placeholder="Add your phone number" MaxLength="11"
                         onkeypress="return isNumberKey(event)" 
                         onpaste="return false"></asp:TextBox>
            <!-- Label for error/success messages -->
            <asp:Label ID="lblMessage" runat="server" CssClass="text-danger" Font-Bold="true" />
            <!-- Phone rules - only shown during edit mode -->
            <div class="phone-help-text edit-only">
                <strong>Phone Number Rules:</strong><br/>
                • Numbers only (no spaces or symbols)<br/>
                • Must start with 0<br/>
                • 011xxxxxxxx: 11 digits<br/>
                • 01xxxxxxx: 10 digits<br/>
                • 03xxxxxxx: 10 digits
            </div>
        </div>

        <!-- Email -->
        <div class="form-group">
            <label for="<%= txtEmail.ClientID %>">Email Address <span style="color: var(--primary-red);">*</span></label>
            <asp:TextBox ID="txtEmail" CssClass="input-field" runat="server" ReadOnly="true" 
                         TextMode="Email" MaxLength="100"></asp:TextBox>
            <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                ControlToValidate="txtEmail"
                CssClass="text-danger"
                ErrorMessage="Email address is required"
                Display="Dynamic"
                ValidationGroup="EditProfile" />
            <asp:RegularExpressionValidator ID="revEmail" runat="server"
                ControlToValidate="txtEmail"
                CssClass="text-danger"
                ErrorMessage="Please enter a valid email address"
                ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                Display="Dynamic"
                ValidationGroup="EditProfile" />
        </div>

        <!-- Buttons Row -->
        <div class="button-group">
            <!-- MAIN MODE BUTTONS -->
            <asp:Panel ID="mainButtons" runat="server" CssClass="button-row">
                <asp:Button ID="btnEditProfile" runat="server" CssClass="btn" Text="Edit Profile" 
                    OnClick="btnEditProfile_Click" CausesValidation="false" 
                    OnClientClick="showEditInstructions(); return true;" />
                <asp:Button ID="btnChangePassword" runat="server" CssClass="btn" Text="Change Password" 
                    PostBackUrl="~/changePw.aspx" CausesValidation="false" />
                <asp:Button ID="btnDeleteAccount" runat="server" CssClass="btn" Text="Delete Account"
                    OnClientClick="return confirm('Are you sure you want to delete your account? This action cannot be undone.');" 
                    OnClick="btnDeleteAccount_Click" CausesValidation="false" />
            </asp:Panel>
            
            <!-- EDIT MODE BUTTONS -->
            <asp:Panel ID="editButtons" runat="server" CssClass="button-row" Visible="false">
                <asp:Button ID="btnSaveChanges" runat="server" CssClass="btn" Text="Save Changes" 
                    OnClick="btnSaveChanges_Click" ValidationGroup="EditProfile" />
                <asp:Button ID="btnCancelEdit" runat="server" CssClass="btn" Text="Cancel" 
                    OnClick="btnCancelEdit_Click" CausesValidation="false"
                    OnClientClick="hideEditInstructions(); return true;" />
            </asp:Panel>
        </div>

        <!-- Logout -->
        <asp:Button ID="btnLogout" runat="server" CssClass="btn-large" Text="LOGOUT" 
            OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</asp:Content>
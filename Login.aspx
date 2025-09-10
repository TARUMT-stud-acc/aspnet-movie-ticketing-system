<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="MovieTicketingSystem.Login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Cinema Login</title>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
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

        .login-title {
            color: var(--text-color);
            font-size: 40px;
            font-weight: bold;
            text-align: center;
            margin-bottom: 25px;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            padding-top:40px;
        }

        .login-container {
            background-color: var(--card-bg);
            border-radius: var(--border-radius);
            border: 1px solid var(--border-color);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.5);
            padding: 50px;
            width: 30vw;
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
                margin-bottom: 8px;
            }

            .cinema-logo::before {
                content: "🍿";
                font-size: 2.5em;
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
                border-color: var(--primary-red);
                box-shadow: 0 0 0 3px rgba(220, 20, 60, 0.15);
            }

            .form-control::placeholder {
                color: #999999;
            }

            .form-control.error {
                border-color: var(--primary-red);
                background-color: rgba(220, 20, 60, 0.1);
            }

        .validation-message {
            color: var(--primary-red);
            font-size: 12px;
            margin-top: 4px;
            display: block;
            font-weight: 500;
        }

        /* Styling for authentication error messages */
        .error-message {
            color: #dc143c;
            background-color: rgba(220, 20, 60, 0.1);
            border: 1px solid rgba(220, 20, 60, 0.3);
            border-radius: var(--border-radius);
            padding: 12px 16px;
            margin: 15px 0;
            display: block;
            font-size: 14px;
            font-weight: 500;
            text-align: center;
            animation: fadeIn 0.3s ease-in;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .btn-login {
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
            margin-bottom: 15px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-family: 'Poppins', sans-serif;
        }

            .btn-login:hover {
                background-color: #b91c3c;
                transform: translateY(-1px);
                box-shadow: 0 4px 12px rgba(220, 20, 60, 0.4);
            }

            .btn-login:active {
                transform: translateY(0);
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

        .user-type-selection {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            justify-content: center;
        }

        .user-type-option {
            text-align: center;
        }

            .user-type-option input[type="radio"] {
                display: none;
            }

            .user-type-option label {
                display: inline-block;
                padding: 8px 20px;
                border: 2px solid var(--border-color);
                border-radius: 20px;
                cursor: pointer;
                transition: all 0.3s ease;
                background-color: var(--darker-bg);
                color: var(--text-muted);
                font-weight: 600;
                font-size: 13px;
            }

            .user-type-option input[type="radio"]:checked + label {
                background: var(--primary-gradient);
                color: var(--text-color);
                border-color: var(--primary-red);
                transform: scale(1.05);
            }

            .user-type-option label:hover {
                border-color: var(--primary-red);
                color: var(--primary-red);
            }

            .user-type-option input[type="radio"]:checked + label:hover {
                background-color: #b91c3c;
                color: var(--text-color);
            }

        .admin-badge {
            background-color: #ffeaa7;
            color: #d63031;
            padding: 4px 8px;
            border-radius: 10px;
            font-size: 10px;
            font-weight: bold;
            margin-left: 5px;
        }

        .customer-badge {
            background-color: #ddd6fe;
            color: #7c3aed;
            padding: 4px 8px;
            border-radius: 10px;
            font-size: 10px;
            font-weight: bold;
            margin-left: 5px;
        }

        /* Admin form specific styling */
        .admin-form-note {
            background-color: rgba(255, 234, 167, 0.1);
            border-left: 4px solid #ffeaa7;
            padding: 10px;
            margin-bottom: 20px;
            border-radius: 4px;
            color: var(--text-muted);
            font-size: 12px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <h2 class="login-title">LOG IN</h2>
    <div class="login-container">
        <div class="cinema-logo">
            <h1>WELCOME TO CINEMAHUB</h1>
            <p>Ready for movie night? Log in to grab your seats!</p>
        </div>

        <!-- General error message label -->
        <asp:Label ID="lblGeneralError" runat="server" 
                   CssClass="error-message" 
                   Visible="false">
        </asp:Label>

        <asp:UpdatePanel ID="UpdatePanel1" runat="server">
            <contenttemplate>
                <div class="user-type-selection">
                    <div class="user-type-option">
                        <asp:RadioButton ID="rbCustomer" runat="server" GroupName="UserType" Checked="true" AutoPostBack="true" OnCheckedChanged="UserType_CheckedChanged" />
                        <label for="<%= rbCustomer.ClientID %>" id="lblRbCustomer">Customer </label>
                        &nbsp;
                    </div>
                    <div class="user-type-option">
                        <asp:RadioButton ID="rbAdmin" runat="server" GroupName="UserType" AutoPostBack="true" OnCheckedChanged="UserType_CheckedChanged" />
                        <label for="<%= rbAdmin.ClientID %>" id="lblRbAdmin">Admin </label>
                        &nbsp;
                    </div>
                </div>

                <asp:Panel ID="pnlCustomerFields" runat="server" Visible="true">
                    <!-- Customer login error message -->
                    <asp:Label ID="lblCustomerError" runat="server" 
                               CssClass="error-message" 
                               Visible="false">
                    </asp:Label>

                    <div class="form-group">
                        <label for="<%= txtEmail.ClientID %>" id="lblEmail">Email Address <span style="color: var(--primary-red);">*</span></label>
                         <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control"
                            TextMode="Email" placeholder="Enter your email address">
                        </asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email field cannot be empty"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="CustomerLogin" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Please enter a valid email address"
                            ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="CustomerLogin" />
                    </div>

                    <div class="form-group">
                        <label for="<%= txtPassword.ClientID %>" id="lblCustPassword">Password <span style="color: var(--primary-red);">*</span></label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control"
                            TextMode="Password" placeholder="Enter your password">
                         </asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                            ControlToValidate="txtPassword"
                            ErrorMessage="Password field cannot be empty"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="CustomerLogin" />
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlAdminFields" runat="server" Visible="false">
                    <div class="admin-form-note">
                        <strong>Admin Access Only:</strong> Use your administrative credentials to access the management dashboard.
                    </div>
                    
                    <!-- Admin login error message -->
                    <asp:Label ID="lblAdminError" runat="server" 
                               CssClass="error-message" 
                               Visible="false">
                    </asp:Label>
                    
                    <div class="form-group">
                        <label for="<%= txtAdminEmail.ClientID %>" id="lblAdminEmail">Admin Email <span style="color: var(--primary-red);">*</span></label>
                        <asp:TextBox ID="txtAdminEmail" runat="server" CssClass="form-control"
                            TextMode="Email" placeholder="Enter your admin email address">
                        </asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvAdminEmail" runat="server"
                            ControlToValidate="txtAdminEmail"
                            ErrorMessage="Admin email field cannot be empty"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="AdminLogin" />
                        <asp:RegularExpressionValidator ID="revAdminEmail" runat="server"
                            ControlToValidate="txtAdminEmail"
                            ErrorMessage="Please enter a valid email address"
                            ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="AdminLogin" />
                    </div>

                    <div class="form-group">
                        <label for="<%= txtAdminPassword.ClientID %>" id="lblAdminPw">Admin Password <span style="color: var(--primary-red);">*</span></label>
                        <asp:TextBox ID="txtAdminPassword" runat="server" CssClass="form-control"
                            TextMode="Password" placeholder="Enter your admin password">
                        </asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvAdminPassword" runat="server"
                            ControlToValidate="txtAdminPassword"
                            ErrorMessage="Admin password field cannot be empty"
                            CssClass="validation-message"
                            Display="Dynamic"
                            ValidationGroup="AdminLogin" />
                    </div>
                </asp:Panel>

                <asp:Button ID="btnLogin" runat="server" Text="Log In" CssClass="btn-login"
                    OnClick="btnLogin_Click" />
            </contenttemplate>
            <triggers>
                <asp:AsyncPostBackTrigger ControlID="rbCustomer" EventName="CheckedChanged" />
                <asp:AsyncPostBackTrigger ControlID="rbAdmin" EventName="CheckedChanged" />
                <asp:AsyncPostBackTrigger ControlID="btnLogin" EventName="Click" />
            </triggers>
        </asp:UpdatePanel>

        <!-- Only show customer links when customer is selected -->
        <asp:Panel ID="pnlCustomerLinks" runat="server">
            <div class="form-links">
                <p><a href="forgotPw.aspx">Forgot password?</a></p>
                <p>Don't have an account? <a href="register.aspx">Register</a></p>
            </div>
        </asp:Panel>
    </div>
</asp:Content>
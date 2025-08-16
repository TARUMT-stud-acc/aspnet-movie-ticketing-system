<%@ Page Title="Edit Post" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="EditPost.aspx.cs" Inherits="MovieTicketingSystem.EditPost" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .edit-post-container {
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
        }

        .edit-form {
            background: rgba(255, 255, 255, 0.05);
            border-radius: var(--border-radius);
            padding: 30px;
        }

        .edit-form h2 {
            color: #ff6b6b;
            margin-bottom: 25px;
            text-align: center;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            color: #fff; /* white */
            font-weight: 500;
            margin-bottom: 8px;
        }

        .form-control {
            width: 100%;
            padding: 12px;
            border: 2px solid rgba(255, 255, 255, 0.2);
            border-radius: var(--border-radius);
            background: rgba(255, 255, 255, 0.1);
            color: white;
            font-size: 14px;
            box-sizing: border-box;
        }

        .form-control:focus {
            outline: none;
            border-color: #ff6b6b;
        }

        .current-image {
            margin: 15px 0;
            padding: 15px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: var(--border-radius);
        }

        .current-image img {
            max-width: 200px;
            border-radius: var(--border-radius);
        }

        .button-group {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 30px;
        }

        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: var(--border-radius);
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
            display: inline-block;
            text-align: center;
            transition: background 0.3s ease;
        }

        .btn-primary {
            background: var(--primary-gradient);
            color: white;
        }

        .btn-primary:hover {
            background: #ff5252;
        }

        .btn-secondary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
        }

        .btn-secondary:hover {
            background: rgba(255, 255, 255, 0.3);
        }

        .error-message {
            color: #ff6b6b;
            background: rgba(255, 107, 107, 0.1);
            padding: 10px;
            border-radius: var(--border-radius);
            margin-bottom: 20px;
            text-align: center;
        }

        .success-message {
            color: #4caf50;
            background: rgba(76, 175, 80, 0.1);
            padding: 10px;
            border-radius: var(--border-radius);
            margin-bottom: 20px;
            text-align: center;
        }

        .file-upload {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .file-upload input[type="file"] {
            display: none;
        }

        .file-upload-label {
            padding: 8px 16px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: var(--border-radius);
            cursor: pointer;
            color: white;
            font-size: 14px;
            transition: background 0.3s ease;
        }

        .file-upload-label:hover {
            background: rgba(255, 255, 255, 0.3);
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="edit-post-container">
        <div class="edit-form">
            <h2>Edit Your Post</h2>
            
            <asp:Panel ID="ErrorPanel" runat="server" Visible="false" CssClass="error-message">
                <asp:Label ID="ErrorLabel" runat="server" />
            </asp:Panel>
            
            <asp:Panel ID="SuccessPanel" runat="server" Visible="false" CssClass="success-message">
                <asp:Label ID="SuccessLabel" runat="server" />
            </asp:Panel>

            <div class="form-group">
                <label for="PostTitleTextBox">Title</label>
                <asp:TextBox ID="PostTitleTextBox" runat="server" 
                    CssClass="form-control" 
                    placeholder="Enter your post title..." />
            </div>
            
            <div class="form-group">
                <label for="PostContentTextBox">Content</label>
                <asp:TextBox ID="PostContentTextBox" runat="server" 
                    TextMode="MultiLine" 
                    Rows="6" 
                    CssClass="form-control" 
                    placeholder="Share your thoughts about movies, ask questions, or start a discussion..." />
            </div>
            
            <div class="form-group">
                <label for="HashtagsTextBox">Hashtags</label>
                <asp:TextBox ID="HashtagsTextBox" runat="server" 
                    CssClass="form-control" 
                    placeholder="Enter hashtags separated by spaces (e.g., #action #marvel #cinema)" />
            </div>
            
            <div class="form-group">
                <label>Current Image</label>
                <asp:Panel ID="CurrentImagePanel" runat="server" CssClass="current-image">
                    <asp:Image ID="CurrentImage" runat="server" />
                    <br />
                    <asp:CheckBox ID="RemoveImageCheckBox" runat="server" Text="Remove current image" />
                </asp:Panel>
            </div>
            
            <div class="form-group">
                <label>Replace Image (Optional)</label>
                <div class="file-upload">
                    <asp:FileUpload ID="NewImageFileUpload" runat="server" 
                        CssClass="file-upload-input" 
                        accept="image/*" />
                    <label for="NewImageFileUpload" class="file-upload-label">Choose New Image</label>
                </div>
            </div>
            
            <div class="button-group">
                <asp:Button ID="UpdatePostButton" runat="server" 
                    Text="Update Post" 
                    CssClass="btn btn-primary" 
                    OnClick="UpdatePostButton_Click" />
                <asp:Button ID="CancelButton" runat="server" 
                    Text="Cancel" 
                    CssClass="btn btn-secondary" 
                    OnClick="CancelButton_Click" />
            </div>
        </div>
    </div>
</asp:Content>
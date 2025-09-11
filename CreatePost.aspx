<%@ Page Title="Create Post" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="CreatePost.aspx.cs" Inherits="MovieTicketingSystem.CreatePost" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .create-discussion-container {
            max-width: 700px;
            margin: 60px auto 40px auto;
            padding: 40px;
            background: linear-gradient(135deg, rgba(255,255,255,0.08), rgba(255,255,255,0.03));
            border-radius: var(--border-radius);
            border: 1px solid rgba(255,255,255,0.1);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
            backdrop-filter: blur(10px);
        }
        .form-group {
            margin-bottom: 25px;
            position: relative;
        }
        .form-group label {
            color: var(--text-color);
            font-weight: 600;
            font-size: 14px;
            margin-bottom: 8px;
            display: block;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid rgba(255,255,255,0.2);
            border-radius: var(--border-radius);
            background-color: rgba(255,255,255,0.1);
            color: var(--text-color);
            font-size: 14px;
            transition: all 0.3s ease;
        }
        .form-control:focus {
            outline: none;
            border-color: var(--primary-red);
            box-shadow: 0 0 10px rgba(255,107,107,0.3);
        }
        .form-title {
            color: var(--text-color);
            font-size: 28px;
            font-weight: 700;
            text-align: center;
            margin-bottom: 30px;
        }
        .button-container {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 30px;
        }
        .submit-btn {
            padding: 12px 24px;
            background: var(--primary-gradient);
            color: var(--text-color);
            border: none;
            border-radius: var(--border-radius);
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
            font-family: "Poppins", sans-serif;
        }
        .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(255,107,107,0.3);
        }
        .btn-secondary {
            background: transparent;
            border: 2px solid var(--primary-red);
            color: var(--primary-red);
            font-family: "Poppins", sans-serif;
        }
        .btn-secondary:hover {
            background: var(--primary-red);
            color: var(--text-color);
        }
        .hashtag-suggestions, .relevant-movies {
            position: absolute;
            width: 100%;
            background-color: #2c3e50;
            border: 1px solid #34495e;
            border-radius: var(--border-radius);
            z-index: 1000;
            max-height: 200px;
            overflow-y: auto;
            margin-top: 5px;
        }
        .suggestion-item, .movie-item {
            padding: 10px;
            cursor: pointer;
            color: #ecf0f1;
            transition: background-color 0.2s;
        }
        .suggestion-item:hover, .movie-item:hover {
            background-color: #34495e;
        }
        .movie-item {
            display: flex;
            align-items: center;
        }
        .movie-poster-small {
            width: 40px;
            height: 60px;
            margin-right: 10px;
            border-radius: 4px;
        }
        .file-upload-btn {
            padding: 10px 15px;
            background-color: var(--primary-mint);
            color: black;
            border: 1px solid rgba(255,255,255,0.3);
            border-radius: var(--border-radius);
            cursor: pointer;
            
            font-family: 'Poppins', sans-serif;
        }
        .file-upload-btn:hover {
            transition: all 0.3s ease;
        }
        .success-message {
            text-align: center;
            color: #28a745;
            background: rgba(40, 167, 69, 0.1);
            padding: 15px;
            border-radius: var(--border-radius);
            border: 1px solid rgba(40, 167, 69, 0.3);
        }

        /* Responsive margins for mobile devices */
        @media (max-width: 768px) {
            .create-discussion-container {
                margin: 40px auto 20px auto;
                padding: 30px 20px;
            }
        }

        @media (max-width: 480px) {
            .create-discussion-container {
                margin: 30px auto 15px auto;
                padding: 25px 15px;
            }
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="create-discussion-container">
        <h2 class="form-title">Create a New Post</h2>
        
        <asp:Panel ID="FormPanel" runat="server">
            <div class="form-group">
                <label for="PostTitleTextBox">Title</label>
                <asp:TextBox ID="PostTitleTextBox" runat="server" CssClass="form-control" placeholder="Enter post title..." />
            </div>
            <div class="form-group">
                <label for="PostContentTextBox">Content</label>
                <asp:TextBox ID="PostContentTextBox" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control" placeholder="Share your thoughts..." />
            </div>
            <div class="form-group">
                <label for="HashtagsTextBox">Hashtags</label>
                <asp:TextBox ID="HashtagsTextBox" runat="server" CssClass="form-control" placeholder="Type # to see suggestions..." onkeyup="showSuggestions();showRelevantMovies();" />
                <div id="HashtagSuggestions" class="hashtag-suggestions"></div>
                <div id="RelevantMovies" class="relevant-movies"></div>
            </div>
            <div class="form-group">
                <label>Attach Images (Optional)</label><br />
                <asp:FileUpload ID="ImageFileUpload" runat="server" CssClass="file-upload-input" style="display:none;" ClientIDMode="Static" AllowMultiple="true" />
                <button type="button" id="ChooseImageBtn" class="file-upload-btn">📁 Choose Images</button>
                <span id="SelectedImageName" style="color:var(--text-color);margin-left:10px;font-size:13px;opacity:0.8;"></span>
            </div>
            <div class="button-container">
                <asp:Button ID="SubmitPostButton" runat="server" Text="📝 Submit Post" CssClass="submit-btn" OnClick="SubmitPostButton_Click" />
                <asp:Button ID="BackToForumButton" runat="server" Text="← Back to Forum" CssClass="submit-btn btn-secondary" OnClick="BackToForumButton_Click" />
            </div>
        </asp:Panel>

        <asp:Panel ID="SuccessPanel" runat="server" Visible="false" CssClass="success-message">
            <h3>Post Created Successfully!</h3>
            <p>Your post is now live in the forum.</p>
        </asp:Panel>
    </div>
</asp:Content>

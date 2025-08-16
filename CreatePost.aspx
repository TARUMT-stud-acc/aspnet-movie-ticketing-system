<%@ Page Title="Create Post" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="CreatePost.aspx.cs" Inherits="MovieTicketingSystem.CreatePost" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .create-discussion-container {
            max-width: 700px;
            margin: 0 auto;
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
            color: #fff; 
            font-weight: 600; 
            font-size: 14px;
            margin-bottom: 8px;
            display: block;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .form-control { 
            width: 100%; 
            padding: 14px 16px; 
            border-radius: var(--border-radius); 
            background: rgba(255,255,255,0.08); 
            color: #fff; 
            border: 2px solid rgba(255,255,255,0.15); 
            font-size: 14px;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }
        .form-control:focus { 
            border-color: #ff6b6b; 
            outline: none; 
            background: rgba(255,255,255,0.12);
            box-shadow: 0 0 0 3px rgba(255, 107, 107, 0.1);
        }
        .form-control::placeholder {
            color: rgba(255, 255, 255, 0.5);
        }
        .hashtag-suggestions { 
            margin-top: 8px; 
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
        }
        .hashtag-suggestion { 
            display: inline-block; 
            background: linear-gradient(135deg, #ff6b6b, #ee5a52); 
            color: #fff; 
            border-radius: 20px; 
            padding: 6px 12px; 
            margin: 2px; 
            cursor: pointer; 
            font-size: 12px;
            font-weight: 500;
            transition: all 0.3s ease;
            border: none;
            box-shadow: 0 2px 8px rgba(255, 107, 107, 0.3);
        }
        .hashtag-suggestion:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(255, 107, 107, 0.4);
            background: linear-gradient(135deg, #ff5252, #d32f2f);
        }
        .relevant-movies { 
            margin-top: 12px; 
            background: linear-gradient(135deg, rgba(255,255,255,0.1), rgba(255,255,255,0.05)); 
            border-radius: var(--border-radius); 
            padding: 12px 16px; 
            border: 1px solid rgba(255,255,255,0.1);
        }
        .movie-title { 
            color: #ff6b6b; 
            font-weight: 600; 
            margin-right: 10px; 
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .success-message { 
            color: #4caf50; 
            background: linear-gradient(135deg, rgba(76,175,80,0.15), rgba(76,175,80,0.05)); 
            padding: 16px 20px; 
            border-radius: var(--border-radius); 
            margin-bottom: 25px; 
            text-align: center; 
            border: 1px solid rgba(76,175,80,0.2);
            font-weight: 500;
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.1);
        }
        
        /* Button Styles */
        .submit-btn {
            background: var(--primary-gradient);
            color: white;
            border: none;
            padding: 12px 24px;
            border-radius: var(--border-radius);
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            box-shadow: 0 4px 15px rgba(255, 107, 107, 0.3);
            position: relative;
            overflow: hidden;
        }
        
        .submit-btn:hover {
            transform: translateY(-2px);
            background: linear-gradient(135deg, #ff5252, #d32f2f);
        }
        
        .submit-btn:active {
            transform: translateY(0);
            box-shadow: 0 2px 10px rgba(255, 107, 107, 0.3);
        }
        
        .submit-btn:disabled {
            background: rgba(255, 255, 255, 0.2);
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
        
        /* back to forum button */
        .btn-secondary {
            background: linear-gradient(135deg, rgba(255,255,255,0.1), rgba(255,255,255,0.05));
            border: 2px solid rgba(255,255,255,0.3);
            color: #fff;
        }
        
        .btn-secondary:hover {
            background: var(--primary-gradient);
            transform: translateY(-2px);
            border-color: var(--primary-gradient);
        }
        
        /* File Upload Button */
        .file-upload-btn {
            background: linear-gradient(135deg, #4CAF50, #45a049);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: var(--border-radius);
            font-size: 13px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-right: 10px;
        }
        
        .file-upload-btn:hover {
            background: linear-gradient(135deg, #45a049, #3d8b40);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(76, 175, 80, 0.3);
        }
        
        /* Button Container */
        .button-container {
            display: flex;
            gap: 15px;
            margin-top: 30px;
            justify-content: flex-start;
            align-items: center;
        }
        
        /* Loading State */
        .submit-btn.loading {
            background: linear-gradient(135deg, #ccc, #999);
            cursor: wait;
            position: relative;
        }
        
        .submit-btn.loading::after {
            content: '';
            position: absolute;
            width: 16px;
            height: 16px;
            top: 50%;
            left: 50%;
            margin-left: -8px;
            margin-top: -8px;
            border: 2px solid transparent;
            border-top: 2px solid white;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        /* Ripple Effect */
        .ripple {
            position: absolute;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.3);
            transform: scale(0);
            animation: ripple-animation 0.6s linear;
            pointer-events: none;
        }
        
        @keyframes ripple-animation {
            to {
                transform: scale(4);
                opacity: 0;
            }
        }
        
        /* Responsive Design */
        @media (max-width: 768px) {
            .button-container {
                flex-direction: column;
                gap: 10px;
            }
            
            .submit-btn {
                width: 100%;
                padding: 14px 20px;
            }
        }
    </style>
    <script>
        // Hashtag suggestions
        const hashtagList = ['#action', '#marvel', '#cinema', '#classic', '#tips', '#spiderman', '#batman', '#oppenheimer', '#barbie'];
        const movieHashtags = ['#spiderman', '#batman', '#oppenheimer', '#barbie'];
        const movieMap = {
            '#spiderman': ['Spider-Man: No Way Home', 'Spider-Man: Into the Spider-Verse'],
            '#batman': ['The Batman (2022)', 'The Dark Knight'],
            '#oppenheimer': ['Oppenheimer'],
            '#barbie': ['Barbie (2023)']
        };
        function showSuggestions() {
            const input = document.getElementById('HashtagsTextBox');
            const val = input.value.toLowerCase();
            const sugg = document.getElementById('HashtagSuggestions');
            sugg.innerHTML = '';
            if (val.length > 0) {
                hashtagList.filter(h => h.startsWith(val) && h !== val).forEach(h => {
                    const span = document.createElement('span');
                    span.className = 'hashtag-suggestion';
                    span.innerText = h;
                    span.onclick = function () {
                        input.value = h + ' ';
                        showSuggestions();
                        showRelevantMovies();
                    };
                    sugg.appendChild(span);
                });
            }
        }
        function showRelevantMovies() {
            const input = document.getElementById('HashtagsTextBox');
            const val = input.value.toLowerCase();
            const rel = document.getElementById('RelevantMovies');
            rel.innerHTML = '';
            movieHashtags.forEach(tag => {
                if (val.includes(tag)) {
                    rel.innerHTML += '<div class="movie-title">Relevant Movie(s):</div>' + movieMap[tag].map(m => '<span>' + m + '</span>').join(', ');
                }
            });
        }
        function setupImageUpload() {
            document.getElementById('ChooseImageBtn').onclick = function () {
                document.getElementById('ImageFileUpload').click();
            };
            document.getElementById('ImageFileUpload').onchange = function () {
                const file = this.files[0];
                if (file) {
                    document.getElementById('SelectedImageName').innerText = file.name;
                }
            };
        }
        window.onload = function () {
            showSuggestions();
            showRelevantMovies();
            setupImageUpload();
            setupButtonInteractions();
        };

        function setupButtonInteractions() {
            // Add loading state to submit button
            const submitBtn = document.getElementById('SubmitPostButton');
            if (submitBtn) {
                submitBtn.addEventListener('click', function () {
                    // Add loading class
                    this.classList.add('loading');
                    this.disabled = true;
                    this.innerHTML = 'Submitting...';

                    // Remove loading state after 3 seconds (in case of error)
                    setTimeout(() => {
                        this.classList.remove('loading');
                        this.disabled = false;
                        this.innerHTML = '📝 Submit Post';
                    }, 3000);
                });
            }

            // Add ripple effect to buttons
            const buttons = document.querySelectorAll('.submit-btn, .file-upload-btn');
            buttons.forEach(button => {
                button.addEventListener('click', function (e) {
                    const ripple = document.createElement('span');
                    const rect = this.getBoundingClientRect();
                    const size = Math.max(rect.width, rect.height);
                    const x = e.clientX - rect.left - size / 2;
                    const y = e.clientY - rect.top - size / 2;

                    ripple.style.width = ripple.style.height = size + 'px';
                    ripple.style.left = x + 'px';
                    ripple.style.top = y + 'px';
                    ripple.classList.add('ripple');

                    this.appendChild(ripple);

                    setTimeout(() => {
                        ripple.remove();
                    }, 600);
                });
            });
        }
    </script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" />
    <div class="create-discussion-container">
        <asp:Panel ID="SuccessPanel" runat="server" Visible="false" CssClass="success-message">
            <asp:Label ID="SuccessLabel" runat="server" Text="Your post has been submitted! Redirecting back to forum..." />
        </asp:Panel>
        <asp:Panel ID="FormPanel" runat="server" Visible="true">
            <h2 style="color: var(--primary-red);">Create New Discussion</h2>
            
            <div class="form-group">
                <label for="PostTitleTextBox">Title</label>
                <asp:TextBox ID="PostTitleTextBox" runat="server" CssClass="form-control" placeholder="Enter your post title..." />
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
                <label>Attach Image (Optional)</label><br />
                <asp:FileUpload ID="ImageFileUpload" runat="server" CssClass="file-upload-input" style="display:none;" />
                <button type="button" id="ChooseImageBtn" class="file-upload-btn">📁 Choose Image</button>
                <span id="SelectedImageName" style="color:#fff;margin-left:10px;font-size:13px;opacity:0.8;"></span>
            </div>
            <div class="button-container">
                <asp:Button ID="SubmitPostButton" runat="server" Text="📝 Submit Post" CssClass="submit-btn" OnClick="SubmitPostButton_Click" />
                <asp:Button ID="BackToForumButton" runat="server" Text="← Back to Forum" CssClass="submit-btn btn-secondary" OnClick="BackToForumButton_Click" />
            </div>
        </asp:Panel>
    </div>
</asp:Content>
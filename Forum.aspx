<%@ Page Title="Forum - Movie Discussions" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Forum.aspx.cs" Inherits="MovieTicketingSystem.Forum" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/Styles/Forum.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <script src="Scripts/forum.js"></script>
    <script type="text/javascript">
        // Maintain scroll position after postbacks
        var scrollPosition = 0;
        
        function maintainScrollPosition() {
            // Store scroll position before postback
            scrollPosition = window.pageYOffset || document.documentElement.scrollTop;
            var scrollField = document.getElementById('__SCROLLPOSITION');
            if (scrollField) {
                scrollField.value = scrollPosition;
            }
        }
        
        function restoreScrollPosition() {
            // Restore scroll position after postback
            var savedPosition = document.getElementById('__SCROLLPOSITION');
            if (savedPosition && savedPosition.value) {
                setTimeout(function() {
                    window.scrollTo(0, parseInt(savedPosition.value));
                }, 100);
            }
        }

        // Message display functionality
        function showMessage(message, type) {
            // Remove existing message if any
            var existingMessage = document.getElementById('forumMessage');
            if (existingMessage) {
                existingMessage.remove();
            }

            // Create message element
            var messageDiv = document.createElement('div');
            messageDiv.id = 'forumMessage';
            messageDiv.className = 'forum-message ' + type;
            messageDiv.innerHTML = '<span>' + message + '</span><button onclick="this.parentElement.remove()">&times;</button>';
            
            // Insert at top of main content
            var mainContent = document.querySelector('.main-content');
            if (mainContent) {
                mainContent.insertBefore(messageDiv, mainContent.firstChild);
                
                // Auto-remove after 5 seconds
                setTimeout(function() {
                    if (messageDiv.parentElement) {
                        messageDiv.remove();
                    }
                }, 5000);
            }
        }

        // Delete confirmation
                function confirmDelete() {
                    return confirm('Are you sure you want to delete this post? This action cannot be undone.');
                }

                function confirmDeleteComment() {
                    return confirm('Are you sure you want to delete this comment? This action cannot be undone.');
                }
        
        // Add scroll position hidden field and restore position
        window.addEventListener('load', function() {
            var scrollField = document.getElementById('__SCROLLPOSITION');
            if (!scrollField) {
                scrollField = document.createElement('input');
                scrollField.type = 'hidden';
                scrollField.id = '__SCROLLPOSITION';
                scrollField.name = '__SCROLLPOSITION';
                document.forms[0].appendChild(scrollField);
            }
            
            // Restore scroll position on page load
            restoreScrollPosition();
        });
        
        // Store scroll position before any form submission
        document.addEventListener('submit', maintainScrollPosition);
        
        // Also store scroll position before any postback
        document.addEventListener('click', function(e) {
            if (e.target.tagName === 'A' || e.target.tagName === 'BUTTON' || e.target.type === 'submit') {
                maintainScrollPosition();
            }
        });
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" />
    <div class="forum-container">
        <!-- Sidebar with Dynamic Hashtags -->
        <div class="sidebar">
            <div class="hashtag-section">
                <h3>Popular Topics</h3>
                <ul class="hashtag-list">
                    <asp:Repeater ID="HashtagRepeater" runat="server" OnItemCommand="HashtagRepeater_ItemCommand">
                        <ItemTemplate>
                            <li class="hashtag-item">
                                <asp:LinkButton ID="HashtagLink" runat="server" 
                                    CssClass="hashtag-link" 
                                    CommandName="FilterByHashtag" 
                                    CommandArgument='<%# Eval("Hashtag") %>'>
                                    <span class="tag-text">#<%# Eval("Hashtag") %></span>
                                    <span class="hashtag-count"><%# Eval("PostCount") %></span>
                                </asp:LinkButton>
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </div>
        </div>
        <!-- Main Content -->
        <div class="main-content">
            <!-- Create New Discussion Button -->
            <div style="margin-bottom: 30px;">
                <asp:Button ID="CreateDiscussionButton" runat="server" Text="Create New Discussion" CssClass="submit-btn" OnClick="CreateDiscussionButton_Click" />
            </div>
            
            <!-- Filter Section -->
            <div class="filter-section">
                <div class="filter-controls">
                    <div class="search-box">
                        <asp:TextBox ID="SearchTextBox" runat="server" CssClass="search-input" placeholder="Search discussions..." />
                        <asp:Button ID="SearchButton" runat="server" Text="Search" CssClass="search-btn" OnClick="SearchButton_Click" />
                    </div>
                    
                    
                    <asp:DropDownList ID="FilterSort" runat="server" CssClass="filter-dropdown">
                        <asp:ListItem Text="Most Recent" Value="recent" />
                        <asp:ListItem Text="Most Popular" Value="popular" />
                        <asp:ListItem Text="Most Comments" Value="comments" />
                        <asp:ListItem Text="Least Recent" Value="least_recent" />
                        <asp:ListItem Text="Least Popular" Value="least_popular" />
                        <asp:ListItem Text="Least Comments" Value="least_comments" />
                    </asp:DropDownList>
                    
                    <asp:Button ID="FilterButton" runat="server" Text="Apply Filter" CssClass="filter-btn" OnClick="FilterButton_Click" />
                    <asp:Button ID="ClearFilterButton" runat="server" Text="Clear" CssClass="clear-filter-btn" OnClick="ClearFilterButton_Click" />
                </div>
            </div>
            
            <!-- Posts Section -->
            <div class="posts-section">
                <h3>Recent Discussions</h3>
                <asp:Repeater ID="PostsRepeater" runat="server" OnItemCommand="PostsRepeater_ItemCommand" OnItemDataBound="PostsRepeater_ItemDataBound">
                    <ItemTemplate>
                        <div class="post-item" data-post-id='<%# Eval("PostID") %>'>
                    <asp:HiddenField ID="PostIdHidden" runat="server" Value='<%# Eval("PostID") %>' />
                    <div class="post-header">
                        <div class="post-author">
                            <div class="author-avatar"><%# GetInitials(Eval("AuthorName")) %></div>
                            <div class="author-info">
                                <h4><%#: Eval("AuthorName") %></h4>
                                <div class="post-date"><%#: FormatDate(Eval("CreatedDate")) %></div>
                            </div>
                        </div>
                    </div>
                    <div class="post-content">
                        <h4><%#: Eval("Title") %></h4>
                        <div class="post-text"><%#: Eval("Content") %></div>
                        <asp:Repeater ID="ImagesRepeater" runat="server" DataSource='<%# GetPostImages(Eval("ImagePath")) %>'>
                            <ItemTemplate>
                                <asp:Image ID="PostImage" runat="server" ImageUrl='<%# Container.DataItem %>' CssClass="post-image" />
                            </ItemTemplate>
                        </asp:Repeater>
                        <div class="post-hashtags">
                            <asp:Repeater ID="HashtagsRepeater" runat="server" DataSource='<%# GetPostHashtags(Eval("PostID")) %>' OnItemCommand="PostHashtags_ItemCommand">
                                <ItemTemplate>
                                    <asp:LinkButton ID="PostHashtagLink" runat="server" CssClass="hashtag clickable"
                                        CommandName="FilterByHashtag" CommandArgument='<%# Eval("Hashtag") %>'
                                        Text='<%# "#" + Eval("Hashtag") %>' />
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                    </div>
                    <div class="post-stats">
                        <div class="stat-item">
                            <asp:LinkButton ID="LikeButton" runat="server" 
                                CommandName="ToggleLike" 
                                CommandArgument='<%# Eval("PostID") %>'
                                CssClass='<%# GetLikeButtonClass(Eval("PostID")) %>'
                                OnClientClick="maintainScrollPosition();">
                                <i class="fas fa-heart like-icon"></i>
                                <span class="like-count"><%# Eval("LikeCount") %></span>
                            </asp:LinkButton>
                        </div>
                        <div class="stat-item">
                            <asp:LinkButton ID="CommentButton" runat="server" 
                                CommandName="ToggleComments" 
                                CommandArgument='<%# Eval("PostID") %>'
                                CssClass="comment-btn"
                                OnClientClick="maintainScrollPosition();">
                                <i class="fas fa-comment comment-icon"></i>
                                <span class="comment-count"><%# Eval("CommentCount") %></span>
                            </asp:LinkButton>
                        </div>
                        <div class="stat-item">
                            <asp:LinkButton ID="DeletePostButton" runat="server"
                                CommandName="DeletePost"
                                CommandArgument='<%# Eval("PostID") %>'
                                CssClass="delete-btn"
                                Visible='<%# CanEditPost(Eval("AuthorID")) %>'
                                OnClientClick="return confirmDelete();">
                                <i class="fas fa-trash delete-icon"></i>
                                <span class="delete-text">Delete</span>
                            </asp:LinkButton>
                        </div>
                    </div>
                    <asp:Panel ID="CommentsPanel" runat="server">
                    <div class="comments-section" style="display:block;">
                        <asp:Repeater ID="CommentsRepeater" runat="server" OnItemDataBound="CommentsRepeater_ItemDataBound" OnItemCommand="CommentsRepeater_ItemCommand">
                            <ItemTemplate>
                                <div class="comment-item" data-comment-id='<%# Eval("CommentID") %>'>
                                    <asp:HiddenField ID="CommentIdHidden" runat="server" Value='<%# Eval("CommentID") %>' />
                                    <div class="comment-header">
                                        <span class="comment-author"><%#: Eval("AuthorName") %></span>
                                        <span class="comment-date"><%#: FormatDate(Eval("CreatedDate")) %></span>
                                    </div>
                                    <div class="comment-text"><%#: Eval("Content") %></div>
                                    <div class="comment-actions">
                                        <asp:LinkButton ID="CommentLikeBtn" runat="server" 
                                            CommandName="ToggleCommentLike" 
                                            CommandArgument='<%# Eval("CommentID") %>'
                                            CssClass="comment-like-btn"
                                            OnClientClick="maintainScrollPosition();">
                                            <i class="fas fa-heart comment-like-icon"></i>
                                            <asp:Label ID="CommentLikeCount" runat="server" CssClass="comment-like-count" Text="0"></asp:Label>
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="DeleteCommentBtn" runat="server" 
                                            CommandName="DeleteComment" 
                                            CommandArgument='<%# Eval("CommentID") %>' 
                                            CssClass="comment-delete-btn" 
                                            Visible='<%# CanDeleteComment(Eval("AuthorID")) %>'
                                            OnClientClick="return confirmDeleteComment();">
                                            <i class="fas fa-trash comment-delete-icon"></i>
                                            <span class="comment-delete-text">Delete</span>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                        <!-- Comment Form -->
                        <div class="comment-form">
                            <asp:TextBox ID="CommentTextBox" runat="server" CssClass="comment-input" placeholder="Write a comment..." />
                            <asp:Button ID="CommentSubmitButton" runat="server" 
                                CommandName="AddComment" 
                                CommandArgument='<%# Eval("PostID") %>'
                                CssClass="comment-submit" 
                                Text="Post" UseSubmitBehavior="true" CausesValidation="false" />
                        </div>
                    </asp:Panel>
                    </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>
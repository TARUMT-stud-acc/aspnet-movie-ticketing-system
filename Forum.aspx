<%@ Page Title="Forum - Movie Discussions" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Forum.aspx.cs" Inherits="MovieTicketingSystem.Forum" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="/Styles/Forum.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <script src="Scripts/forum.js"></script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" />
    <div class="forum-container">
        <!-- Sidebar with Hardcoded Hashtags -->
        <div class="sidebar">
            <div class="hashtag-section">
                <h3>Popular Topics</h3>
                <ul class="hashtag-list">
                    <li class="hashtag-item"><a class="hashtag-link" href="#">#action <span class="hashtag-count">12</span></a></li>
                    <li class="hashtag-item"><a class="hashtag-link" href="#">#marvel <span class="hashtag-count">8</span></a></li>
                    <li class="hashtag-item"><a class="hashtag-link" href="#">#cinema <span class="hashtag-count">6</span></a></li>
                    <li class="hashtag-item"><a class="hashtag-link" href="#">#classic <span class="hashtag-count">5</span></a></li>
                    <li class="hashtag-item"><a class="hashtag-link" href="#">#tips <span class="hashtag-count">3</span></a></li>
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
                        <asp:Button ID="SearchButton" runat="server" Text="Search" CssClass="search-btn" OnClientClick="return false;" />
                    </div>
                    
                    <asp:DropDownList ID="FilterCategory" runat="server" CssClass="filter-dropdown">
                        <asp:ListItem Text="All Categories" Value="" />
                        <asp:ListItem Text="Action" Value="action" />
                        <asp:ListItem Text="Marvel" Value="marvel" />
                        <asp:ListItem Text="Cinema" Value="cinema" />
                        <asp:ListItem Text="Classic" Value="classic" />
                        <asp:ListItem Text="Tips" Value="tips" />
                    </asp:DropDownList>
                    
                    <asp:DropDownList ID="FilterSort" runat="server" CssClass="filter-dropdown">
                        <asp:ListItem Text="Most Recent" Value="recent" />
                        <asp:ListItem Text="Most Popular" Value="popular" />
                        <asp:ListItem Text="Most Comments" Value="comments" />
                    </asp:DropDownList>
                    
                    <asp:Button ID="FilterButton" runat="server" Text="Apply Filter" CssClass="filter-btn" OnClientClick="return false;" />
                    <asp:Button ID="ClearFilterButton" runat="server" Text="Clear" CssClass="clear-filter-btn" OnClientClick="return false;" />
                </div>
            </div>
            
            <!-- Posts Section -->
            <div class="posts-section">
                <h3>Recent Discussions</h3>
                <!-- Hardcoded posts for demo -->
                <div class="post-item" data-post-id="1">
                    <div class="post-header">
                        <div class="post-author">
                            <div class="author-avatar">MF</div>
                            <div class="author-info">
                                <h4>MovieFan</h4>
                                <div class="post-date">2h ago</div>
                            </div>
                        </div>
                    </div>
                    <div class="post-content">
                        <h4>Best Action Movies of 2024</h4>
                        <div class="post-text">What are your favorite action movies this year? I loved the new Marvel movie!</div>
                        <div class="post-hashtags">
                            <span class="hashtag clickable" data-hashtag="action">#action</span>
                            <span class="hashtag clickable" data-hashtag="marvel">#marvel</span>
                        </div>
                    </div>
                    <div class="post-stats">
                        <div class="stat-item"><span class="like-btn liked" data-post-id="1">Likes 8</span></div>
                        <div class="stat-item"><span class="comment-btn" data-post-id="1"> 3 Comments</span></div>
                    </div>
                    <div class="comments-section" style="display:block;">
                        <div class="comment-item" data-comment-id="1">
                            <div class="comment-header">
                                <span class="comment-author">CinemaLover</span>
                                <span class="comment-date">1h ago</span>
                            </div>
                            <div class="comment-text">I agree! The special effects were amazing.</div>
                            <div class="comment-actions">
                                <span class="comment-like-btn" data-comment-id="1">Likes 2</span>
                                <span class="comment-reply-btn">Reply</span>
                            </div>
                        </div>
                        <div class="comment-item" data-comment-id="2">
                            <div class="comment-header">
                                <span class="comment-author">FilmCritic</span>
                                <span class="comment-date">30m ago</span>
                            </div>
                            <div class="comment-text">Have you seen the latest DC movie? It was also great!</div>
                            <div class="comment-actions">
                                <span class="comment-like-btn liked" data-comment-id="2">Likes 1</span>
                                <span class="comment-reply-btn">Reply</span>
                            </div>
                        </div>
                        <!-- Comment Form -->
                        <div class="comment-form">
                            <input type="text" class="comment-input" placeholder="Write a comment..." data-post-id="1" />
                            <button class="comment-submit" data-post-id="1">Post</button>
                        </div>
                    </div>
                </div>
                <div class="post-item" data-post-id="2">
                    <div class="post-header">
                        <div class="post-author">
                            <div class="author-avatar">CL</div>
                            <div class="author-info">
                                <h4>CinemaLover</h4>
                                <div class="post-date">4h ago</div>
                            </div>
                        </div>
                    </div>
                    <div class="post-content">
                        <h4>Cinema Experience Tips</h4>
                        <div class="post-text">Share your tips for the best movie theater experience. I always bring my own snacks!</div>
                        <div class="post-hashtags">
                            <span class="hashtag clickable" data-hashtag="cinema">#cinema</span>
                            <span class="hashtag clickable" data-hashtag="tips">#tips</span>
                        </div>
                    </div>
                    <div class="post-stats">
                        <div class="stat-item"><span class="like-btn" data-post-id="2">Likes 3</span></div>
                        <div class="stat-item"><span class="comment-btn" data-post-id="2"> 1 Comment</span></div>
                    </div>
                    <div class="comments-section" style="display:block;">
                        <div class="comment-item" data-comment-id="3">
                            <div class="comment-header">
                                <span class="comment-author">MovieFan</span>
                                <span class="comment-date">2h ago</span>
                            </div>
                            <div class="comment-text">Great tips! I also recommend arriving early for the best seats.</div>
                            <div class="comment-actions">
                                <span class="comment-like-btn" data-comment-id="3">Likes 0</span>
                                <span class="comment-reply-btn">Reply</span>
                            </div>
                        </div>
                        <!-- Comment Form -->
                        <div class="comment-form">
                            <input type="text" class="comment-input" placeholder="Write a comment..." data-post-id="2" />
                            <button class="comment-submit" data-post-id="2">Post</button>
                        </div>
                    </div>
                </div>
                <div class="post-item" data-post-id="3">
                    <div class="post-header">
                        <div class="post-author">
                            <div class="author-avatar">FC</div>
                            <div class="author-info">
                                <h4>FilmCritic</h4>
                                <div class="post-date">6h ago</div>
                            </div>
                        </div>
                    </div>
                    <div class="post-content">
                        <h4>Classic Movies That Still Hold Up</h4>
                        <div class="post-text">Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged.</div>
                        <div class="post-hashtags">
                            <span class="hashtag clickable" data-hashtag="classic">#classic</span>
                            <span class="hashtag clickable" data-hashtag="cinema">#cinema</span>
                        </div>
                    </div>
                    <div class="post-stats">
                        <div class="stat-item"><span class="like-btn" data-post-id="3">Likes 12</span></div>
                        <div class="stat-item"><span class="comment-btn" data-post-id="3"> 5 Comments</span></div>
                    </div>
                    <div class="comments-section" style="display:block;">
                        <div class="comment-item" data-comment-id="4">
                            <div class="comment-header">
                                <span class="comment-author">MovieFan</span>
                                <span class="comment-date">5h ago</span>
                            </div>
                            <div class="comment-text">Citizen Kane is still amazing!</div>
                            <div class="comment-actions">
                                <span class="comment-like-btn" data-comment-id="4">Likes 3</span>
                                <span class="comment-reply-btn">Reply</span>
                            </div>
                        </div>
                        <div class="comment-item" data-comment-id="5">
                            <div class="comment-header">
                                <span class="comment-author">CinemaLover</span>
                                <span class="comment-date">4h ago</span>
                            </div>
                            <div class="comment-text">The Godfather trilogy never gets old.</div>
                            <div class="comment-actions">
                                <span class="comment-like-btn" data-comment-id="5">Likes 2</span>
                                <span class="comment-reply-btn">Reply</span>
                            </div>
                        </div>
                        <!-- Comment Form -->
                        <div class="comment-form">
                            <input type="text" class="comment-input" placeholder="Write a comment..." data-post-id="3" />
                            <button class="comment-submit" data-post-id="3">Post</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
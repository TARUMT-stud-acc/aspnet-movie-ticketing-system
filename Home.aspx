<%@ Page Title="Home" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="MovieTicketingSystem.Home" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="Styles/Home.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Hero Section -->
    <div class="hero-section">
        <div class="hero-content">
            <h1 class="hero-title">Welcome to CinemaHub</h1>
            <p class="hero-subtitle">Your ultimate destination for movies, discussions, and cinematic experiences</p>
            <div class="hero-buttons">
                <asp:Button ID="BrowseMoviesBtn" runat="server" Text="Browse Movies" CssClass="btn btn-primary" OnClick="BrowseMoviesBtn_Click" />
                <asp:Button ID="JoinForumBtn" runat="server" Text="Join Forum" CssClass="btn btn-secondary" OnClick="JoinForumBtn_Click" />
            </div>
        </div>
        <div class="hero-image">
            <div class="movie-poster-grid">
                <div class="poster poster-1"></div>
                <div class="poster poster-2"></div>
                <div class="poster poster-3"></div>
                <div class="poster poster-4"></div>
            </div>
        </div>
    </div>

    <!-- Featured Movies Section -->
    <div class="featured-section">
        <div class="section-header">
            <h2>Featured Movies</h2>
            <p>Discover the latest blockbusters and hidden gems</p>
        </div>
        
        <div class="movies-grid">
            <!-- Movie 1 -->
            <div class="movie-card featured">
                <div class="movie-poster">
                    <img src="/Image/movie1.jpg" alt="Action Movie" />
                    <div class="movie-overlay">
                        <div class="movie-rating">⭐ 8.5</div>
                        <div class="movie-genre">Action</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>Avengers: Endgame</h3>
                    <p class="movie-year">2024</p>
                    <p class="movie-description">The epic conclusion to the Marvel Cinematic Universe saga.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket1" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                        <asp:Button ID="ViewDetails1" runat="server" Text="Details" CssClass="btn btn-small btn-outline" OnClick="ViewDetails_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 2 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie1.jpg" alt="Drama Movie" />
                    <div class="movie-overlay">
                        <div class="movie-rating">⭐ 9.1</div>
                        <div class="movie-genre">Drama</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>The Shawshank Redemption</h3>
                    <p class="movie-year">1994</p>
                    <p class="movie-description">A timeless story of hope and friendship.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket2" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                        <asp:Button ID="ViewDetails2" runat="server" Text="Details" CssClass="btn btn-small btn-outline" OnClick="ViewDetails_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 3 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie1.jpg" alt="Comedy Movie" />
                    <div class="movie-overlay">
                        <div class="movie-rating">⭐ 7.8</div>
                        <div class="movie-genre">Comedy</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>La La Land</h3>
                    <p class="movie-year">2016</p>
                    <p class="movie-description">A musical romance in the heart of Los Angeles.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket3" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                        <asp:Button ID="ViewDetails3" runat="server" Text="Details" CssClass="btn btn-small btn-outline" OnClick="ViewDetails_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 4 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie1.jpg" alt="Thriller Movie" />
                    <div class="movie-overlay">
                        <div class="movie-rating">⭐ 8.2</div>
                        <div class="movie-genre">Thriller</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>Inception</h3>
                    <p class="movie-year">2010</p>
                    <p class="movie-description">A mind-bending journey through dreams and reality.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket4" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                        <asp:Button ID="ViewDetails4" runat="server" Text="Details" CssClass="btn btn-small btn-outline" OnClick="ViewDetails_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Upcoming Releases Section -->
    <div class="upcoming-section">
        <div class="section-header">
            <h2>Coming Soon</h2>
            <p>Get ready for these exciting new releases</p>
        </div>
        
        <div class="upcoming-grid">
            <!-- Upcoming Movie 1 -->
            <div class="upcoming-card">
                <div class="upcoming-poster">
                    <img src="/Image/movie1.jpg" alt="Sci-Fi Movie" />
                    <div class="release-date">Dec 15</div>
                </div>
                <div class="upcoming-info">
                    <h4>Dune: Part Two</h4>
                    <p>Sci-Fi • 2h 45m</p>
                    <div class="upcoming-actions">
                        <asp:Button ID="NotifyMe1" runat="server" Text="Notify Me" CssClass="btn btn-small btn-outline" OnClick="NotifyMe_Click" />
                    </div>
                </div>
            </div>

            <!-- Upcoming Movie 2 -->
            <div class="upcoming-card">
                <div class="upcoming-poster">
                    <img src="/Image/movie1.jpg" alt="Adventure Movie" />
                    <div class="release-date">Dec 22</div>
                </div>
                <div class="upcoming-info">
                    <h4>Indiana Jones 5</h4>
                    <p>Adventure • 2h 30m</p>
                    <div class="upcoming-actions">
                        <asp:Button ID="NotifyMe2" runat="server" Text="Notify Me" CssClass="btn btn-small btn-outline" OnClick="NotifyMe_Click" />
                    </div>
                </div>
            </div>

            <!-- Upcoming Movie 3 -->
            <div class="upcoming-card">
                <div class="upcoming-poster">
                    <img src="/Image/movie1.jpg" alt="Animation Movie" />
                    <div class="release-date">Jan 5</div>
                </div>
                <div class="upcoming-info">
                    <h4>Spider-Man: Across the Spider-Verse</h4>
                    <p>Animation • 2h 15m</p>
                    <div class="upcoming-actions">
                        <asp:Button ID="NotifyMe3" runat="server" Text="Notify Me" CssClass="btn btn-small btn-outline" OnClick="NotifyMe_Click" />
                    </div>
                </div>
            </div>

            <!-- Upcoming Movie 4 -->
            <div class="upcoming-card">
                <div class="upcoming-poster">
                    <img src="/Image/movie1.jpg" alt="Horror Movie" />
                    <div class="release-date">Jan 12</div>
                </div>
                <div class="upcoming-info">
                    <h4>The Conjuring 4</h4>
                    <p>Horror • 1h 55m</p>
                    <div class="upcoming-actions">
                        <asp:Button ID="NotifyMe4" runat="server" Text="Notify Me" CssClass="btn btn-small btn-outline" OnClick="NotifyMe_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Community Section -->
    <div class="community-section">
        <div class="section-header">
            <h2>Join Our Community</h2>
            <p>Connect with fellow movie enthusiasts</p>
        </div>
        
        <div class="community-grid">
            <div class="community-card">
                <div class="community-icon">💬</div>
                <h3>Forum Discussions</h3>
                <p>Share your thoughts on the latest movies and discover hidden gems recommended by our community.</p>
                <asp:Button ID="JoinForumBtn2" runat="server" Text="Join Forum" CssClass="btn btn-outline" OnClick="JoinForumBtn_Click" />
            </div>
            
            <div class="community-card">
                <div class="community-icon">📝</div>
                <h3>Post History</h3>
                <p>Track your forum activity and manage all your posts, comments, and contributions in one place.</p>
                <asp:Button ID="ViewHistoryBtn" runat="server" Text="View History" CssClass="btn btn-outline" OnClick="ViewHistoryBtn_Click" />
            </div>
            
            <div class="community-card">
                <div class="community-icon">🎯</div>
                <h3>Movie Reviews</h3>
                <p>Read and write detailed reviews, rate movies, and help others discover their next favorite film.</p>
                <asp:Button ID="WriteReviewBtn" runat="server" Text="Write Review" CssClass="btn btn-outline" OnClick="WriteReviewBtn_Click" />
            </div>
        </div>
    </div>

    <!-- Quick Stats Section -->
    <div class="stats-section">
        <div class="stat-card">
            <div class="stat-number">500+</div>
            <div class="stat-label">Movies Available</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">50K+</div>
            <div class="stat-label">Active Users</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">10K+</div>
            <div class="stat-label">Forum Posts</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">100+</div>
            <div class="stat-label">Cinemas</div>
        </div>
    </div>



    <script src="Scripts/Home.js"></script>
</asp:Content> 
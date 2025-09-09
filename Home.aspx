<%@ Page Title="Home" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="MovieTicketingSystem.Home" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="Styles/Home.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Movie Slider Section - Replacing Hero -->
    <div class="movie-slider-section">
        <div class="fnc-slider cinema-slider">
            <div class="fnc-slider__slides">
                <!-- Slide 1 - Avengers -->
                <div class="fnc-slide m--blend-red m--active-slide">
                    <div class="fnc-slide__inner">
                        <div class="fnc-slide__mask">
                            <div class="fnc-slide__mask-inner"></div>
                        </div>
                        <div class="fnc-slide__content">
                            <h2 class="fnc-slide__heading">
                                <div class="fnc-slide__heading-line">
                                    <span>Captain</span>
                                </div>
                                <div class="fnc-slide__heading-line">
                                    <span>America</span>
                                </div>
                            </h2>
                            <button type="button" class="fnc-slide__action-btn" style="font-size:30px; color:red;">
                                Book Now
                                <span data-text="Book Now">Book Now</span>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Slide 2 - Inception -->
                <div class="fnc-slide m--blend-dark">
                    <div class="fnc-slide__inner">
                        <div class="fnc-slide__mask">
                            <div class="fnc-slide__mask-inner"></div>
                        </div>
                        <div class="fnc-slide__content">
                            <h2 class="fnc-slide__heading">
                                <div class="fnc-slide__heading-line">
                                    <span>Iron</span>
                                </div>
                                <div class="fnc-slide__heading-line">
                                    <span>Man</span>
                                </div>
                            </h2>
                            <button type="button" class="fnc-slide__action-btn" style="font-size:30px; color:red">
                                Book Now
                                <span data-text="Book Now">Book Now</span>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Slide 3 - The Matrix -->
                <div class="fnc-slide m--blend-green">
                    <div class="fnc-slide__inner">
                        <div class="fnc-slide__mask">
                            <div class="fnc-slide__mask-inner"></div>
                        </div>
                        <div class="fnc-slide__content">
                            <h2 class="fnc-slide__heading">
                                <div class="fnc-slide__heading-line">
                                    <span>Thor:</span>
                                </div>
                                <div class="fnc-slide__heading-line">
                                    <span>The Dark World</span>
                                </div>
                            </h2>
                            <button type="button" class="fnc-slide__action-btn" style="font-size:30px;color:red;">
                                Book Now
                                <span data-text="Book Now">Book Now</span>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Slide 4 - Interstellar -->
                <div class="fnc-slide m--blend-blue">
                    <div class="fnc-slide__inner">
                        <div class="fnc-slide__mask">
                            <div class="fnc-slide__mask-inner"></div>
                        </div>
                        <div class="fnc-slide__content">
                            <h2 class="fnc-slide__heading">
                                <div class="fnc-slide__heading-line">
                                    <span>Black</span>
                                </div>
                                <div class="fnc-slide__heading-line">
                                    <span>Widow</span>
                                </div>
                            </h2>
                            <button type="button" class="fnc-slide__action-btn" style="font-size:30px; color:red;">
                                Book Now
                                <span data-text="Book Now">Book Now</span>
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Navigation -->
            <nav class="fnc-nav">
                <div class="fnc-nav__bgs">
                    <div class="fnc-nav__bg m--navbg-red m--active-nav-bg"></div>
                    <div class="fnc-nav__bg m--navbg-dark"></div>
                    <div class="fnc-nav__bg m--navbg-green"></div>
                    <div class="fnc-nav__bg m--navbg-blue"></div>
                </div>
                <div class="fnc-nav__controls">
                    <button class="fnc-nav__control" data-slide="1">
                        Captain America
                        <span class="fnc-nav__control-progress"></span>
                    </button>
                    <button class="fnc-nav__control" data-slide="2">
                        Iron Man
                        <span class="fnc-nav__control-progress"></span>
                    </button>
                    <button class="fnc-nav__control" data-slide="3">
                        Thor
                        <span class="fnc-nav__control-progress"></span>
                    </button>
                    <button class="fnc-nav__control" data-slide="4">
                        Black Widow
                        <span class="fnc-nav__control-progress"></span>
                    </button>
                </div>
            </nav>
        </div>
    </div>

    <!-- Featured Movies Section -->
    <div class="featured-section section-wrapper">
        <div class="section-header">
            <h2>Featured Movies</h2>
            <p>Discover the latest blockbusters and hidden gems that are captivating audiences worldwide</p>
        </div>
        
        <div class="movies-grid">
            <!-- Movie 1 -->
            <div class="movie-card featured">
                <div class="movie-poster">
                    <img src="/Image/movie1.jpg" alt="Action Movie" />
                    <div class="movie-overlay">
                        <div class="movie-genre">Action</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>Avengers: Endgame</h3>
                    <p class="movie-year">2024</p>
                    <p class="movie-description">The epic conclusion to the Marvel Cinematic Universe saga brings together heroes from across the galaxy for the ultimate battle.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket1" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 2 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie2.jpg" alt="Drama Movie" />
                    <div class="movie-overlay">
                        <div class="movie-genre">Drama</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>The Shawshank Redemption</h3>
                    <p class="movie-year">1994</p>
                    <p class="movie-description">A timeless story of hope and friendship that continues to inspire generations of viewers.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket2" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 3 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie3.jpg" alt="Musical Movie" />
                    <div class="movie-overlay">
                        <div class="movie-genre">Musical</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>La La Land</h3>
                    <p class="movie-year">2016</p>
                    <p class="movie-description">A musical romance in the heart of Los Angeles that celebrates dreams and the magic of cinema.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket3" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                    </div>
                </div>
            </div>

            <!-- Movie 4 -->
            <div class="movie-card">
                <div class="movie-poster">
                    <img src="/Image/movie4.jpg" alt="Thriller Movie" />
                    <div class="movie-overlay">
                        <div class="movie-genre">Thriller</div>
                    </div>
                </div>
                <div class="movie-info">
                    <h3>Inception</h3>
                    <p class="movie-year">2010</p>
                    <p class="movie-description">A mind-bending journey through dreams and reality that challenges everything you think you know.</p>
                    <div class="movie-actions">
                        <asp:Button ID="BookTicket4" runat="server" Text="Book Ticket" CssClass="btn btn-small btn-primary" OnClick="BookTicket_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Upcoming Releases Section -->
    <div class="upcoming-section section-wrapper">
        <div class="section-header">
            <h2>Coming Soon</h2>
            <p>Get ready for these exciting new releases that will redefine cinematic experiences</p>
        </div>
        
        <div class="upcoming-grid">
            <!-- Upcoming Movie 1 -->
            <div class="upcoming-card">
                <div class="upcoming-poster">
                    <img src="/Image/movie5.jpg" alt="Sci-Fi Movie" />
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
                    <img src="/Image/movie6.jpg" alt="Adventure Movie" />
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
                    <img src="/Image/movie7.jpg" alt="Animation Movie" />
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
                    <img src="/Image/movie8.jpg" alt="Horror Movie" />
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
    <div class="community-section section-wrapper">
        <div class="section-header">
            <h2>Join Our Community</h2>
            <p>Connect with fellow movie enthusiasts and share your passion for cinema</p>
        </div>
        
        <div class="community-grid">
            <div class="community-card">
                <div class="community-icon"><i class="fas fa-comments"></i></div>
                <h3>Forum Discussions</h3>
                <p>Share your thoughts on the latest movies and discover hidden gems recommended by our passionate community of film lovers.</p>
                <asp:Button ID="JoinForumBtn2" runat="server" Text="Join Forum" CssClass="btn btn-outline" OnClick="JoinForumBtn_Click" />
            </div>
            
            <div class="community-card">
                <div class="community-icon"><i class="fas fa-history"></i></div>
                <h3>Post History</h3>
                <p>Track your forum activity and manage all your posts, comments, and contributions in one centralized location.</p>
                <asp:Button ID="ViewHistoryBtn" runat="server" Text="View History" CssClass="btn btn-outline" OnClick="ViewHistoryBtn_Click" />
            </div>
            
            <div class="community-card">
                <div class="community-icon"><i class="fas fa-star"></i></div>
                <h3>Movie Reviews</h3>
                <p>Read and write detailed reviews, rate movies, and help others discover their next favorite cinematic experience.</p>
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
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;

namespace MovieTicketingSystem
{
    public partial class PostHistory : System.Web.UI.Page
    {
        private List<UserPost> userPosts;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                InitializeUserPosts();
            }
        }

        private void InitializeUserPosts()
        {
            userPosts = new List<UserPost>
            {
                new UserPost
                {
                    ID = 1,
                    Title = "Best Action Movies of 2024",
                    Content = "What are your favorite action movies this year? I loved the new Marvel movie! The special effects were absolutely incredible and the storyline was engaging from start to finish.",
                    Status = "published",
                    CreatedDate = DateTime.Now.AddDays(-2),
                    LikeCount = 24,
                    CommentCount = 8,
                    ViewCount = 156,
                    Hashtags = new List<string> { "action", "marvel" }
                },
                new UserPost
                {
                    ID = 2,
                    Title = "Cinema Experience Tips",
                    Content = "Share your tips for the best movie theater experience. I always bring my own snacks and arrive early for the best seats. What are your go-to strategies?",
                    Status = "published",
                    CreatedDate = DateTime.Now.AddDays(-7),
                    LikeCount = 12,
                    CommentCount = 5,
                    ViewCount = 89,
                    Hashtags = new List<string> { "cinema", "tips" }
                },
                new UserPost
                {
                    ID = 3,
                    Title = "Classic Movies That Still Hold Up",
                    Content = "Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged. The storytelling and cinematography are timeless.",
                    Status = "draft",
                    CreatedDate = DateTime.Now.AddDays(-3),
                    LikeCount = 0,
                    CommentCount = 0,
                    ViewCount = 0,
                    Hashtags = new List<string> { "classic", "cinema" }
                },
                new UserPost
                {
                    ID = 4,
                    Title = "Movie Soundtrack Recommendations",
                    Content = "What are some of your favorite movie soundtracks? I'm always looking for new music to add to my playlist. The right soundtrack can make or break a film.",
                    Status = "published",
                    CreatedDate = DateTime.Now.AddDays(-14),
                    LikeCount = 18,
                    CommentCount = 6,
                    ViewCount = 124,
                    Hashtags = new List<string> { "soundtrack", "music" }
                },
                new UserPost
                {
                    ID = 5,
                    Title = "Indie Film Discoveries",
                    Content = "Recently discovered some amazing indie films that deserve more attention. Here are my top recommendations for hidden gems that flew under the radar.",
                    Status = "archived",
                    CreatedDate = DateTime.Now.AddDays(-30),
                    LikeCount = 31,
                    CommentCount = 12,
                    ViewCount = 203,
                    Hashtags = new List<string> { "indie", "discovery" }
                }
            };
        }

        #region Search and Filter Functionality
        protected void SearchButton_Click(object sender, EventArgs e)
        {
            string searchTerm = SearchTextBox.Text.Trim().ToLower();
            string status = FilterStatus.SelectedValue;
            string sortBy = FilterSort.SelectedValue;
            
            var filteredPosts = ApplySearchAndFilter(searchTerm, status, sortBy);
            // In a real application, you would update the UI here
        }

        protected void FilterButton_Click(object sender, EventArgs e)
        {
            string searchTerm = SearchTextBox.Text.Trim().ToLower();
            string status = FilterStatus.SelectedValue;
            string sortBy = FilterSort.SelectedValue;
            
            var filteredPosts = ApplySearchAndFilter(searchTerm, status, sortBy);
            // In a real application, you would update the UI here
        }

        protected void ClearFilterButton_Click(object sender, EventArgs e)
        {
            // Reset filter controls
            FilterStatus.SelectedIndex = 0;
            FilterSort.SelectedIndex = 0;
            SearchTextBox.Text = "";
            
            // Display all posts
            // In a real application, you would update the UI here
        }

        private List<UserPost> ApplySearchAndFilter(string searchTerm, string status, string sortBy)
        {
            var posts = userPosts;

            // Apply search filter
            if (!string.IsNullOrEmpty(searchTerm))
            {
                posts = posts.Where(post =>
                    post.Title.ToLower().Contains(searchTerm) ||
                    post.Content.ToLower().Contains(searchTerm) ||
                    post.Hashtags.Any(tag => tag.ToLower().Contains(searchTerm))
                ).ToList();
            }

            // Apply status filter
            if (!string.IsNullOrEmpty(status))
            {
                posts = posts.Where(post => post.Status.ToLower() == status.ToLower()).ToList();
            }

            // Apply sorting
            switch (sortBy)
            {
                case "popular":
                    posts = posts.OrderByDescending(p => p.LikeCount).ThenByDescending(p => p.CreatedDate).ToList();
                    break;
                case "comments":
                    posts = posts.OrderByDescending(p => p.CommentCount).ThenByDescending(p => p.CreatedDate).ToList();
                    break;
                case "oldest":
                    posts = posts.OrderBy(p => p.CreatedDate).ToList();
                    break;
                case "recent":
                default:
                    posts = posts.OrderByDescending(p => p.CreatedDate).ToList();
                    break;
            }

            return posts;
        }
        #endregion
    }

    public class UserPost
    {
        public int ID { get; set; }
        public string Title { get; set; }
        public string Content { get; set; }
        public string Status { get; set; }
        public DateTime CreatedDate { get; set; }
        public int LikeCount { get; set; }
        public int CommentCount { get; set; }
        public int ViewCount { get; set; }
        public List<string> Hashtags { get; set; }
    }
} 
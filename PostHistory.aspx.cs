using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class PostHistory : System.Web.UI.Page
    {
        private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\MovieTicketingDB.mdf;Integrated Security=True";
        private List<UserPost> userPosts;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (!SessionManager.IsLoggedIn)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUserPostsFromDatabase();
            }
        }

        private void LoadUserPostsFromDatabase()
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0)
                {
                    Response.Redirect("~/Login.aspx");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT p.PostID, p.Title, p.Content, p.ImagePath, p.CreatedDate,
                               (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) as LikeCount,
                               (SELECT COUNT(*) FROM ForumComments WHERE PostID = p.PostID AND IsDeleted = 0) as CommentCount
                        FROM ForumPosts p
                        WHERE p.AuthorID = @AuthorID
                        ORDER BY p.CreatedDate DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    userPosts = new List<UserPost>();
                    foreach (DataRow row in dt.Rows)
                    {
                        var post = new UserPost
                        {
                            ID = Convert.ToInt32(row["PostID"]),
                            Title = row["Title"].ToString(),
                            Content = row["Content"].ToString(),
                            Status = "published", // All posts in database are published
                            CreatedDate = Convert.ToDateTime(row["CreatedDate"]),
                            LikeCount = Convert.ToInt32(row["LikeCount"]),
                            CommentCount = Convert.ToInt32(row["CommentCount"]),
                            ViewCount = 0, // Not tracked in current schema
                            Hashtags = GetPostHashtags(Convert.ToInt32(row["PostID"]))
                        };
                        userPosts.Add(post);
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading user posts: {ex.Message}");
                userPosts = new List<UserPost>();
            }
        }

        private List<string> GetPostHashtags(int postID)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT h.Hashtag
                        FROM Hashtags h
                        INNER JOIN PostHashtags ph ON h.HashtagID = ph.HashtagID
                        WHERE ph.PostID = @PostID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    List<string> hashtags = new List<string>();
                    foreach (DataRow row in dt.Rows)
                    {
                        hashtags.Add(row["Hashtag"].ToString());
                    }
                    return hashtags;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error getting post hashtags: {ex.Message}");
                return new List<string>();
            }
        }

        private int GetCurrentUserID()
        {
            if (!string.IsNullOrEmpty(SessionManager.UserID))
            {
                return Convert.ToInt32(SessionManager.UserID);
            }
            return 0;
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
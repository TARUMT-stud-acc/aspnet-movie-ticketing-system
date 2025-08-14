using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class Forum : System.Web.UI.Page
    {
        private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\CinemaHub.mdf;Integrated Security=True";

        // Hardcoded posts data
        private List<ForumPost> hardcodedPosts;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                InitializeHardcodedPosts();
                DisplayPosts(hardcodedPosts);
            }
        }

        private void InitializeHardcodedPosts()
        {
            hardcodedPosts = new List<ForumPost>
            {
                new ForumPost
                {
                    ID = 1,
                    Title = "Best Action Movies of 2024",
                    Content = "What are your favorite action movies this year? I loved the new Marvel movie!",
                    AuthorName = "MovieFan",
                    AuthorInitials = "MF",
                    CreatedDate = DateTime.Now.AddHours(-2),
                    LikeCount = 8,
                    CommentCount = 3,
                    Hashtags = new List<string> { "action", "marvel" },
                    ImagePath = "/Image/sample-action.jpg",
                    Comments = new List<ForumComment>
                    {
                        new ForumComment { AuthorName = "CinemaLover", Content = "I agree! The special effects were amazing.", CreatedDate = DateTime.Now.AddHours(-1) },
                        new ForumComment { AuthorName = "FilmCritic", Content = "Have you seen the latest DC movie? It was also great!", CreatedDate = DateTime.Now.AddMinutes(-30) }
                    }
                },
                new ForumPost
                {
                    ID = 2,
                    Title = "Cinema Experience Tips",
                    Content = "Share your tips for the best movie theater experience. I always bring my own snacks!",
                    AuthorName = "CinemaLover",
                    AuthorInitials = "CL",
                    CreatedDate = DateTime.Now.AddHours(-4),
                    LikeCount = 3,
                    CommentCount = 1,
                    Hashtags = new List<string> { "cinema", "tips" },
                    Comments = new List<ForumComment>
                    {
                        new ForumComment { AuthorName = "MovieFan", Content = "Great tips! I also recommend arriving early for the best seats.", CreatedDate = DateTime.Now.AddHours(-2) }
                    }
                },
                new ForumPost
                {
                    ID = 3,
                    Title = "Classic Movies That Still Hold Up",
                    Content = "Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged.",
                    AuthorName = "FilmCritic",
                    AuthorInitials = "FC",
                    CreatedDate = DateTime.Now.AddHours(-6),
                    LikeCount = 12,
                    CommentCount = 5,
                    Hashtags = new List<string> { "classic", "cinema" },
                    Comments = new List<ForumComment>
                    {
                        new ForumComment { AuthorName = "MovieFan", Content = "Citizen Kane is still amazing!", CreatedDate = DateTime.Now.AddHours(-5) },
                        new ForumComment { AuthorName = "CinemaLover", Content = "The Godfather trilogy never gets old.", CreatedDate = DateTime.Now.AddHours(-4) }
                    }
                }
            };
        }

        private void DisplayPosts(List<ForumPost> posts)
        {
            // Since we're using hardcoded posts in the ASPX, we'll store the filtered results
            // in ViewState for the JavaScript to access, or we can use a different approach
            // For now, we'll just ensure the page refreshes to show the filtered results
            // The actual filtering will be handled by JavaScript for better UX
        }

        private List<ForumPost> GetCurrentPosts()
        {
            return hardcodedPosts ?? new List<ForumPost>();
        }

        #region Navigation
        protected void CreateDiscussionButton_Click(object sender, EventArgs e)
        {
            // Navigate to CreatePost.aspx
            Response.Redirect("~/CreatePost.aspx");
        }

        #endregion

        #region Search and Filter Functionality
        protected void SearchButton_Click(object sender, EventArgs e)
        {
            // This method is now handled by client-side JavaScript for better UX
            // The actual filtering is done in the browser to avoid page postbacks
        }

        protected void FilterButton_Click(object sender, EventArgs e)
        {
            // This method is now handled by client-side JavaScript for better UX
            // The actual filtering is done in the browser to avoid page postbacks
        }

        protected void ClearFilterButton_Click(object sender, EventArgs e)
        {
            // This method is now handled by client-side JavaScript for better UX
            // The actual clearing is done in the browser to avoid page postbacks
        }

        // Handle hashtag clicks
        protected void HashtagClick(object sender, EventArgs e)
        {
            string hashtag = ((System.Web.UI.WebControls.LinkButton)sender).CommandArgument;
            FilterCategory.SelectedValue = hashtag;
            FilterButton_Click(sender, e);
        }

        // Handle comment submission
        protected void CommentSubmit_Click(object sender, EventArgs e)
        {
            // This would be handled by JavaScript for better UX
            // The actual comment submission is handled client-side
        }

        // Handle comment likes
        protected void CommentLike_Click(object sender, EventArgs e)
        {
            // This would be handled by JavaScript for better UX
            // The actual like functionality is handled client-side
        }

        private List<ForumPost> ApplySearchAndFilter(string searchTerm, string category, string sortBy)
        {
            var posts = hardcodedPosts;

            // Apply search filter
            if (!string.IsNullOrEmpty(searchTerm))
            {
                posts = posts.Where(post =>
                    post.Title.ToLower().Contains(searchTerm) ||
                    post.Content.ToLower().Contains(searchTerm) ||
                    post.AuthorName.ToLower().Contains(searchTerm) ||
                    post.Hashtags.Any(tag => tag.ToLower().Contains(searchTerm))
                ).ToList();
            }

            // Apply category filter
            if (!string.IsNullOrEmpty(category))
            {
                posts = posts.Where(post => 
                    post.Hashtags.Any(tag => tag.ToLower() == category.ToLower())
                ).ToList();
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
                case "recent":
                default:
                    posts = posts.OrderByDescending(p => p.CreatedDate).ToList();
                    break;
            }

            return posts;
        }

        private List<ForumPost> SearchPosts(string searchTerm)
        {
            if (string.IsNullOrEmpty(searchTerm))
                return hardcodedPosts;

            return hardcodedPosts.Where(post =>
                post.Title.ToLower().Contains(searchTerm) ||
                post.Content.ToLower().Contains(searchTerm) ||
                post.AuthorName.ToLower().Contains(searchTerm) ||
                post.Hashtags.Any(tag => tag.ToLower().Contains(searchTerm))
            ).ToList();
        }

        private List<ForumPost> FilterAndSortPosts(string category, string sortBy)
        {
            var posts = hardcodedPosts;

            // Apply category filter
            if (!string.IsNullOrEmpty(category))
            {
                posts = posts.Where(post => 
                    post.Hashtags.Any(tag => tag.ToLower() == category.ToLower())
                ).ToList();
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
                case "recent":
                default:
                    posts = posts.OrderByDescending(p => p.CreatedDate).ToList();
                    break;
            }

            return posts;
        }
        #endregion

        #region Data Classes
        public class ForumPost
        {
            public int ID { get; set; }
            public string Title { get; set; }
            public string Content { get; set; }
            public string AuthorName { get; set; }
            public string AuthorInitials { get; set; }
            public DateTime CreatedDate { get; set; }
            public int LikeCount { get; set; }
            public int CommentCount { get; set; }
            public List<string> Hashtags { get; set; }
            public string ImagePath { get; set; }
            public List<ForumComment> Comments { get; set; }
        }

        public class ForumComment
        {
            public string AuthorName { get; set; }
            public string Content { get; set; }
            public DateTime CreatedDate { get; set; }
        }
        #endregion

        #region Hashtag Management
        private void LoadHashtags()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT h.Hashtag, COUNT(ph.PostID) as PostCount
                        FROM Hashtags h
                        LEFT JOIN PostHashtags ph ON h.HashtagID = ph.HashtagID
                        GROUP BY h.Hashtag
                        ORDER BY PostCount DESC, h.Hashtag ASC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    // HashtagRepeater.DataSource = dt;
                    // HashtagRepeater.DataBind();
                }
            }
            catch (Exception ex)
            {
                // Log error
                System.Diagnostics.Debug.WriteLine($"Error loading hashtags: {ex.Message}");
            }
        }

        protected void HashtagRepeater_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "FilterByHashtag")
            {
                string hashtag = e.CommandArgument.ToString();
                LoadPostsByHashtag(hashtag);
            }
        }
        #endregion

        #region Post Management
        private void LoadPosts(string searchTerm = "", string hashtagFilter = "")
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT p.PostID, p.Title, p.Content, p.ImagePath, p.CreatedDate,
                               u.UserName as AuthorName, u.UserID as AuthorID,
                               (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) as LikeCount,
                               (SELECT COUNT(*) FROM Comments WHERE PostID = p.PostID) as CommentCount
                        FROM Posts p
                        INNER JOIN Users u ON p.AuthorID = u.UserID
                        WHERE 1=1";

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        query += " AND (p.Title LIKE @SearchTerm OR p.Content LIKE @SearchTerm)";
                    }

                    if (!string.IsNullOrEmpty(hashtagFilter))
                    {
                        query += @" AND p.PostID IN (
                            SELECT ph.PostID 
                            FROM PostHashtags ph 
                            INNER JOIN Hashtags h ON ph.HashtagID = h.HashtagID 
                            WHERE h.Hashtag = @HashtagFilter)";
                    }

                    query += " ORDER BY p.CreatedDate DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        cmd.Parameters.AddWithValue("@SearchTerm", "%" + searchTerm + "%");
                    }

                    if (!string.IsNullOrEmpty(hashtagFilter))
                    {
                        cmd.Parameters.AddWithValue("@HashtagFilter", hashtagFilter);
                    }

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    // PostsRepeater.DataSource = dt;
                    // PostsRepeater.DataBind();

                    // NoPostsPanel.Visible = dt.Rows.Count == 0;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading posts: {ex.Message}");
            }
        }

        private void LoadPostsByHashtag(string hashtag)
        {
            LoadPosts("", hashtag);
        }

        // protected void SubmitPostButton_Click(object sender, EventArgs e)
        // {
        //     if (string.IsNullOrEmpty(PostTitleTextBox.Text.Trim()) ||
        //         string.IsNullOrEmpty(PostContentTextBox.Text.Trim()))
        //     {
        //         // Show error message
        //         return;
        //     }

        //     try
        //     {
        //         int currentUserID = GetCurrentUserID();
        //         if (currentUserID == 0)
        //         {
        //             Response.Redirect("Login.aspx");
        //             return;
        //         }

        //         using (SqlConnection conn = new SqlConnection(connectionString))
        //         {
        //             conn.Open();

        //             // Insert post
        //             string insertPostQuery = @"
        //                 INSERT INTO Posts (Title, Content, ImagePath, AuthorID, CreatedDate)
        //                 VALUES (@Title, @Content, @ImagePath, @AuthorID, @CreatedDate);
        //                 SELECT SCOPE_IDENTITY();";

        //             SqlCommand cmd = new SqlCommand(insertPostQuery, conn);
        //             cmd.Parameters.AddWithValue("@Title", PostTitleTextBox.Text.Trim());
        //             cmd.Parameters.AddWithValue("@Content", PostContentTextBox.Text.Trim());
        //             cmd.Parameters.AddWithValue("@AuthorID", currentUserID);
        //             cmd.Parameters.AddWithValue("@CreatedDate", DateTime.Now);

        //             // Handle image upload
        //             string imagePath = "";
        //             if (ImageFileUpload.HasFile)
        //             {
        //                 imagePath = SaveImage(ImageFileUpload.PostedFile);
        //             }
        //             cmd.Parameters.AddWithValue("@ImagePath", imagePath);

        //             int postID = Convert.ToInt32(cmd.ExecuteScalar());

        //             // Process hashtags
        //             ProcessHashtags(postID, HashtagsTextBox.Text.Trim());

        //             // Clear form
        //             PostTitleTextBox.Text = "";
        //             PostContentTextBox.Text = "";
        //             HashtagsTextBox.Text = "";

        //             // Reload posts and hashtags
        //             LoadPosts();
        //             LoadHashtags();
        //         }
        //     }
        //     catch (Exception ex)
        //     {
        //         System.Diagnostics.Debug.WriteLine($"Error creating post: {ex.Message}");
        //     }
        // }

        private string SaveImage(HttpPostedFile file)
        {
            try
            {
                string fileName = Guid.NewGuid().ToString() + Path.GetExtension(file.FileName);
                string uploadPath = Server.MapPath("~/Uploads/Forum/");

                if (!Directory.Exists(uploadPath))
                {
                    Directory.CreateDirectory(uploadPath);
                }

                string filePath = Path.Combine(uploadPath, fileName);
                file.SaveAs(filePath);

                return "~/Uploads/Forum/" + fileName;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error saving image: {ex.Message}");
                return "";
            }
        }

        private void ProcessHashtags(int postID, string hashtagsText)
        {
            if (string.IsNullOrEmpty(hashtagsText))
                return;

            string[] hashtags = hashtagsText.Split(new char[] { ' ', ',', '#' }, StringSplitOptions.RemoveEmptyEntries)
                                          .Where(h => h.StartsWith("#") || !h.StartsWith("#"))
                                          .Select(h => h.StartsWith("#") ? h.Substring(1) : h)
                                          .ToArray();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                foreach (string hashtag in hashtags)
                {
                    string cleanHashtag = hashtag.Trim().ToLower();
                    if (string.IsNullOrEmpty(cleanHashtag))
                        continue;

                    // Insert hashtag if it doesn't exist
                    string insertHashtagQuery = @"
                        IF NOT EXISTS (SELECT 1 FROM Hashtags WHERE Hashtag = @Hashtag)
                            INSERT INTO Hashtags (Hashtag) VALUES (@Hashtag);
                        SELECT HashtagID FROM Hashtags WHERE Hashtag = @Hashtag;";

                    SqlCommand cmd = new SqlCommand(insertHashtagQuery, conn);
                    cmd.Parameters.AddWithValue("@Hashtag", cleanHashtag);
                    int hashtagID = Convert.ToInt32(cmd.ExecuteScalar());

                    // Link hashtag to post
                    string linkHashtagQuery = @"
                        IF NOT EXISTS (SELECT 1 FROM PostHashtags WHERE PostID = @PostID AND HashtagID = @HashtagID)
                            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@PostID, @HashtagID);";

                    cmd = new SqlCommand(linkHashtagQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@HashtagID", hashtagID);
                    cmd.ExecuteNonQuery();
                }
            }
        }

        protected void PostsRepeater_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int postID = Convert.ToInt32(e.CommandArgument);

            switch (e.CommandName)
            {
                case "ToggleLike":
                    TogglePostLike(postID);
                    break;
                case "ToggleComments":
                    ToggleCommentsPanel(e.Item);
                    break;
                case "AddComment":
                    AddComment(postID, e.Item);
                    break;
                case "EditPost":
                    EditPost(postID);
                    break;
                case "DeletePost":
                    DeletePost(postID);
                    break;
                case "AgreeComment":
                    AgreeComment(Convert.ToInt32(e.CommandArgument));
                    break;
                case "DisagreeComment":
                    DisagreeComment(Convert.ToInt32(e.CommandArgument));
                    break;
                case "ReplyComment":
                    ReplyComment(Convert.ToInt32(e.CommandArgument), e.Item);
                    break;
            }
        }

        private void TogglePostLike(int postID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check if user already liked the post
                    string checkQuery = "SELECT COUNT(*) FROM PostLikes WHERE PostID = @PostID AND UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(checkQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@UserID", currentUserID);

                    int existingLikes = Convert.ToInt32(cmd.ExecuteScalar());

                    if (existingLikes > 0)
                    {
                        // Remove like
                        string deleteQuery = "DELETE FROM PostLikes WHERE PostID = @PostID AND UserID = @UserID";
                        cmd = new SqlCommand(deleteQuery, conn);
                        cmd.Parameters.AddWithValue("@PostID", postID);
                        cmd.Parameters.AddWithValue("@UserID", currentUserID);
                        cmd.ExecuteNonQuery();
                    }
                    else
                    {
                        // Add like
                        string insertQuery = "INSERT INTO PostLikes (PostID, UserID, CreatedDate) VALUES (@PostID, @UserID, @CreatedDate)";
                        cmd = new SqlCommand(insertQuery, conn);
                        cmd.Parameters.AddWithValue("@PostID", postID);
                        cmd.Parameters.AddWithValue("@UserID", currentUserID);
                        cmd.Parameters.AddWithValue("@CreatedDate", DateTime.Now);
                        cmd.ExecuteNonQuery();
                    }
                }

                // Reload posts to update like counts
                LoadPosts();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error toggling like: {ex.Message}");
            }
        }

        private void ToggleCommentsPanel(RepeaterItem item)
        {
            Panel commentsPanel = (Panel)item.FindControl("CommentsPanel");
            commentsPanel.Visible = !commentsPanel.Visible;
        }

        private void AddComment(int postID, RepeaterItem item)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            TextBox commentTextBox = (TextBox)item.FindControl("CommentTextBox");
            string commentText = commentTextBox.Text.Trim();

            if (string.IsNullOrEmpty(commentText))
                return;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string insertQuery = @"
                        INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate)
                        VALUES (@PostID, @AuthorID, @Content, @CreatedDate)";

                    SqlCommand cmd = new SqlCommand(insertQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);
                    cmd.Parameters.AddWithValue("@Content", commentText);
                    cmd.Parameters.AddWithValue("@CreatedDate", DateTime.Now);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                // Clear comment text
                commentTextBox.Text = "";

                // Reload posts to update comment counts
                LoadPosts();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error adding comment: {ex.Message}");
            }
        }

        private void EditPost(int postID)
        {
            // Redirect to edit page or show edit form
            Response.Redirect($"EditPost.aspx?id={postID}");
        }

        private void DeletePost(int postID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check if user owns the post
                    string checkQuery = "SELECT AuthorID FROM Posts WHERE PostID = @PostID";
                    SqlCommand cmd = new SqlCommand(checkQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);

                    int authorID = Convert.ToInt32(cmd.ExecuteScalar());

                    if (authorID != currentUserID)
                        return;

                    // Delete post (cascade will handle related records)
                    string deleteQuery = "DELETE FROM Posts WHERE PostID = @PostID";
                    cmd = new SqlCommand(deleteQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.ExecuteNonQuery();
                }

                // Reload posts and hashtags
                LoadPosts();
                LoadHashtags();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error deleting post: {ex.Message}");
            }
        }

        private void AgreeComment(int commentID)
        {
            // Implementation for agreeing with comments
        }

        private void DisagreeComment(int commentID)
        {
            // Implementation for disagreeing with comments
        }

        private void ReplyComment(int commentID, RepeaterItem item)
        {
            // Implementation for replying to comments
        }
        #endregion

        #region Helper Methods
        private int GetCurrentUserID()
        {
            if (Session["UserID"] != null)
            {
                return Convert.ToInt32(Session["UserID"]);
            }
            return 0;
        }

        public string GetInitials(string name)
        {
            if (string.IsNullOrEmpty(name))
                return "U";

            string[] parts = name.Split(' ');
            if (parts.Length >= 2)
            {
                return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
            }
            return name[0].ToString().ToUpper();
        }

        public string FormatDate(object date)
        {
            if (date == null || date == DBNull.Value)
                return "";

            DateTime dt = Convert.ToDateTime(date);
            TimeSpan timeDiff = DateTime.Now - dt;

            if (timeDiff.TotalMinutes < 1)
                return "Just now";
            else if (timeDiff.TotalMinutes < 60)
                return $"{(int)timeDiff.TotalMinutes}m ago";
            else if (timeDiff.TotalHours < 24)
                return $"{(int)timeDiff.TotalHours}h ago";
            else if (timeDiff.TotalDays < 7)
                return $"{(int)timeDiff.TotalDays}d ago";
            else
                return dt.ToString("MMM dd, yyyy");
        }

        public bool CanEditPost(object authorID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return false;

            return Convert.ToInt32(authorID) == currentUserID;
        }

        public string GetLikeButtonText(object postID, object likeCount)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return $"👍 {likeCount}";

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM PostLikes WHERE PostID = @PostID AND UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@UserID", currentUserID);

                    conn.Open();
                    int userLiked = Convert.ToInt32(cmd.ExecuteScalar());

                    return userLiked > 0 ? $"❤️ {likeCount}" : $"👍 {likeCount}";
                }
            }
            catch
            {
                return $"👍 {likeCount}";
            }
        }

        public string GetLikeButtonClass(object postID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return "like-btn";

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM PostLikes WHERE PostID = @PostID AND UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@UserID", currentUserID);

                    conn.Open();
                    int userLiked = Convert.ToInt32(cmd.ExecuteScalar());

                    return userLiked > 0 ? "like-btn liked" : "like-btn";
                }
            }
            catch
            {
                return "like-btn";
            }
        }

        public DataTable GetPostHashtags(object postID)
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

                    return dt;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error getting post hashtags: {ex.Message}");
                return new DataTable();
            }
        }

        public DataTable GetPostComments(object postID)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT c.CommentID, c.Content, c.CreatedDate,
                               u.UserName as AuthorName
                        FROM Comments c
                        INNER JOIN Users u ON c.AuthorID = u.UserID
                        WHERE c.PostID = @PostID
                        ORDER BY c.CreatedDate ASC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    return dt;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error getting post comments: {ex.Message}");
                return new DataTable();
            }
        }
        #endregion
    }
}
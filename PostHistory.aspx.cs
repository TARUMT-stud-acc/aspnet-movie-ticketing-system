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
        private string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;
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
                LoadUserStatistics();
                BindPostsToUI();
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
                        FROM Posts p
                        WHERE p.AuthorID = @AuthorID
                        ORDER BY p.CreatedDate DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    userPosts = new List<UserPost>();
                    System.Diagnostics.Debug.WriteLine($"Found {dt.Rows.Count} posts for user {currentUserID}");
                    
                    foreach (DataRow row in dt.Rows)
                    {
                        var post = new UserPost
                        {
                            ID = Convert.ToInt32(row["PostID"]),
                            Title = row["Title"].ToString(),
                            Content = row["Content"].ToString(),
                            ImagePath = row["ImagePath"] != DBNull.Value ? row["ImagePath"].ToString() : "",
                            Status = "published", // All posts in database are published
                            CreatedDate = Convert.ToDateTime(row["CreatedDate"]),
                            LikeCount = Convert.ToInt32(row["LikeCount"]),
                            CommentCount = Convert.ToInt32(row["CommentCount"]),
                            ViewCount = 0, // Not tracked in current schema
                            Hashtags = GetPostHashtags(Convert.ToInt32(row["PostID"]))
                        };
                        userPosts.Add(post);
                        System.Diagnostics.Debug.WriteLine($"Added post: {post.Title}");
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

        private void LoadUserStatistics()
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0) return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT 
                            COUNT(p.PostID) as TotalPosts,
                            (SELECT ISNULL(SUM(pl_count), 0) FROM (
                                SELECT COUNT(*) as pl_count FROM PostLikes pl 
                                INNER JOIN Posts p2 ON pl.PostID = p2.PostID 
                                WHERE p2.AuthorID = @AuthorID
                            ) likes) as TotalLikes,
                            (SELECT ISNULL(SUM(fc_count), 0) FROM (
                                SELECT COUNT(*) as fc_count FROM ForumComments fc 
                                INNER JOIN Posts p3 ON fc.PostID = p3.PostID 
                                WHERE p3.AuthorID = @AuthorID AND fc.IsDeleted = 0
                            ) comments) as TotalComments,
                            COUNT(CASE WHEN p.CreatedDate >= DATEADD(day, -30, GETDATE()) THEN 1 END) as ActivePosts
                        FROM Posts p
                        WHERE p.AuthorID = @AuthorID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    
                    if (reader.Read())
                    {
                        int totalPostsCount = Convert.ToInt32(reader["TotalPosts"]);
                        int totalLikesCount = Convert.ToInt32(reader["TotalLikes"]);
                        int totalCommentsCount = Convert.ToInt32(reader["TotalComments"]);
                        int activePostsCount = Convert.ToInt32(reader["ActivePosts"]);
                        
                        System.Diagnostics.Debug.WriteLine($"Statistics - Posts: {totalPostsCount}, Likes: {totalLikesCount}, Comments: {totalCommentsCount}, Active: {activePostsCount}");
                        
                        // Update the stats display
                        UpdateStatsDisplay(totalPostsCount, totalLikesCount, totalCommentsCount, activePostsCount);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading user statistics: {ex.Message}");
            }
        }

        private void UpdateStatsDisplay(int totalPosts, int totalLikes, int totalComments, int activePosts)
        {
            // Update the stats section with real data using server controls
            this.totalPosts.InnerText = totalPosts.ToString();
            this.totalLikes.InnerText = totalLikes.ToString();
            this.totalComments.InnerText = totalComments.ToString();
            this.activePosts.InnerText = activePosts.ToString();
        }

        private void BindPostsToUI()
        {
            if (userPosts == null || userPosts.Count == 0)
            {
                // Show no posts message
                PostsRepeater.Visible = false;
                Page.ClientScript.RegisterStartupScript(this.GetType(), "ShowNoPosts", 
                    "showNoPostsMessage();", true);
                return;
            }

            // Bind data to repeater
            PostsRepeater.DataSource = userPosts;
            PostsRepeater.DataBind();
            PostsRepeater.Visible = true;
            
            // Debug: Log the number of posts
            System.Diagnostics.Debug.WriteLine($"Bound {userPosts.Count} posts to repeater");
        }

        public void RefreshData()
        {
            // Method to refresh data after operations
            LoadUserPostsFromDatabase();
            LoadUserStatistics();
            BindPostsToUI();
        }

        // Test method to verify database connection and user-specific posts
        public string TestDatabaseConnection()
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0)
                {
                    return "Error: User not logged in";
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    
                    // Test basic connection
                    string testQuery = "SELECT COUNT(*) as PostCount FROM Posts WHERE AuthorID = @AuthorID";
                    SqlCommand testCmd = new SqlCommand(testQuery, conn);
                    testCmd.Parameters.AddWithValue("@AuthorID", currentUserID);
                    
                    int postCount = Convert.ToInt32(testCmd.ExecuteScalar());
                    
                    // Test user info
                    string userQuery = "SELECT UserName, Email FROM Users WHERE UserID = @UserID";
                    SqlCommand userCmd = new SqlCommand(userQuery, conn);
                    userCmd.Parameters.AddWithValue("@UserID", currentUserID);
                    
                    SqlDataReader userReader = userCmd.ExecuteReader();
                    string userName = "Unknown";
                    string userEmail = "Unknown";
                    
                    if (userReader.Read())
                    {
                        userName = userReader["UserName"].ToString();
                        userEmail = userReader["Email"].ToString();
                    }
                    userReader.Close();
                    
                    // Test total posts in database
                    string totalPostsQuery = "SELECT COUNT(*) FROM Posts";
                    SqlCommand totalPostsCmd = new SqlCommand(totalPostsQuery, conn);
                    int totalPostsInDB = Convert.ToInt32(totalPostsCmd.ExecuteScalar());
                    
                    // Test all users
                    string allUsersQuery = "SELECT COUNT(*) FROM Users";
                    SqlCommand allUsersCmd = new SqlCommand(allUsersQuery, conn);
                    int totalUsers = Convert.ToInt32(allUsersCmd.ExecuteScalar());
                    
                    return $"Database connection successful! User: {userName} ({userEmail}), User Posts: {postCount}, Total Posts in DB: {totalPostsInDB}, Total Users: {totalUsers}";
                }
            }
            catch (Exception ex)
            {
                return $"Database connection failed: {ex.Message}";
            }
        }

        private string GeneratePostsHTML()
        {
            if (userPosts == null || userPosts.Count == 0)
                return "";

            System.Text.StringBuilder html = new System.Text.StringBuilder();

            foreach (var post in userPosts)
            {
                string statusClass = post.Status.ToLower();
                string timeAgo = GetTimeAgo(post.CreatedDate);
                string hashtagsHtml = string.Join("", post.Hashtags.Select(tag => $"<span class=\"hashtag\">#{tag}</span>"));

                html.Append($@"
                    <div class=""post-card"" data-post-id=""{post.ID}"" data-status=""{post.Status}"">
                        <div class=""post-header"">
                            <div class=""post-meta"">
                                <span class=""post-date"">{timeAgo}</span>
                                <span class=""post-status {statusClass}"">{post.Status}</span>
                            </div>
                            <div class=""post-actions"">
                                <button class=""action-btn edit-btn"" data-post-id=""{post.ID}"">Edit</button>
                                <button class=""action-btn delete-btn"" data-post-id=""{post.ID}"">Delete</button>
                            </div>
                        </div>
                        <div class=""post-content"">
                            <h4>{post.Title}</h4>
                            <p>{post.Content}</p>
                            <div class=""post-hashtags"">
                                {hashtagsHtml}
                            </div>
                        </div>
                        <div class=""post-stats"">
                            <div class=""stat-item"">
                                <span class=""stat-icon"">❤️</span>
                                <span class=""stat-value"">{post.LikeCount}</span>
                            </div>
                            <div class=""stat-item"">
                                <span class=""stat-icon"">💬</span>
                                <span class=""stat-value"">{post.CommentCount}</span>
                            </div>
                            <div class=""stat-item"">
                                <span class=""stat-icon"">👁️</span>
                                <span class=""stat-value"">{post.ViewCount}</span>
                            </div>
                        </div>
                    </div>");
            }

            return html.ToString();
        }

        private string GetTimeAgo(DateTime date)
        {
            TimeSpan timeSpan = DateTime.Now - date;
            
            if (timeSpan.TotalDays >= 1)
                return $"{(int)timeSpan.TotalDays} day{((int)timeSpan.TotalDays > 1 ? "s" : "")} ago";
            else if (timeSpan.TotalHours >= 1)
                return $"{(int)timeSpan.TotalHours} hour{((int)timeSpan.TotalHours > 1 ? "s" : "")} ago";
            else if (timeSpan.TotalMinutes >= 1)
                return $"{(int)timeSpan.TotalMinutes} minute{((int)timeSpan.TotalMinutes > 1 ? "s" : "")} ago";
            else
                return "Just now";
        }

        // Helper method for the ASPX template
        public string GetTimeAgo(object dateObj)
        {
            if (dateObj == null) return "Unknown";
            return GetTimeAgo(Convert.ToDateTime(dateObj));
        }

        // Helper method for the ASPX template
        public string GetHashtagsHTML(object hashtagsObj)
        {
            if (hashtagsObj == null) return "";
            
            List<string> hashtags = hashtagsObj as List<string>;
            if (hashtags == null || hashtags.Count == 0) return "";
            
            return string.Join("", hashtags.Select(tag => $"<span class=\"hashtag\">#{tag}</span>"));
        }

        // Helper method for the ASPX template
        public string GetImageHTML(object imagePathObj)
        {
            if (imagePathObj == null || string.IsNullOrEmpty(imagePathObj.ToString())) 
                return "";
            
            string imagePath = imagePathObj.ToString();
            if (string.IsNullOrEmpty(imagePath) || imagePath == "null") 
                return "";
            
            return $"<div class=\"post-image-container\"><img src=\"{imagePath}\" alt=\"Post image\" class=\"post-image-display\" /></div>";
        }

        #region Test and Debug Operations
        protected void TestConnectionButton_Click(object sender, EventArgs e)
        {
            string result = TestDatabaseConnection();
            Page.ClientScript.RegisterStartupScript(this.GetType(), "ShowTestResult", 
                $"alert('{result.Replace("'", "\\'")}');", true);
        }
        #endregion

        #region Post Management Operations
        [System.Web.Services.WebMethod]
        public static string UpdatePost(int postId, string title, string content, string hashtags, string status)
        {
            try
            {
                // Get current user ID from session
                if (!SessionManager.IsLoggedIn)
                {
                    return "{\"success\": false, \"message\": \"User not logged in\"}";
                }

                int currentUserID = Convert.ToInt32(SessionManager.UserID);
                if (currentUserID == 0)
                {
                    return "{\"success\": false, \"message\": \"Invalid user session\"}";
                }

                string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;
                
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        UPDATE Posts 
                        SET Title = @Title, Content = @Content, CreatedDate = GETDATE()
                        WHERE PostID = @PostID AND AuthorID = @AuthorID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postId);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);
                    cmd.Parameters.AddWithValue("@Title", title);
                    cmd.Parameters.AddWithValue("@Content", content);

                    conn.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    
                    if (rowsAffected > 0)
                    {
                        // Update hashtags
                        UpdatePostHashtagsStatic(postId, hashtags, connectionString);
                        return "{\"success\": true, \"message\": \"Post updated successfully\"}";
                    }
                    else
                    {
                        return "{\"success\": false, \"message\": \"Post not found or you don't have permission to edit it\"}";
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating post: {ex.Message}");
                return "{\"success\": false, \"message\": \"Error updating post: " + ex.Message + "\"}";
            }
        }

        [System.Web.Services.WebMethod]
        public static string DeletePost(int postId)
        {
            try
            {
                // Get current user ID from session
                if (!SessionManager.IsLoggedIn)
                {
                    return "{\"success\": false, \"message\": \"User not logged in\"}";
                }

                int currentUserID = Convert.ToInt32(SessionManager.UserID);
                if (currentUserID == 0)
                {
                    return "{\"success\": false, \"message\": \"Invalid user session\"}";
                }

                string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;
                
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First delete related data
                    string deleteCommentsQuery = "DELETE FROM ForumComments WHERE PostID = @PostID";
                    SqlCommand deleteCommentsCmd = new SqlCommand(deleteCommentsQuery, conn);
                    deleteCommentsCmd.Parameters.AddWithValue("@PostID", postId);

                    string deleteLikesQuery = "DELETE FROM PostLikes WHERE PostID = @PostID";
                    SqlCommand deleteLikesCmd = new SqlCommand(deleteLikesQuery, conn);
                    deleteLikesCmd.Parameters.AddWithValue("@PostID", postId);

                    string deleteHashtagsQuery = "DELETE FROM PostHashtags WHERE PostID = @PostID";
                    SqlCommand deleteHashtagsCmd = new SqlCommand(deleteHashtagsQuery, conn);
                    deleteHashtagsCmd.Parameters.AddWithValue("@PostID", postId);

                    string deletePostQuery = "DELETE FROM Posts WHERE PostID = @PostID AND AuthorID = @AuthorID";
                    SqlCommand deletePostCmd = new SqlCommand(deletePostQuery, conn);
                    deletePostCmd.Parameters.AddWithValue("@PostID", postId);
                    deletePostCmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            deleteCommentsCmd.Transaction = transaction;
                            deleteLikesCmd.Transaction = transaction;
                            deleteHashtagsCmd.Transaction = transaction;
                            deletePostCmd.Transaction = transaction;

                            deleteCommentsCmd.ExecuteNonQuery();
                            deleteLikesCmd.ExecuteNonQuery();
                            deleteHashtagsCmd.ExecuteNonQuery();
                            int rowsAffected = deletePostCmd.ExecuteNonQuery();

                            transaction.Commit();
                            
                            if (rowsAffected > 0)
                            {
                                return "{\"success\": true, \"message\": \"Post deleted successfully\"}";
                            }
                            else
                            {
                                return "{\"success\": false, \"message\": \"Post not found or you don't have permission to delete it\"}";
                            }
                        }
                        catch
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error deleting post: {ex.Message}");
                return "{\"success\": false, \"message\": \"Error deleting post: " + ex.Message + "\"}";
            }
        }

        private static void UpdatePostHashtagsStatic(int postId, string hashtags, string connectionString)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First delete existing hashtags for this post
                    string deleteQuery = "DELETE FROM PostHashtags WHERE PostID = @PostID";
                    SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                    deleteCmd.Parameters.AddWithValue("@PostID", postId);

                    conn.Open();
                    deleteCmd.ExecuteNonQuery();

                    // Add new hashtags
                    if (!string.IsNullOrEmpty(hashtags))
                    {
                        string[] tagArray = hashtags.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                        foreach (string tag in tagArray)
                        {
                            string cleanTag = tag.Trim().Replace("#", "");
                            if (!string.IsNullOrEmpty(cleanTag))
                            {
                                // Insert or get hashtag ID
                                string hashtagQuery = @"
                                    IF NOT EXISTS (SELECT 1 FROM Hashtags WHERE Hashtag = @Hashtag)
                                        INSERT INTO Hashtags (Hashtag) VALUES (@Hashtag);
                                    
                                    INSERT INTO PostHashtags (PostID, HashtagID)
                                    SELECT @PostID, HashtagID FROM Hashtags WHERE Hashtag = @Hashtag";

                                SqlCommand hashtagCmd = new SqlCommand(hashtagQuery, conn);
                                hashtagCmd.Parameters.AddWithValue("@PostID", postId);
                                hashtagCmd.Parameters.AddWithValue("@Hashtag", cleanTag);
                                hashtagCmd.ExecuteNonQuery();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating post hashtags: {ex.Message}");
            }
        }

        private bool UpdatePostInDatabase(int postId, string title, string content, string hashtags, string status)
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0) return false;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        UPDATE Posts 
                        SET Title = @Title, Content = @Content, CreatedDate = GETDATE()
                        WHERE PostID = @PostID AND AuthorID = @AuthorID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postId);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);
                    cmd.Parameters.AddWithValue("@Title", title);
                    cmd.Parameters.AddWithValue("@Content", content);

                    conn.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    
                    if (rowsAffected > 0)
                    {
                        // Update hashtags
                        UpdatePostHashtags(postId, hashtags);
                        return true;
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating post: {ex.Message}");
            }
            return false;
        }

        private bool DeletePostFromDatabase(int postId)
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0) return false;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First delete related data
                    string deleteCommentsQuery = "DELETE FROM ForumComments WHERE PostID = @PostID";
                    SqlCommand deleteCommentsCmd = new SqlCommand(deleteCommentsQuery, conn);
                    deleteCommentsCmd.Parameters.AddWithValue("@PostID", postId);

                    string deleteLikesQuery = "DELETE FROM PostLikes WHERE PostID = @PostID";
                    SqlCommand deleteLikesCmd = new SqlCommand(deleteLikesQuery, conn);
                    deleteLikesCmd.Parameters.AddWithValue("@PostID", postId);

                    string deleteHashtagsQuery = "DELETE FROM PostHashtags WHERE PostID = @PostID";
                    SqlCommand deleteHashtagsCmd = new SqlCommand(deleteHashtagsQuery, conn);
                    deleteHashtagsCmd.Parameters.AddWithValue("@PostID", postId);

                    string deletePostQuery = "DELETE FROM Posts WHERE PostID = @PostID AND AuthorID = @AuthorID";
                    SqlCommand deletePostCmd = new SqlCommand(deletePostQuery, conn);
                    deletePostCmd.Parameters.AddWithValue("@PostID", postId);
                    deletePostCmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            deleteCommentsCmd.Transaction = transaction;
                            deleteLikesCmd.Transaction = transaction;
                            deleteHashtagsCmd.Transaction = transaction;
                            deletePostCmd.Transaction = transaction;

                            deleteCommentsCmd.ExecuteNonQuery();
                            deleteLikesCmd.ExecuteNonQuery();
                            deleteHashtagsCmd.ExecuteNonQuery();
                            int rowsAffected = deletePostCmd.ExecuteNonQuery();

                            transaction.Commit();
                            return rowsAffected > 0;
                        }
                        catch
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error deleting post: {ex.Message}");
            }
            return false;
        }

        private void UpdatePostHashtags(int postId, string hashtags)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First delete existing hashtags for this post
                    string deleteQuery = "DELETE FROM PostHashtags WHERE PostID = @PostID";
                    SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                    deleteCmd.Parameters.AddWithValue("@PostID", postId);

                    conn.Open();
                    deleteCmd.ExecuteNonQuery();

                    // Add new hashtags
                    if (!string.IsNullOrEmpty(hashtags))
                    {
                        string[] tagArray = hashtags.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                        foreach (string tag in tagArray)
                        {
                            string cleanTag = tag.Trim().Replace("#", "");
                            if (!string.IsNullOrEmpty(cleanTag))
                            {
                                // Insert or get hashtag ID
                                string hashtagQuery = @"
                                    IF NOT EXISTS (SELECT 1 FROM Hashtags WHERE Hashtag = @Hashtag)
                                        INSERT INTO Hashtags (Hashtag) VALUES (@Hashtag);
                                    
                                    INSERT INTO PostHashtags (PostID, HashtagID)
                                    SELECT @PostID, HashtagID FROM Hashtags WHERE Hashtag = @Hashtag";

                                SqlCommand hashtagCmd = new SqlCommand(hashtagQuery, conn);
                                hashtagCmd.Parameters.AddWithValue("@PostID", postId);
                                hashtagCmd.Parameters.AddWithValue("@Hashtag", cleanTag);
                                hashtagCmd.ExecuteNonQuery();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating post hashtags: {ex.Message}");
            }
        }
        #endregion

        #region Search and Filter Functionality
        protected void SearchButton_Click(object sender, EventArgs e)
        {
            ApplyFiltersAndRefresh();
        }

        protected void FilterButton_Click(object sender, EventArgs e)
        {
            ApplyFiltersAndRefresh();
        }

        protected void ClearFilterButton_Click(object sender, EventArgs e)
        {
            // Reset filter controls
            FilterStatus.SelectedIndex = 0;
            FilterSort.SelectedIndex = 0;
            SearchTextBox.Text = "";
            
            // Reload all posts
            LoadUserPostsFromDatabase();
            BindPostsToUI();
        }

        private void ApplyFiltersAndRefresh()
        {
            string searchTerm = SearchTextBox.Text.Trim().ToLower();
            string status = FilterStatus.SelectedValue;
            string sortBy = FilterSort.SelectedValue;
            
            var filteredPosts = ApplySearchAndFilter(searchTerm, status, sortBy);
            
            // Update the userPosts with filtered results
            userPosts = filteredPosts;
            
            // Rebind the data
            BindPostsToUI();
        }

        private List<UserPost> ApplySearchAndFilter(string searchTerm, string status, string sortBy)
        {
            if (userPosts == null)
            {
                LoadUserPostsFromDatabase();
            }
            
            var posts = userPosts ?? new List<UserPost>();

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
        public string ImagePath { get; set; }
        public string Status { get; set; }
        public DateTime CreatedDate { get; set; }
        public int LikeCount { get; set; }
        public int CommentCount { get; set; }
        public int ViewCount { get; set; }
        public List<string> Hashtags { get; set; }
    }
} 
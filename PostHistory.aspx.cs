using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class PostHistory : System.Web.UI.Page
    {
        private string connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;
        private List<UserPost> userPosts;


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
                            ISNULL((SELECT COUNT(*) FROM PostLikes pl INNER JOIN Posts p2 ON pl.PostID = p2.PostID WHERE p2.AuthorID = @AuthorID), 0) as TotalLikes,
                            ISNULL((SELECT COUNT(*) FROM ForumComments fc INNER JOIN Posts p3 ON fc.PostID = p3.PostID WHERE p3.AuthorID = @AuthorID AND fc.IsDeleted = 0), 0) as TotalComments,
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
                        
                        // Update the stats display (activePosts retained in log but not shown)
                        UpdateStatsDisplay(totalPostsCount, totalLikesCount, totalCommentsCount, activePostsCount);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading user statistics: {ex.Message}");
                
                // Fallback: show basic statistics
                if (userPosts != null)
                {
                    int totalPosts = userPosts.Count;
                    int totalLikes = userPosts.Sum(p => p.LikeCount);
                    int totalComments = userPosts.Sum(p => p.CommentCount);
                    int activePosts = userPosts.Count(p => p.CreatedDate >= DateTime.Now.AddDays(-30));
                    
                    UpdateStatsDisplay(totalPosts, totalLikes, totalComments, activePosts);
                }
            }
        }

        private void UpdateStatsDisplay(int totalPosts, int totalLikes, int totalComments, int activePosts)
        {
            // Update the stats section with real data using server controls
            this.totalPosts.InnerText = totalPosts.ToString();
            this.totalLikes.InnerText = totalLikes.ToString();
            this.totalComments.InnerText = totalComments.ToString();
            
            // Debug output
            System.Diagnostics.Debug.WriteLine($"Updated stats display - Posts: {totalPosts}, Likes: {totalLikes}, Comments: {totalComments}, Active: {activePosts}");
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
                string timeAgo = FormatTimeAgo(post.CreatedDate);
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
        // Helper method for the ASPX template (object-friendly)
        public string GetTimeAgo(object dateObj)
        {
            if (dateObj == null) return "Unknown";
            return FormatTimeAgo(Convert.ToDateTime(dateObj));
        }

        // Core formatter to avoid recursion/overload issues
        private string FormatTimeAgo(DateTime date)
        {
            TimeSpan timeSpan = DateTime.Now - date;

            if (timeSpan.TotalDays >= 1)
            {
                int days = (int)timeSpan.TotalDays;
                return $"{days} day{(days > 1 ? "s" : "")} ago";
            }
            if (timeSpan.TotalHours >= 1)
            {
                int hours = (int)timeSpan.TotalHours;
                return $"{hours} hour{(hours > 1 ? "s" : "")} ago";
            }
            if (timeSpan.TotalMinutes >= 1)
            {
                int minutes = (int)timeSpan.TotalMinutes;
                return $"{minutes} minute{(minutes > 1 ? "s" : "")} ago";
            }
            return "Just now";
        }

        // Date formatter for comments (matching Forum)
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

        // Helper: split multiple image paths into a list, resolving urls
        public List<string> GetPostImages(object imagePathObj)
        {
            var result = new List<string>();
            try
            {
                if (imagePathObj == null) return result;
                string raw = Convert.ToString(imagePathObj);
                if (string.IsNullOrWhiteSpace(raw)) return result;
                char[] seps = new[] { ',', '|', ';' };
                foreach (var token in raw.Split(seps, StringSplitOptions.RemoveEmptyEntries))
                {
                    var p = token.Trim();
                    if (string.IsNullOrEmpty(p) || p.Equals("null", StringComparison.OrdinalIgnoreCase)) continue;
                    try { result.Add(this.ResolveUrl(p)); } catch { result.Add(p); }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"GetPostImages error: {ex.Message}");
            }
            return result;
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

        // Comments for Post History - reuse Forum logic but simplified
        public System.Data.DataTable GetPostComments(object postID)
        {
            var dt = new System.Data.DataTable();
            try
            {
                int pid;
                if (postID == null || !int.TryParse(Convert.ToString(postID), out pid)) return dt;
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT c.CommentID, c.Content, c.CommentDate as CreatedDate, u.UserName as AuthorName, u.UserID as AuthorID
                        FROM ForumComments c INNER JOIN Users u ON c.UserID = u.UserID
                        WHERE c.PostID = @PostID AND (c.IsDeleted = 0 OR c.IsDeleted IS NULL) AND c.ParentCommentID IS NULL
                        ORDER BY c.CommentDate ASC";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", pid);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    adapter.Fill(dt);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"GetPostComments error: {ex.Message}");
            }
            return dt;
        }

        public bool CanDeleteComment(object authorIdObj)
        {
            try
            {
                int currentUserId = GetCurrentUserID();
                if (currentUserId == 0 || authorIdObj == null || authorIdObj == DBNull.Value) return false;
                int authorId = Convert.ToInt32(authorIdObj);
                return currentUserId == authorId;
            }
            catch { return false; }
        }

        protected void CommentsRepeater_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteComment")
            {
                int commentId;
                if (int.TryParse(Convert.ToString(e.CommandArgument), out commentId))
                {
                    DeleteCommentById(commentId);
                    // Refresh posts and UI
                    LoadUserPostsFromDatabase();
                    BindPostsToUI();
                }
            }
        }

        private void DeleteCommentById(int commentId)
        {
            try
            {
                int currentUserId = GetCurrentUserID();
                if (currentUserId == 0) return;
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string q = "UPDATE ForumComments SET IsDeleted = 1 WHERE CommentID = @CommentID AND UserID = @UserID";
                    using (SqlCommand cmd = new SqlCommand(q, conn))
                    {
                        cmd.Parameters.AddWithValue("@CommentID", commentId);
                        cmd.Parameters.AddWithValue("@UserID", currentUserId);
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"DeleteComment error: {ex.Message}");
            }
        }

        #region Post Management Operations
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (!SessionManager.IsLoggedIn)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            // Debug: Always log page load
            System.Diagnostics.Debug.WriteLine($"Page_Load called - IsPostBack: {IsPostBack}");
            if (IsPostBack)
            {
                System.Diagnostics.Debug.WriteLine($"Form keys: {string.Join(", ", Request.Form.AllKeys)}");
            }

            // Handle post operations
            if (IsPostBack)
            {
                HandlePostOperations();
            }
            else
            {
                LoadUserPostsFromDatabase();
                LoadUserStatistics();
                BindPostsToUI();
                
                // Debug: Add a simple message to verify page is working
                Page.ClientScript.RegisterStartupScript(this.GetType(), "DebugMessage", 
                    "console.log('PostHistory page loaded successfully');", true);
            }
        }

        private void HandlePostOperations()
        {
            try
            {
                System.Diagnostics.Debug.WriteLine("HandlePostOperations called");
                System.Diagnostics.Debug.WriteLine($"Form keys: {string.Join(", ", Request.Form.AllKeys)}");
                
                // Debug all form values
                foreach (string key in Request.Form.AllKeys)
                {
                    System.Diagnostics.Debug.WriteLine($"Form[{key}] = '{Request.Form[key]}'");
                }
                
                // Check for update operation
                if (!string.IsNullOrEmpty(Request.Form["editPostId"]))
                {
                    System.Diagnostics.Debug.WriteLine("Processing edit operation");
                    int postId;
                    if (!int.TryParse(Request.Form["editPostId"], out postId)) return;
                    string title = (Request.Form["editTitle"] ?? string.Empty).Trim();
                    string content = (Request.Form["editContent"] ?? string.Empty).Trim();
                    string hashtags = (Request.Form["editHashtags"] ?? string.Empty).Trim();
                    string status = (Request.Form["editStatus"] ?? string.Empty).Trim();

                    // Server-side validation and sanitization
                    if (title.Length < 3 || title.Length > 200) throw new Exception("Title length invalid.");
                    if (content.Length < 10 || content.Length > 5000) throw new Exception("Content length invalid.");
                    if (hashtags.Length > 200) throw new Exception("Hashtags too long.");
                    title = SecurityHelper.SanitizeInput(title);
                    content = SecurityHelper.SanitizeInput(content);
                    hashtags = SecurityHelper.SanitizeInput(hashtags);

                    System.Diagnostics.Debug.WriteLine($"Edit data: PostID={postId}, Title={title}, Content={content}, Hashtags={hashtags}, Status={status}");

                    if (UpdatePostInDatabase(postId, title, content, hashtags, status))
                    {
                        System.Diagnostics.Debug.WriteLine("Post updated successfully");
                        // Reload data
                        LoadUserPostsFromDatabase();
                        BindPostsToUI();
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "UpdateSuccess", 
                            "showNotification('Post updated successfully!', 'success');", true);
                    }
                    else
                    {
                        System.Diagnostics.Debug.WriteLine("Failed to update post");
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "UpdateError", 
                            "showNotification('Error updating post', 'error');", true);
                    }
                }
                // Check for delete operation
                else if (!string.IsNullOrEmpty(Request.Form["deletePostId"]))
                {
                    System.Diagnostics.Debug.WriteLine("Processing delete operation");
                    int postId;
                    if (!int.TryParse(Request.Form["deletePostId"], out postId)) return;
                    System.Diagnostics.Debug.WriteLine($"Delete PostID: {postId}");

                    if (DeletePostFromDatabase(postId))
                    {
                        System.Diagnostics.Debug.WriteLine("Post deleted successfully");
                        // Reload data
                        LoadUserPostsFromDatabase();
                        BindPostsToUI();
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "DeleteSuccess", 
                            "showNotification('Post deleted successfully!', 'success');", true);
                    }
                    else
                    {
                        System.Diagnostics.Debug.WriteLine("Failed to delete post");
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "DeleteError", 
                            "showNotification('Error deleting post', 'error');", true);
                    }
                }
                else
                {
                    System.Diagnostics.Debug.WriteLine("Regular postback - reloading data");
                    // Regular postback, reload data
                    LoadUserPostsFromDatabase();
                    LoadUserStatistics();
                    BindPostsToUI();
                }
            }
            catch (Exception ex)
            {
                var msg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError);
                System.Diagnostics.Debug.WriteLine($"Error handling post operations: {ex.Message}");
                System.Diagnostics.Debug.WriteLine($"Stack trace: {ex.StackTrace}");
                Page.ClientScript.RegisterStartupScript(this.GetType(), "OperationError", 
                    $"showNotification('{msg.Replace("'","\\'")}', 'error');", true);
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
                    bool shouldRemoveImage = string.Equals(Request.Form["removeImage"], "true", StringComparison.OrdinalIgnoreCase);
                    string deleteImagesRaw = Request.Form["deleteImages"] ?? string.Empty; // pipe or comma separated absolute urls
                    
                    // Debug logging
                    System.Diagnostics.Debug.WriteLine($"=== UpdatePostInDatabase START ===");
                    System.Diagnostics.Debug.WriteLine($"PostID: {postId}");
                    System.Diagnostics.Debug.WriteLine($"Title: '{title}'");
                    System.Diagnostics.Debug.WriteLine($"Content: '{content}'");
                    System.Diagnostics.Debug.WriteLine($"DeleteImages received: '{deleteImagesRaw}'");
                    System.Diagnostics.Debug.WriteLine($"ShouldRemoveImage: {shouldRemoveImage}");
                    System.Diagnostics.Debug.WriteLine($"DeleteImages length: {deleteImagesRaw?.Length ?? 0}");
                    string query = shouldRemoveImage
                        ? @"UPDATE Posts SET Title = @Title, Content = @Content, ImagePath = NULL, CreatedDate = GETDATE() WHERE PostID = @PostID AND AuthorID = @AuthorID"
                        : @"UPDATE Posts SET Title = @Title, Content = @Content, CreatedDate = GETDATE() WHERE PostID = @PostID AND AuthorID = @AuthorID";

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

                        // Handle image deletion
                        if (!string.IsNullOrWhiteSpace(deleteImagesRaw))
                        {
                            HandleImageDeletion(postId, deleteImagesRaw);
                        }

                        // Handle new uploads (multiple). If files are posted, append them to ImagePath
                        if (Request.Files != null && Request.Files.Count > 0)
                        {
                            List<string> newPaths = new List<string>();
                            for (int i = 0; i < Request.Files.Count; i++)
                            {
                                var file = Request.Files[i];
                                if (file == null || file.ContentLength == 0) continue;
                                // Only process the editImageUpload input
                                if (!string.Equals(file.FileName, string.Empty) && (Request.Files.AllKeys[i] == "editImageUpload"))
                                {
                                    string fileName = System.IO.Path.GetFileName(file.FileName);
                                    string relDir = "~/Uploads/Forum/";
                                    string relPath = relDir + Guid.NewGuid().ToString() + "_" + fileName;
                                    string absPath = Server.MapPath(relPath);
                                    System.IO.Directory.CreateDirectory(System.IO.Path.GetDirectoryName(absPath));
                                    file.SaveAs(absPath);
                                    newPaths.Add(VirtualPathUtility.ToAbsolute(relPath));
                                }
                            }
                            if (newPaths.Count > 0)
                            {
                                // Append to existing ImagePath
                                string getQuery = "SELECT ImagePath FROM Posts WHERE PostID = @PostID";
                                using (SqlCommand getCmd = new SqlCommand(getQuery, conn))
                                {
                                    getCmd.Parameters.AddWithValue("@PostID", postId);
                                    var current = Convert.ToString(getCmd.ExecuteScalar());
                                    // Normalize to semicolon-separated paths for forum compatibility
                                    var existingList = string.IsNullOrWhiteSpace(current)
                                        ? new List<string>()
                                        : current.Split(new[] { ',', '|', ';' }, StringSplitOptions.RemoveEmptyEntries)
                                            .Select(s => s.Trim()).Where(s => !string.IsNullOrEmpty(s)).ToList();
                                    existingList.AddRange(newPaths.Select(p => p.Trim()));
                                    string combined = string.Join(";", existingList);
                                    string updQ = "UPDATE Posts SET ImagePath = @ImagePath WHERE PostID = @PostID";
                                    using (SqlCommand updCmd = new SqlCommand(updQ, conn))
                                    {
                                        updCmd.Parameters.AddWithValue("@PostID", postId);
                                        updCmd.Parameters.AddWithValue("@ImagePath", combined);
                                        updCmd.ExecuteNonQuery();
                                    }
                                }
                            }
                        }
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

        // Remove selected images from a multi-image ImagePath field
        private void RemoveSelectedImages(int postId, string deleteImagesRaw)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    // Load current ImagePath
                    string getQuery = "SELECT ImagePath FROM Posts WHERE PostID = @PostID";
                    using (SqlCommand getCmd = new SqlCommand(getQuery, conn))
                    {
                        getCmd.Parameters.AddWithValue("@PostID", postId);
                        var current = Convert.ToString(getCmd.ExecuteScalar());
                        if (string.IsNullOrWhiteSpace(current)) return;

                        var separators = new[] { ',', '|', ';' };
                        var currentList = current.Split(separators, StringSplitOptions.RemoveEmptyEntries)
                            .Select(s => s.Trim()).Where(s => !string.IsNullOrEmpty(s)).ToList();

                        var deleteSep = new[] { '|', ',', ';' };
                        var toDelete = (deleteImagesRaw ?? string.Empty).Split(deleteSep, StringSplitOptions.RemoveEmptyEntries)
                            .Select(s => s.Trim()).Where(s => !string.IsNullOrEmpty(s)).ToHashSet(StringComparer.OrdinalIgnoreCase);

                        // Match by filename end to avoid absolute vs app-relative differences
                        Func<string, string> fileKey = p =>
                        {
                            try { return System.IO.Path.GetFileName(new Uri(p, UriKind.RelativeOrAbsolute).IsAbsoluteUri ? new Uri(p).LocalPath : p); }
                            catch { return System.IO.Path.GetFileName(p); }
                        };

                        var deleteKeys = new HashSet<string>(toDelete.Select(fileKey), StringComparer.OrdinalIgnoreCase);
                        var kept = currentList.Where(p => !deleteKeys.Contains(fileKey(p))).ToList();

                        string newValue = kept.Count == 0 ? null : string.Join(";", kept);

                        string updateQuery = newValue == null
                            ? "UPDATE Posts SET ImagePath = NULL WHERE PostID = @PostID"
                            : "UPDATE Posts SET ImagePath = @ImagePath WHERE PostID = @PostID";

                        using (SqlCommand upd = new SqlCommand(updateQuery, conn))
                        {
                            upd.Parameters.AddWithValue("@PostID", postId);
                            if (newValue != null) upd.Parameters.AddWithValue("@ImagePath", newValue);
                            upd.ExecuteNonQuery();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"RemoveSelectedImages error: {ex.Message}");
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
            FilterSort.SelectedIndex = 0;
            SearchTextBox.Text = "";
            
            // Reload all posts
            LoadUserPostsFromDatabase();
            BindPostsToUI();
        }

        private void ApplyFiltersAndRefresh()
        {
            string searchTerm = (SearchTextBox.Text ?? string.Empty).Trim().ToLower();
            if (searchTerm.Length > 200) searchTerm = searchTerm.Substring(0, 200);
            searchTerm = SecurityHelper.SanitizeInput(searchTerm);
            string sortBy = FilterSort.SelectedValue;
            
            var filteredPosts = ApplySearchAndFilter(searchTerm, sortBy);
            
            // Update the userPosts with filtered results
            userPosts = filteredPosts;
            
            // Rebind the data
            BindPostsToUI();
        }

        private List<UserPost> ApplySearchAndFilter(string searchTerm, string sortBy)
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
                    (post.Title ?? string.Empty).ToLower().Contains(searchTerm) ||
                    (post.Content ?? string.Empty).ToLower().Contains(searchTerm) ||
                    (post.Hashtags ?? new List<string>()).Any(tag => (tag ?? string.Empty).ToLower().Contains(searchTerm))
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
                case "oldest":
                    posts = posts.OrderBy(p => p.CreatedDate).ToList();
                    break;
                case "least_popular":
                    posts = posts.OrderBy(p => p.LikeCount).ThenBy(p => p.CreatedDate).ToList();
                    break;
                case "least_comments":
                    posts = posts.OrderBy(p => p.CommentCount).ThenBy(p => p.CreatedDate).ToList();
                    break;
                case "least_recent":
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

        // Simple method to handle image deletion
        private void HandleImageDeletion(int postId, string deleteImagesRaw)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine($"HandleImageDeletion called for PostID: {postId}, DeleteImages: '{deleteImagesRaw}'");
                
                if (string.IsNullOrWhiteSpace(deleteImagesRaw)) return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    
                    // Get current ImagePath
                    string getQuery = "SELECT ImagePath FROM Posts WHERE PostID = @PostID";
                    using (SqlCommand getCmd = new SqlCommand(getQuery, conn))
                    {
                        getCmd.Parameters.AddWithValue("@PostID", postId);
                        var currentImagePath = Convert.ToString(getCmd.ExecuteScalar());
                        
                        if (string.IsNullOrWhiteSpace(currentImagePath)) return;
                        
                        System.Diagnostics.Debug.WriteLine($"Current ImagePath: '{currentImagePath}'");
                        
                        // Split current images
                        var currentImages = currentImagePath.Split(new char[] { ';' }, StringSplitOptions.RemoveEmptyEntries)
                            .Select(s => s.Trim()).Where(s => !string.IsNullOrEmpty(s)).ToList();
                        
                        // Split images to delete
                        var imagesToDelete = deleteImagesRaw.Split(new char[] { '|' }, StringSplitOptions.RemoveEmptyEntries)
                            .Select(s => s.Trim()).Where(s => !string.IsNullOrEmpty(s)).ToList();
                        
                        System.Diagnostics.Debug.WriteLine($"Images to delete: {string.Join(", ", imagesToDelete)}");
                        
                        // Remove deleted images by comparing filenames
                        var remainingImages = new List<string>();
                        foreach (var currentImage in currentImages)
                        {
                            bool shouldKeep = true;
                            string currentFileName = System.IO.Path.GetFileName(currentImage);
                            
                            foreach (var deleteImage in imagesToDelete)
                            {
                                string deleteFileName = System.IO.Path.GetFileName(deleteImage);
                                if (string.Equals(currentFileName, deleteFileName, StringComparison.OrdinalIgnoreCase))
                                {
                                    shouldKeep = false;
                                    System.Diagnostics.Debug.WriteLine($"Removing image: {currentImage}");
                                    break;
                                }
                            }
                            
                            if (shouldKeep)
                            {
                                remainingImages.Add(currentImage);
                            }
                        }
                        
                        // Update the database
                        string newImagePath = remainingImages.Count > 0 ? string.Join(";", remainingImages) : null;
                        System.Diagnostics.Debug.WriteLine($"New ImagePath: '{newImagePath}'");
                        
                        string updateQuery = newImagePath == null
                            ? "UPDATE Posts SET ImagePath = NULL WHERE PostID = @PostID"
                            : "UPDATE Posts SET ImagePath = @ImagePath WHERE PostID = @PostID";
                        
                        using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn))
                        {
                            updateCmd.Parameters.AddWithValue("@PostID", postId);
                            if (newImagePath != null)
                                updateCmd.Parameters.AddWithValue("@ImagePath", newImagePath);
                            
                            int rowsAffected = updateCmd.ExecuteNonQuery();
                            System.Diagnostics.Debug.WriteLine($"ImagePath updated. Rows affected: {rowsAffected}");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in HandleImageDeletion: {ex.Message}");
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
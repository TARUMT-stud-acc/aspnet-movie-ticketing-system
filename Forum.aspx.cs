using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class Forum : System.Web.UI.Page
    {
        private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\MovieTicketingDB.mdf;Integrated Security=True";

        // Database-driven posts data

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
                // Initial bind happens in OnInit as well to ensure controls exist for events
            }
            
            // Handle scroll position restoration
            if (IsPostBack && Request.Form["__SCROLLPOSITION"] != null)
            {
                string scrollPosition = Request.Form["__SCROLLPOSITION"];
                if (!string.IsNullOrEmpty(scrollPosition))
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "RestoreScroll", 
                        $"window.scrollTo(0, {scrollPosition});", true);
                }
            }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            // Recreate data-bound controls on every request so command events have instantiated templates
                LoadPostsFromDatabase();
                LoadHashtagsFromDatabase();
        }



        private void LoadPostsFromDatabase()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First, check what columns exist in the Users table
                    string checkColumnsQuery = @"
                        SELECT COLUMN_NAME 
                        FROM INFORMATION_SCHEMA.COLUMNS 
                        WHERE TABLE_NAME = 'Users'";
                    
                    SqlCommand checkCmd = new SqlCommand(checkColumnsQuery, conn);
                    conn.Open();
                    SqlDataReader reader = checkCmd.ExecuteReader();
                    
                    string userIDColumn = "UserID";
                    string userNameColumn = "UserName";
                    
                    while (reader.Read())
                    {
                        string columnName = reader["COLUMN_NAME"].ToString();
                        if (columnName.ToLower().Contains("id") && columnName.ToLower().Contains("user"))
                            userIDColumn = columnName;
                        else if (columnName.ToLower().Contains("name") && columnName.ToLower().Contains("user"))
                            userNameColumn = columnName;
                    }
                    reader.Close();
                    
                    // Build the query with the correct column names
                    string query = $@"
                        SELECT p.PostID, p.Title, p.Content, p.ImagePath, p.CreatedDate,
                               u.{userNameColumn} as AuthorName, u.{userIDColumn} as AuthorID,
                               (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) as LikeCount,
                               (SELECT COUNT(*) FROM ForumComments WHERE PostID = p.PostID AND IsDeleted = 0) as CommentCount
                        FROM Posts p
                        INNER JOIN Users u ON p.AuthorID = u.{userIDColumn}
                        ORDER BY p.CreatedDate DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    // Bind data to the Repeater
                    PostsRepeater.DataSource = dt;
                    PostsRepeater.DataBind();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading posts: {ex.Message}");
                // Show error message to user
                Response.Write($"<script>alert('Error loading posts: {ex.Message}');</script>");
            }
        }

        private void LoadHashtagsFromDatabase()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT TOP 10 h.Hashtag, COUNT(ph.PostID) as PostCount
                        FROM Hashtags h
                        LEFT JOIN PostHashtags ph ON h.HashtagID = ph.HashtagID
                        GROUP BY h.Hashtag
                        ORDER BY PostCount DESC, h.Hashtag ASC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);

                    // Bind data to the Hashtag Repeater
                    HashtagRepeater.DataSource = dt;
                    HashtagRepeater.DataBind();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading hashtags: {ex.Message}");
            }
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
            string searchTerm = (SearchTextBox.Text ?? string.Empty).Trim();
            if (searchTerm.Length > 200) searchTerm = searchTerm.Substring(0, 200);
            searchTerm = SecurityHelper.SanitizeInput(searchTerm);
            string sortBy = FilterSort.SelectedValue;
            LoadPosts(searchTerm, "", sortBy);
        }

        protected void FilterButton_Click(object sender, EventArgs e)
        {
            string searchTerm = (SearchTextBox.Text ?? string.Empty).Trim();
            if (searchTerm.Length > 200) searchTerm = searchTerm.Substring(0, 200);
            searchTerm = SecurityHelper.SanitizeInput(searchTerm);
            string sortBy = FilterSort.SelectedValue;
            LoadPosts(searchTerm, "", sortBy);
        }

        protected void ClearFilterButton_Click(object sender, EventArgs e)
        {
            SearchTextBox.Text = string.Empty;
            if (FilterSort.Items.Count > 0) FilterSort.SelectedIndex = 0;
            LoadPostsFromDatabase();
        }

        // Handle hashtag clicks
        protected void HashtagClick(object sender, EventArgs e)
        {
            string hashtag = ((System.Web.UI.WebControls.LinkButton)sender).CommandArgument;
            hashtag = (hashtag ?? string.Empty).Trim();
            if (hashtag.Length > 50) hashtag = hashtag.Substring(0, 50);
            hashtag = SecurityHelper.SanitizeInput(hashtag);
            string sortBy = FilterSort.SelectedValue;
            LoadPosts("", hashtag, sortBy);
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

        // Database-driven search and filter methods will be implemented here
        // These methods will query the database directly instead of using hardcoded data
        #endregion

        #region Data Classes
        // These classes are kept for reference but data now comes from database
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


        protected void HashtagRepeater_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "FilterByHashtag")
            {
                string hashtag = e.CommandArgument.ToString();
                LoadPostsByHashtag(hashtag);
            }
        }

        protected void PostHashtags_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "FilterByHashtag")
            {
                string hashtag = e.CommandArgument.ToString();
                LoadPostsByHashtag(hashtag);
            }
        }
        #endregion

        #region Post Management
        private void LoadPosts(string searchTerm = "", string hashtagFilter = "", string sortBy = "recent")
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT p.PostID, p.Title, p.Content, p.ImagePath, p.CreatedDate,
                               u.UserName as AuthorName, u.UserID as AuthorID,
                               (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) as LikeCount,
                               (SELECT COUNT(*) FROM ForumComments WHERE PostID = p.PostID AND IsDeleted = 0) as CommentCount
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

                    switch ((sortBy ?? "recent").ToLower())
                    {
                        case "popular":
                            query += " ORDER BY (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) DESC, p.CreatedDate DESC";
                            break;
                        case "comments":
                            query += " ORDER BY (SELECT COUNT(*) FROM ForumComments WHERE PostID = p.PostID AND IsDeleted = 0) DESC, p.CreatedDate DESC";
                            break;
                        case "least_popular":
                            query += " ORDER BY (SELECT COUNT(*) FROM PostLikes WHERE PostID = p.PostID) ASC, p.CreatedDate ASC";
                            break;
                        case "least_comments":
                            query += " ORDER BY (SELECT COUNT(*) FROM ForumComments WHERE PostID = p.PostID AND IsDeleted = 0) ASC, p.CreatedDate ASC";
                            break;
                        case "least_recent":
                            query += " ORDER BY p.CreatedDate ASC";
                            break;
                        case "recent":
                        default:
                    query += " ORDER BY p.CreatedDate DESC";
                            break;
                    }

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

                    // Bind data to the Repeater
                    PostsRepeater.DataSource = dt;
                    PostsRepeater.DataBind();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading posts: {ex.Message}");
            }
        }

        private void LoadPostsByHashtag(string hashtag)
        {
            string sortBy = FilterSort != null ? FilterSort.SelectedValue : "recent";
            LoadPosts("", hashtag, sortBy);
        }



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
            int postID;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out postID))
            {
                System.Diagnostics.Debug.WriteLine($"Failed to parse PostID from CommandArgument: {e.CommandArgument}");
                return;
            }

            System.Diagnostics.Debug.WriteLine($"PostsRepeater_ItemCommand: CommandName={e.CommandName}, PostID={postID}");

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
                    System.Diagnostics.Debug.WriteLine($"DeletePost command received for PostID: {postID}");
                    DeletePost(postID);
                    break;
                case "AgreeComment":
                    AgreeComment(Convert.ToInt32(e.CommandArgument));
                    break;
                case "DisagreeComment":
                    DisagreeComment(Convert.ToInt32(e.CommandArgument));
                    break;
                default:
                    System.Diagnostics.Debug.WriteLine($"Unknown command: {e.CommandName}");
                    break;
            }
        }

        protected void CommentsRepeater_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int commentID;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out commentID))
            {
                return;
            }
            switch (e.CommandName)
            {
                case "ToggleCommentLike":
                    ToggleCommentLike(commentID);
                    LoadPostsFromDatabase(); // Reload to update like counts
                    break;
                case "DeleteComment":
                    DeleteCommentById(commentID);
                    LoadPostsFromDatabase();
                    break;
            }
        }

        private void ToggleCommentLike(int commentID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    
                    // Check if user already liked this comment
                    string checkQuery = "SELECT COUNT(*) FROM CommentLikes WHERE CommentID = @CommentID AND UserID = @UserID";
                    SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                    checkCmd.Parameters.AddWithValue("@CommentID", commentID);
                    checkCmd.Parameters.AddWithValue("@UserID", currentUserID);
                    
                    int userLiked = Convert.ToInt32(checkCmd.ExecuteScalar());
                    
                    if (userLiked > 0)
                    {
                        // Remove like
                        string deleteQuery = "DELETE FROM CommentLikes WHERE CommentID = @CommentID AND UserID = @UserID";
                        SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                        deleteCmd.Parameters.AddWithValue("@CommentID", commentID);
                        deleteCmd.Parameters.AddWithValue("@UserID", currentUserID);
                        deleteCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        // Add like
                        string insertQuery = "INSERT INTO CommentLikes (CommentID, UserID, LikeDate) VALUES (@CommentID, @UserID, @LikeDate)";
                        SqlCommand insertCmd = new SqlCommand(insertQuery, conn);
                        insertCmd.Parameters.AddWithValue("@CommentID", commentID);
                        insertCmd.Parameters.AddWithValue("@UserID", currentUserID);
                        insertCmd.Parameters.AddWithValue("@LikeDate", DateTime.Now);
                        insertCmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error toggling comment like: {ex.Message}");
            }
        }

        private void DeleteCommentById(int commentId)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string q = "UPDATE ForumComments SET IsDeleted = 1 WHERE CommentID = @CommentID AND UserID = @UserID";
                    using (SqlCommand cmd = new SqlCommand(q, conn))
                    {
                        cmd.Parameters.AddWithValue("@CommentID", commentId);
                        cmd.Parameters.AddWithValue("@UserID", currentUserID);
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                var msg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError);
                System.Diagnostics.Debug.WriteLine($"DeleteComment error: {ex.Message}");
                Page.ClientScript.RegisterStartupScript(this.GetType(), "DelErr", $"alert('{msg.Replace("'","\\'")}');", true);
            }
        }

        public bool CanDeleteComment(object authorID)
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0 || authorID == null || authorID == DBNull.Value) return false;
                return Convert.ToInt32(authorID) == currentUserID;
            }
            catch { return false; }
        }

        protected void PostsRepeater_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                HiddenField postIdField = (HiddenField)e.Item.FindControl("PostIdHidden");
                Repeater commentsRepeater = (Repeater)e.Item.FindControl("CommentsRepeater");
                if (postIdField != null && commentsRepeater != null)
                {
                    int postId;
                    if (int.TryParse(postIdField.Value, out postId))
                    {
                        DataTable comments = GetPostComments(postId);
                        commentsRepeater.DataSource = comments;
                        commentsRepeater.DataBind();
                    }
                }
            }
        }

        protected void CommentsRepeater_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                // Get comment like button and set its class and count
                LinkButton commentLikeBtn = (LinkButton)e.Item.FindControl("CommentLikeBtn");
                if (commentLikeBtn != null)
                {
                    int commentID = Convert.ToInt32(DataBinder.Eval(e.Item.DataItem, "CommentID"));
                    commentLikeBtn.CssClass = GetCommentLikeButtonClass(commentID);
                    
                    // Update like count
                    Label likeCountLabel = (Label)e.Item.FindControl("CommentLikeCount");
                    if (likeCountLabel != null)
                    {
                        likeCountLabel.Text = GetCommentLikeCount(commentID).ToString();
                    }
                }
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
                LoadPostsFromDatabase();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error toggling like: {ex.Message}");
            }
        }

        private void ToggleCommentsPanel(RepeaterItem item)
        {
            Panel commentsPanel = (Panel)item.FindControl("CommentsPanel");
            if (commentsPanel != null)
            {
                // Determine the current post ID to rebind
                HiddenField postIdField = (HiddenField)item.FindControl("PostIdHidden");
                int postId;
                if (postIdField != null && int.TryParse(postIdField.Value, out postId))
                {
                    Repeater commentsRepeater = (Repeater)item.FindControl("CommentsRepeater");
                    if (commentsRepeater != null)
                    {
                        commentsRepeater.DataSource = GetPostComments(postId);
                        commentsRepeater.DataBind();
                    }
                }
            commentsPanel.Visible = !commentsPanel.Visible;
            }
        }

        private void AddComment(int postID, RepeaterItem item)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            TextBox commentTextBox = (TextBox)item.FindControl("CommentTextBox");
            string commentText = (commentTextBox.Text ?? string.Empty).Trim();
            if (commentText.Length > 1000) commentText = commentText.Substring(0, 1000);
            commentText = SecurityHelper.SanitizeInput(commentText);

            if (string.IsNullOrEmpty(commentText))
                return;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string insertQuery = @"
                        INSERT INTO ForumComments (PostID, UserID, Content, CommentDate, IsDeleted)
                        OUTPUT INSERTED.CommentID
                        VALUES (@PostID, @UserID, @Content, @CreatedDate, 0)";

                    SqlCommand cmd = new SqlCommand(insertQuery, conn);
                    cmd.Parameters.Add("@PostID", SqlDbType.Int).Value = postID;
                    cmd.Parameters.Add("@UserID", SqlDbType.Int).Value = currentUserID;
                    cmd.Parameters.Add("@Content", SqlDbType.NVarChar).Value = commentText;
                    cmd.Parameters.Add("@CreatedDate", SqlDbType.DateTime).Value = DateTime.Now;

                    conn.Open();
                    var newIdObj = cmd.ExecuteScalar();
                    if (newIdObj == null || newIdObj == DBNull.Value)
                    {
                        throw new Exception("Failed to create comment (no ID returned).");
                    }
                }

                // Clear comment text
                commentTextBox.Text = "";

                // Reload posts to update comment counts
                // Rebind just the CommentsRepeater for this post to show the new comment
                Repeater commentsRepeater = (Repeater)item.FindControl("CommentsRepeater");
                if (commentsRepeater != null)
                {
                    commentsRepeater.DataSource = GetPostComments(postID);
                    commentsRepeater.DataBind();
                }
                // Also update the entire posts list to refresh counts
                LoadPostsFromDatabase();
            }
            catch (Exception ex)
            {
                var msg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.InvalidInput, "Failed to add comment.");
                System.Diagnostics.Debug.WriteLine($"Error adding comment: {ex.Message}");
                Response.Write($"<script>alert('{msg.Replace("'","\\'")}');</script>");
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
            if (currentUserID == 0) 
            {
                ShowMessage("You must be logged in to delete posts.", "error");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check if post exists and user owns it
                    string checkQuery = "SELECT AuthorID FROM Posts WHERE PostID = @PostID";
                    SqlCommand cmd = new SqlCommand(checkQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);

                    object result = cmd.ExecuteScalar();
                    if (result == null)
                    {
                        ShowMessage("Post not found.", "error");
                        return;
                    }

                    int authorID = Convert.ToInt32(result);

                    if (authorID != currentUserID)
                    {
                        ShowMessage("You can only delete your own posts.", "error");
                        return;
                    }

                    // Delete post (cascade will handle related records)
                    string deleteQuery = "DELETE FROM Posts WHERE PostID = @PostID";
                    cmd = new SqlCommand(deleteQuery, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Post deleted successfully.", "success");
                        
                        // Reload posts and hashtags
                        LoadPostsFromDatabase();
                        LoadHashtagsFromDatabase();
                    }
                    else
                    {
                        ShowMessage("Failed to delete post. Please try again.", "error");
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                System.Diagnostics.Debug.WriteLine($"SQL Error deleting post: {sqlEx.Message}");
                ShowMessage("Database error occurred. Please try again later.", "error");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error deleting post: {ex.Message}");
                ShowMessage("An unexpected error occurred. Please try again.", "error");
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

        private void ToggleReplyForm(int commentID, RepeaterItem item)
        {
            Repeater commentsRepeater = (Repeater)item.FindControl("CommentsRepeater");
            if (commentsRepeater == null) return;
            foreach (RepeaterItem ri in commentsRepeater.Items)
            {
                Panel form = (Panel)ri.FindControl("ReplyFormPanel");
                HiddenField cidHidden = (HiddenField)ri.FindControl("CommentIdHidden");
                if (form == null || cidHidden == null) continue;

                int cidVal;
                if (!int.TryParse(cidHidden.Value, out cidVal)) cidVal = 0;
                form.Visible = (cidVal == commentID) ? !form.Visible : false;
            }
        }

        private void ToggleReplyFormBySource(object commandSource, RepeaterItem postItem)
        {
            // Find the comment item that contains the clicked ReplyBtn and show its form
            LinkButton src = commandSource as LinkButton;
            if (src == null) return;

            Repeater commentsRepeater = (Repeater)postItem.FindControl("CommentsRepeater");
            if (commentsRepeater == null) return;

            // First, hide all reply forms
            foreach (RepeaterItem ri in commentsRepeater.Items)
            {
                Panel form = (Panel)ri.FindControl("ReplyFormPanel");
                if (form != null)
                {
                    form.Visible = false;
                }
            }

            // Then, find and show the clicked one
            foreach (RepeaterItem ri in commentsRepeater.Items)
            {
                LinkButton replyBtn = (LinkButton)ri.FindControl("ReplyBtn");
                if (replyBtn == src)
                {
                    Panel form = (Panel)ri.FindControl("ReplyFormPanel");
                    if (form != null)
                    {
                        form.Visible = true;
                        // Focus the textbox when showing
                        TextBox replyTextBox = (TextBox)ri.FindControl("ReplyTextBox");
                        if (replyTextBox != null)
                        {
                            replyTextBox.Focus();
                        }
                    }
                    break;
                }
            }
        }

        private void SubmitReply(int parentCommentID, RepeaterItem item)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return;

            Repeater commentsRepeater = (Repeater)item.FindControl("CommentsRepeater");
            if (commentsRepeater == null) return;

            // Find the comment item that matches the parentCommentID
            foreach (RepeaterItem ri in commentsRepeater.Items)
            {
                HiddenField commentIdHidden = (HiddenField)ri.FindControl("CommentIdHidden");
                if (commentIdHidden != null)
                {
                    int commentId;
                    if (int.TryParse(commentIdHidden.Value, out commentId) && commentId == parentCommentID)
                    {
                        TextBox replyTb = (TextBox)ri.FindControl("ReplyTextBox");
                        if (replyTb != null)
                        {
                            string replyText = replyTb.Text.Trim();
                            if (string.IsNullOrEmpty(replyText)) return;

                            HiddenField postIdField = (HiddenField)item.FindControl("PostIdHidden");
                            int postID;
                            if (!int.TryParse(postIdField.Value, out postID)) return;

                            using (SqlConnection conn = new SqlConnection(connectionString))
                            {
                                string insertQuery = @"
                                    INSERT INTO ForumComments (PostID, UserID, Content, ParentCommentID, CommentDate, IsDeleted)
                                    VALUES (@PostID, @UserID, @Content, @ParentCommentID, @CreatedDate, 0)";
                                SqlCommand cmd = new SqlCommand(insertQuery, conn);
                                cmd.Parameters.AddWithValue("@PostID", postID);
                                cmd.Parameters.AddWithValue("@UserID", currentUserID);
                                cmd.Parameters.AddWithValue("@Content", replyText);
                                cmd.Parameters.AddWithValue("@ParentCommentID", parentCommentID);
                                cmd.Parameters.AddWithValue("@CreatedDate", DateTime.Now);
                                conn.Open();
                                cmd.ExecuteNonQuery();
                            }

                            replyTb.Text = "";
                            
                            // Clear the ViewState so the form stays hidden after postback
                            ViewState["VisibleReplyForm"] = null;

                            // Rebind comments and replies
                            RebindCommentsForPost(item);
                            return;
                        }
                    }
                }
            }
        }

        private void RebindCommentsForPost(RepeaterItem item)
        {
            HiddenField postIdField = (HiddenField)item.FindControl("PostIdHidden");
            if (postIdField == null) return;
            int postId;
            if (!int.TryParse(postIdField.Value, out postId)) return;

            Repeater commentsRepeater = (Repeater)item.FindControl("CommentsRepeater");
            if (commentsRepeater != null)
            {
                DataTable comments = GetPostComments(postId);
                commentsRepeater.DataSource = comments;
                commentsRepeater.DataBind();

                // Bind replies for each comment
                foreach (RepeaterItem ri in commentsRepeater.Items)
                {
                    Label tmp = new Label(); // placeholder to keep structure simple
                }
            }
        }
        #endregion

        #region Helper Methods
        private int GetCurrentUserID()
        {
            if (!string.IsNullOrEmpty(SessionManager.UserID))
            {
                return Convert.ToInt32(SessionManager.UserID);
            }
            return 0;
        }

        private void ShowMessage(string message, string type)
        {
            string script = $@"
                <script type='text/javascript'>
                    document.addEventListener('DOMContentLoaded', function() {{
                        showMessage('{message}', '{type}');
                    }});
                </script>";
            ClientScript.RegisterStartupScript(this.GetType(), "ShowMessage", script);
        }

        public string GetInitials(object name)
        {
            if (name == null || name == DBNull.Value)
                return "U";

            string nameStr = name.ToString();
            if (string.IsNullOrEmpty(nameStr))
                return "U";

            string[] parts = nameStr.Split(' ');
            if (parts.Length >= 2)
            {
                return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
            }
            return nameStr[0].ToString().ToUpper();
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

        // GetLikeButtonText method removed - now using icons in markup

        public string GetCommentLikeButtonClass(int commentID)
        {
            int currentUserID = GetCurrentUserID();
            if (currentUserID == 0) return "comment-like-btn";

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM CommentLikes WHERE CommentID = @CommentID AND UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@CommentID", commentID);
                    cmd.Parameters.AddWithValue("@UserID", currentUserID);

                    conn.Open();
                    int userLiked = Convert.ToInt32(cmd.ExecuteScalar());

                    return userLiked > 0 ? "comment-like-btn liked" : "comment-like-btn";
                }
            }
            catch
            {
                return "comment-like-btn";
            }
        }

        public int GetCommentLikeCount(int commentID)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM CommentLikes WHERE CommentID = @CommentID";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@CommentID", commentID);

                    conn.Open();
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch
            {
                return 0;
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
                    // First, check what columns exist in the Users table
                    string checkColumnsQuery = @"
                        SELECT COLUMN_NAME 
                        FROM INFORMATION_SCHEMA.COLUMNS 
                        WHERE TABLE_NAME = 'Users'";
                    
                    SqlCommand checkCmd = new SqlCommand(checkColumnsQuery, conn);
                    conn.Open();
                    SqlDataReader reader = checkCmd.ExecuteReader();
                    
                    string userIDColumn = "UserID";
                    string userNameColumn = "UserName";
                    
                    while (reader.Read())
                    {
                        string columnName = reader["COLUMN_NAME"].ToString();
                        if (columnName.ToLower().Contains("id") && columnName.ToLower().Contains("user"))
                            userIDColumn = columnName;
                        else if (columnName.ToLower().Contains("name") && columnName.ToLower().Contains("user"))
                            userNameColumn = columnName;
                    }
                    reader.Close();
                    
                    // Build the query with the correct column names
                    string query = $@"
                        SELECT c.CommentID, c.Content, c.CommentDate as CreatedDate,
                               u.{userNameColumn} as AuthorName, u.{userIDColumn} as AuthorID
                        FROM ForumComments c
                        INNER JOIN Users u ON c.UserID = u.{userIDColumn}
                        WHERE c.PostID = @PostID AND (c.IsDeleted = 0 OR c.IsDeleted IS NULL) AND c.ParentCommentID IS NULL
                        ORDER BY c.CommentDate ASC";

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

        public DataTable GetCommentReplies(int commentID)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT r.CommentID, r.Content, r.CommentDate as CreatedDate, u.UserName as AuthorName
                                       FROM ForumComments r INNER JOIN Users u ON r.UserID = u.UserID
                                       WHERE r.ParentCommentID = @ParentID AND (r.IsDeleted = 0 OR r.IsDeleted IS NULL)
                                       ORDER BY r.CommentDate ASC";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@ParentID", commentID);
                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    return dt;
                }
            }
            catch
            {
                return new DataTable();
            }
        }
        
        public IEnumerable<string> GetPostImages(object imagePath)
        {
            try
            {
                if (imagePath == null || imagePath == DBNull.Value)
                    return new List<string>();

                string paths = Convert.ToString(imagePath) ?? string.Empty;
                if (string.IsNullOrWhiteSpace(paths)) return new List<string>();

                var seps = new[] { ',', '|', ';' };
                var tokens = paths.Split(seps, StringSplitOptions.RemoveEmptyEntries)
                                  .Select(p => p.Trim())
                                  .Where(p => !string.IsNullOrEmpty(p) && !p.Equals("null", StringComparison.OrdinalIgnoreCase))
                                  .ToList();

                var resolved = new List<string>();
                foreach (var p in tokens)
                {
                    try
                    {
                        // Ensure app-relative path resolves correctly for both ~/ and / inputs
                        string candidate = p.StartsWith("~/") ? p : (p.StartsWith("/") ? "~" + p : p);
                        resolved.Add(ResolveUrl(candidate));
                    }
                    catch
                    {
                        resolved.Add(p);
                    }
                }
                return resolved;
            }
            catch
            {
                return new List<string>();
            }
        }
        #endregion
    }
}
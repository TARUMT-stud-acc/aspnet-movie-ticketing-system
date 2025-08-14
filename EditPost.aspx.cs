using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;

namespace MovieTicketingSystem
{
    public partial class EditPost : System.Web.UI.Page
    {
        private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\CinemaHub.mdf;Integrated Security=True";
        private int postID;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Get post ID from query string
                if (Request.QueryString["id"] != null && int.TryParse(Request.QueryString["id"], out postID))
                {
                    LoadPost(postID);
                }
                else
                {
                    ShowError("Invalid post ID.");
                }
            }
        }

        private void LoadPost(int postID)
        {
            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0)
                {
                    Response.Redirect("Login.aspx");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT p.PostID, p.Title, p.Content, p.ImagePath, p.AuthorID
                        FROM Posts p
                        WHERE p.PostID = @PostID AND p.AuthorID = @AuthorID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        PostTitleTextBox.Text = reader["Title"].ToString();
                        PostContentTextBox.Text = reader["Content"].ToString();

                        string imagePath = reader["ImagePath"].ToString();
                        if (!string.IsNullOrEmpty(imagePath))
                        {
                            CurrentImage.ImageUrl = imagePath;
                            CurrentImagePanel.Visible = true;
                        }
                        else
                        {
                            CurrentImagePanel.Visible = false;
                        }

                        // Load hashtags
                        LoadPostHashtags(postID);
                    }
                    else
                    {
                        ShowError("Post not found or you don't have permission to edit it.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError($"Error loading post: {ex.Message}");
            }
        }

        private void LoadPostHashtags(int postID)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT h.Hashtag
                        FROM Hashtags h
                        INNER JOIN PostHashtags ph ON h.HashtagID = ph.HashtagID
                        WHERE ph.PostID = @PostID
                        ORDER BY h.Hashtag";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@PostID", postID);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    var hashtags = new System.Text.StringBuilder();
                    while (reader.Read())
                    {
                        if (hashtags.Length > 0)
                            hashtags.Append(" ");
                        hashtags.Append("#" + reader["Hashtag"].ToString());
                    }

                    HashtagsTextBox.Text = hashtags.ToString();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading hashtags: {ex.Message}");
            }
        }

        protected void UpdatePostButton_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(PostTitleTextBox.Text.Trim()) ||
                string.IsNullOrEmpty(PostContentTextBox.Text.Trim()))
            {
                ShowError("Title and content are required.");
                return;
            }

            try
            {
                int currentUserID = GetCurrentUserID();
                if (currentUserID == 0)
                {
                    Response.Redirect("Login.aspx");
                    return;
                }

                if (Request.QueryString["id"] == null || !int.TryParse(Request.QueryString["id"], out postID))
                {
                    ShowError("Invalid post ID.");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Verify user owns the post
                    string checkQuery = "SELECT AuthorID FROM Posts WHERE PostID = @PostID";
                    SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                    checkCmd.Parameters.AddWithValue("@PostID", postID);

                    int authorID = Convert.ToInt32(checkCmd.ExecuteScalar());
                    if (authorID != currentUserID)
                    {
                        ShowError("You don't have permission to edit this post.");
                        return;
                    }

                    // Handle image
                    string imagePath = "";
                    if (NewImageFileUpload.HasFile)
                    {
                        imagePath = SaveImage(NewImageFileUpload.PostedFile);
                    }
                    else if (!RemoveImageCheckBox.Checked)
                    {
                        // Keep existing image
                        string existingImageQuery = "SELECT ImagePath FROM Posts WHERE PostID = @PostID";
                        SqlCommand imageCmd = new SqlCommand(existingImageQuery, conn);
                        imageCmd.Parameters.AddWithValue("@PostID", postID);
                        object result = imageCmd.ExecuteScalar();
                        if (result != DBNull.Value)
                        {
                            imagePath = result.ToString();
                        }
                    }

                    // Update post
                    string updateQuery = @"
                        UPDATE Posts 
                        SET Title = @Title, Content = @Content, ImagePath = @ImagePath
                        WHERE PostID = @PostID AND AuthorID = @AuthorID";

                    SqlCommand cmd = new SqlCommand(updateQuery, conn);
                    cmd.Parameters.AddWithValue("@Title", PostTitleTextBox.Text.Trim());
                    cmd.Parameters.AddWithValue("@Content", PostContentTextBox.Text.Trim());
                    cmd.Parameters.AddWithValue("@ImagePath", imagePath);
                    cmd.Parameters.AddWithValue("@PostID", postID);
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);

                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        // Update hashtags
                        UpdatePostHashtags(postID, HashtagsTextBox.Text.Trim());

                        ShowSuccess("Post updated successfully!");

                        // Redirect back to forum after a short delay
                        Response.AddHeader("Refresh", "2;url=Forum.aspx");
                    }
                    else
                    {
                        ShowError("Failed to update post.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError($"Error updating post: {ex.Message}");
            }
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

        private void UpdatePostHashtags(int postID, string hashtagsText)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Remove existing hashtag links
                    string deleteQuery = "DELETE FROM PostHashtags WHERE PostID = @PostID";
                    SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                    deleteCmd.Parameters.AddWithValue("@PostID", postID);
                    deleteCmd.ExecuteNonQuery();

                    // Process new hashtags
                    if (!string.IsNullOrEmpty(hashtagsText))
                    {
                        string[] hashtags = hashtagsText.Split(new char[] { ' ', ',', '#' }, StringSplitOptions.RemoveEmptyEntries)
                                                      .Where(h => h.StartsWith("#") || !h.StartsWith("#"))
                                                      .Select(h => h.StartsWith("#") ? h.Substring(1) : h)
                                                      .ToArray();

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
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating hashtags: {ex.Message}");
            }
        }

        protected void CancelButton_Click(object sender, EventArgs e)
        {
            Response.Redirect("Forum.aspx");
        }

        private void ShowError(string message)
        {
            ErrorLabel.Text = message;
            ErrorPanel.Visible = true;
            SuccessPanel.Visible = false;
        }

        private void ShowSuccess(string message)
        {
            SuccessLabel.Text = message;
            SuccessPanel.Visible = true;
            ErrorPanel.Visible = false;
        }

        private int GetCurrentUserID()
        {
            if (Session["UserID"] != null)
            {
                return Convert.ToInt32(Session["UserID"]);
            }
            return 0;
        }
    }
}
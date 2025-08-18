using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;

namespace MovieTicketingSystem
{
    public partial class CreatePost : System.Web.UI.Page
    {
        private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\MovieTicketingDB.mdf;Integrated Security=True";

        protected void Page_Load(object sender, EventArgs e)
        {
            // For demo purposes, we'll skip the login check
            // In a real application, you would check if user is logged in
            // if (Session["UserID"] == null)
            // {
            //     Response.Redirect("Login.aspx");
            // }
        }

        protected void SubmitPostButton_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(PostTitleTextBox.Text.Trim()) ||
                string.IsNullOrEmpty(PostContentTextBox.Text.Trim()))
            {
                // Show error message
                return;
            }

            try
            {
                int currentUserID = GetCurrentUserID();
                // For demo purposes, we'll skip the user ID check
                // if (currentUserID == 0)
                // {
                //     Response.Redirect("Login.aspx");
                //     return;
                // }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Insert post
                    string insertPostQuery = @"
                        INSERT INTO Posts (Title, Content, ImagePath, AuthorID, CreatedDate)
                        VALUES (@Title, @Content, @ImagePath, @AuthorID, @CreatedDate);
                        SELECT SCOPE_IDENTITY();";

                    SqlCommand cmd = new SqlCommand(insertPostQuery, conn);
                    cmd.Parameters.AddWithValue("@Title", PostTitleTextBox.Text.Trim());
                    cmd.Parameters.AddWithValue("@Content", PostContentTextBox.Text.Trim());
                    cmd.Parameters.AddWithValue("@AuthorID", currentUserID);
                    cmd.Parameters.AddWithValue("@CreatedDate", DateTime.Now);

                    // Handle image upload
                    string imagePath = "";
                    if (ImageFileUpload.HasFile)
                    {
                        imagePath = SaveImage(ImageFileUpload.PostedFile);
                    }
                    cmd.Parameters.AddWithValue("@ImagePath", imagePath);

                    int postID = Convert.ToInt32(cmd.ExecuteScalar());

                    // Process hashtags
                    ProcessHashtags(postID, HashtagsTextBox.Text.Trim());

                    // Show success message
                    SuccessPanel.Visible = true;
                    FormPanel.Visible = false;

                    // Clear form
                    PostTitleTextBox.Text = "";
                    PostContentTextBox.Text = "";
                    HashtagsTextBox.Text = "";

                    // Redirect back to forum after 3 seconds
                    // To this:
                    System.Web.UI.ScriptManager.RegisterStartupScript(Page, GetType(), "RedirectToForum",
    "setTimeout(function() { window.location.href = 'Forum.aspx'; }, 3000);", true);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error creating post: {ex.Message}");
                // Show error message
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

        private int GetCurrentUserID()
        {
            // For demo purposes, return a default user ID
            // In a real application, you would get this from Session
            if (Session["UserID"] != null)
            {
                return Convert.ToInt32(Session["UserID"]);
            }
            return 1; // Demo user ID
        }

        protected void BackToForumButton_Click(object sender, EventArgs e)
        {
            // Navigate back to Forum.aspx
            Response.Redirect("~/Forum.aspx");
        }
    }
}
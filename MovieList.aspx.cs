using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Data;
using System.Configuration;

namespace MovieTicketingSystem
{
    public partial class MovieList : System.Web.UI.Page
    {
        // Connection string from web.config
        private string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadMovies();
                LoadFilterOptions(); // Load dropdown options from database
            }
        }

        private IEnumerable<MovieItem> GetAllMovies()
        {
            List<MovieItem> movies = new List<MovieItem>();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    // Modified query to only show movies with future showtimes
                    string query = @"SELECT DISTINCT m.MovieID, m.Title, m.Genre, m.Duration, m.Rating, 
                                   m.PosterUrl, m.BannerUrl, m.ReleaseDate, m.Synopsis 
                                   FROM Movies m
                                   INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                                   WHERE m.MovieID IS NOT NULL 
                                   AND s.ShowtimeDate > @CurrentDateTime
                                   ORDER BY m.Title";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CurrentDateTime", DateTime.Now);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                movies.Add(new MovieItem
                                {
                                    MovieId = Convert.ToInt32(reader["MovieID"]),
                                    Title = reader["Title"]?.ToString() ?? "",
                                    Category = reader["Genre"]?.ToString() ?? "",
                                    Language = "English", // Default since not in your table
                                    Rating = reader["Rating"]?.ToString() ?? "",
                                    PosterUrl = reader["PosterUrl"]?.ToString() ?? "",
                                    BanUrl = reader["BannerUrl"]?.ToString() ?? "",
                                    Duration = reader["Duration"]?.ToString() ?? "",
                                    Synopsis = reader["Synopsis"]?.ToString() ?? "",
                                    ReleaseDate = reader["ReleaseDate"] != DBNull.Value ?
                                                Convert.ToDateTime(reader["ReleaseDate"]) : DateTime.MinValue
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the error (you might want to use a logging framework)
                System.Diagnostics.Debug.WriteLine("Error loading movies from database: " + ex.Message);
                // Store error in session
                Session["ErrorMessage"] = "Sorry, we cannot load the movies at the moment. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }

            return movies;
        }

        private void LoadFilterOptions()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Load Genres (Categories) - only for movies with future showtimes
                    LoadDropdownOptions(conn, @"SELECT DISTINCT m.Genre 
                                              FROM Movies m
                                              INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                                              WHERE m.Genre IS NOT NULL 
                                              AND s.ShowtimeDate > @CurrentDateTime
                                              ORDER BY m.Genre", ddlCategory);

                    // Load Ratings - only for movies with future showtimes
                    LoadDropdownOptions(conn, @"SELECT DISTINCT m.Rating 
                                              FROM Movies m
                                              INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                                              WHERE m.Rating IS NOT NULL 
                                              AND s.ShowtimeDate > @CurrentDateTime
                                              ORDER BY m.Rating", ddlLanguage);
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, we are unable to load filter options right now. Please try again later.";
                lblError.Visible = true;
                // Handle error - you might want to show a user-friendly message
                System.Diagnostics.Debug.WriteLine("Error loading filter options: " + ex.Message);
            }
        }

        private void LoadDropdownOptions(SqlConnection conn, string query, DropDownList dropdown)
        {
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@CurrentDateTime", DateTime.Now);

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    // Clear existing items except the default "All" option
                    if (dropdown.Items.Count > 1)
                    {
                        for (int i = dropdown.Items.Count - 1; i > 0; i--)
                        {
                            dropdown.Items.RemoveAt(i);
                        }
                    }

                    while (reader.Read())
                    {
                        string value = reader[0].ToString();
                        if (!string.IsNullOrEmpty(value))
                        {
                            dropdown.Items.Add(new ListItem(value, value));
                        }
                    }
                }
            }
        }

        // Event handlers for dropdown changes (AutoPostBack)
        protected void ddlCategory_SelectedIndexChanged(object sender, EventArgs e)
        {
            ApplyFilters();
        }

        protected void ddlLanguage_SelectedIndexChanged(object sender, EventArgs e)
        {
            ApplyFilters();
        }

        protected void ddlRating_SelectedIndexChanged(object sender, EventArgs e)
        {
            ApplyFilters();
        }

        protected void btnResetFilter_Click(object sender, EventArgs e)
        {
            // Reset all filter controls
            ddlCategory.SelectedIndex = 0;
            ddlLanguage.SelectedIndex = 0;

            // Load all movies (no filters, but still only future showtimes)
            LoadMovies();
        }

        private void ApplyFilters()
        {
            // Get current filter values
            string category = ddlCategory.SelectedValue;
            string rating = ddlLanguage.SelectedValue; // ddlLanguage is now used for rating

            // Get filtered movies from database
            var movies = GetFilteredMovies(category, rating);

            // Bind filtered results to repeater
            rptMovies.DataSource = movies;
            rptMovies.DataBind();
        }

        private IEnumerable<MovieItem> GetFilteredMovies(string category, string rating)
        {
            List<MovieItem> movies = new List<MovieItem>();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Build dynamic query based on filters - only movies with future showtimes
                    string query = @"SELECT DISTINCT m.MovieID, m.Title, m.Genre, m.Duration, m.Rating, 
                                   m.PosterUrl, m.BannerUrl, m.ReleaseDate, m.Synopsis 
                                   FROM Movies m
                                   INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                                   WHERE m.MovieID IS NOT NULL
                                   AND s.ShowtimeDate > @CurrentDateTime";

                    List<SqlParameter> parameters = new List<SqlParameter>();
                    parameters.Add(new SqlParameter("@CurrentDateTime", DateTime.Now));

                    if (!string.IsNullOrEmpty(category))
                    {
                        query += " AND m.Genre = @Genre";
                        parameters.Add(new SqlParameter("@Genre", category));
                    }

                    if (!string.IsNullOrEmpty(rating))
                    {
                        query += " AND m.Rating = @Rating";
                        parameters.Add(new SqlParameter("@Rating", rating));
                    }

                    query += " ORDER BY m.Title";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddRange(parameters.ToArray());

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                movies.Add(new MovieItem
                                {
                                    MovieId = Convert.ToInt32(reader["MovieID"]),
                                    Title = reader["Title"]?.ToString() ?? "",
                                    Category = reader["Genre"]?.ToString() ?? "",
                                    Language = "English", // Default since not in your table
                                    Rating = reader["Rating"]?.ToString() ?? "",
                                    PosterUrl = reader["PosterUrl"]?.ToString() ?? "",
                                    BanUrl = reader["BannerUrl"]?.ToString() ?? "",
                                    Duration = reader["Duration"]?.ToString() ?? "",
                                    Synopsis = reader["Synopsis"]?.ToString() ?? "",
                                    ReleaseDate = reader["ReleaseDate"] != DBNull.Value ?
                                                Convert.ToDateTime(reader["ReleaseDate"]) : DateTime.MinValue
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error filtering movies from database: " + ex.Message);
                Session["ErrorMessage"] = "Sorry, we cannot load the movies at the moment. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }

            return movies;
        }

        private void LoadMovies()
        {
            try
            {
                // Load all movies without filters (but still only future showtimes)
                var movies = GetAllMovies();
                rptMovies.DataSource = movies;
                rptMovies.DataBind();
            }
            catch (Exception ex)
            {
                // Handle error - you might want to display an error message to the user
                System.Diagnostics.Debug.WriteLine("Error loading movies: " + ex.Message);
                // You could also redirect to an error page or show a label with error message
                Session["ErrorMessage"] = "Sorry, we cannot load the movies at the moment. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
        }

        protected void rptMovies_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ViewDetails")
            {
                string movieId = e.CommandArgument.ToString();
                Response.Redirect("movieDetails.aspx?id=" + movieId);
            }
        }
    }

    // Renamed class to avoid conflicts with other Movie classes
    public class MovieItem
    {
        public int MovieId { get; set; }
        public string Title { get; set; }
        public string Category { get; set; } // Maps to Genre in database
        public string Language { get; set; } // Not in your table, using default
        public string Rating { get; set; }
        public string PosterUrl { get; set; }
        public string BanUrl { get; set; } // Maps to BannerUrl in database
        public string Duration { get; set; }
        public string Synopsis { get; set; }
        public DateTime ReleaseDate { get; set; }
    }
}
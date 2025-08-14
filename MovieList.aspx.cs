using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class MovieList : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadMovies();
            }
        }

        private IEnumerable<Movie> GetAllMovies()
        {
            // Example data - replace with your database query
            return new List<Movie>
        {
            new Movie { MovieId = 1, Title = "Avengers", Category = "Action", Language = "English", Rating = "PG-13", PosterUrl = "Image/advPos.jpg", BanUrl = "Image/advPos.jpg" , Duration="1h30m"},
            new Movie { MovieId = 2, Title = "Show What I Have", Category = "Comedy", Language = "Korean", Rating = "PG-13", PosterUrl = "Image/ivePos.jpeg", BanUrl = "Image/iveban.jpg" , Duration="1h30m"},
            new Movie { MovieId = 3, Title = "Journey", Category = "Drama", Language = "Chinese", Rating = "PG-13", PosterUrl = "Image/tokPos.jpg", BanUrl = "Image/iveban.jpg", Duration="1h30m" }
        };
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
            ddlRating.SelectedIndex = 0;

            // Load all movies (no filters)
            LoadMovies();
        }

        private void ApplyFilters()
        {
            // Get current filter values
            string category = ddlCategory.SelectedValue;
            string language = ddlLanguage.SelectedValue;
            string rating = ddlRating.SelectedValue;

            // Get all movies from your data source
            var movies = GetAllMovies();

            // Apply category filter
            if (!string.IsNullOrEmpty(category))
            {
                movies = movies.Where(m => m.Category.Equals(category, StringComparison.OrdinalIgnoreCase));
            }

            // Apply language filter
            if (!string.IsNullOrEmpty(language))
            {
                movies = movies.Where(m => m.Language.Equals(language, StringComparison.OrdinalIgnoreCase));
            }

            // Apply rating filter
            if (!string.IsNullOrEmpty(rating))
            {
                movies = movies.Where(m => m.Rating.Equals(rating, StringComparison.OrdinalIgnoreCase));
            }

            // Bind filtered results to repeater
            rptMovies.DataSource = movies.ToList();
            rptMovies.DataBind();
        }

        private void LoadMovies()
        {
            // Load all movies without filters
            var movies = GetAllMovies();
            rptMovies.DataSource = movies;
            rptMovies.DataBind();
        }

        protected void rptMovies_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ViewDetails")
            {
                string movieId = e.CommandArgument.ToString();
                Response.Redirect("movieDetails.aspx?id=" + movieId);
            }
        }

        public class Movie
        {
            public int MovieId { get; set; }
            public string Title { get; set; }
            public string Category { get; set; }
            public string Language { get; set; }
            public string Rating { get; set; }
            public string PosterUrl { get; set; }
            public string BanUrl { get; set; }
            public string Duration { get; set; }
        }
    }
}
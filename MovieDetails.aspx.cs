using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using static MovieTicketingSystem.MovieList;

namespace MovieTicketingSystem
{
    public partial class WebForm2 : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string idStr = Request.QueryString["id"];
                if (!string.IsNullOrEmpty(idStr))
                {
                    // Hardcoded movie list (same as MovieList.aspx)
                    List<Movie> movies = new List<Movie>
               {
            new Movie { MovieId = 1, Title = "Avengers", Category = "Action", Language = "English", Rating = "PG-13", PosterUrl = "Image/advPos.jpg", BanUrl = "Image/advPos.jpg" , Duration="1h30m"},
            new Movie { MovieId = 2, Title = "Show What I Have", Category = "Comedy", Language = "Korean", Rating = "PG-13", PosterUrl = "Image/ivePos.jpeg", BanUrl = "Image/iveban.jpg" , Duration="1h30m"},
            new Movie { MovieId = 3, Title = "Journey", Category = "Drama", Language = "Chinese", Rating = "PG-13", PosterUrl = "Image/tokPos.jpg", BanUrl = "Image/iveban.jpg", Duration="1h30m" }
        };

                    // Find the matching movie
                    if (!string.IsNullOrEmpty(idStr) && int.TryParse(idStr, out int id))
                    {
                        Movie selected = movies.FirstOrDefault(m => m.MovieId == id);
                        if (selected != null)
                        {
                            lblBannerTitle.Text = selected.Title;
                            bannerSection.Style["background-image"] = $"url('{selected.BanUrl}')";
                            lblBannerCategory.Text = selected.Category;
                            detailsPos.ImageUrl = selected.PosterUrl;
                            lblBannerLang.Text = selected.Language;
                            lblDur.Text = selected.Duration;
                            lblRating.Text = selected.Rating;
                        }
                    }
                }

                // Load show dates after loading movie details
                LoadShowDates();
            }
        }

        private void LoadShowDates()
        {
            // Create sample show dates (replace with your database logic)
            var showDates = new List<object>();
            for (int i = 0; i < 7; i++) // Show next 7 days
            {
                DateTime date = DateTime.Today.AddDays(i);
                showDates.Add(new
                {
                    ShowDate = date.ToString("yyyy-MM-dd"),
                    DayNumber = date.Day.ToString(),
                    MonthName = date.ToString("MMM").ToUpper(),
                    IsFirst = i == 0 // Mark the first date
                });
            }
            rptShowDates.DataSource = showDates;
            rptShowDates.DataBind();

            // Auto-select the first date (today) after binding
            AutoSelectFirstDate();
        }

        private void AutoSelectFirstDate()
        {
            if (rptShowDates.Items.Count > 0)
            {
                // Get the first date item
                RepeaterItem firstItem = rptShowDates.Items[0];
                LinkButton firstDateBtn = (LinkButton)firstItem.FindControl("btnDate");

                // Set it as selected
                firstDateBtn.CssClass = "date-item selected";

                // Store the first date
                string firstDate = DateTime.Today.ToString("yyyy-MM-dd");
                ViewState["SelectedDate"] = firstDate;

                // Show cinema and showtime section
                selectionSection.Style["display"] = "block";

                // Load cinemas
                LoadCinemas();
                ClearShowtimes();
            }
        }

        protected void rptShowDates_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                // Check if this is the first item (today's date)
                if (e.Item.ItemIndex == 0)
                {
                    LinkButton btnDate = (LinkButton)e.Item.FindControl("btnDate");
                    btnDate.CssClass = "date-item selected";
                }
            }
        }

        protected void rptShowDates_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectDate")
            {
                string selectedDate = e.CommandArgument.ToString();

                // Remove selected class from all date items
                foreach (RepeaterItem item in rptShowDates.Items)
                {
                    LinkButton btn = (LinkButton)item.FindControl("btnDate");
                    btn.CssClass = "date-item";
                }

                // Add selected class to clicked item
                LinkButton clickedBtn = (LinkButton)e.Item.FindControl("btnDate");
                clickedBtn.CssClass = "date-item selected";

                // Store selected date
                ViewState["SelectedDate"] = selectedDate;

                // Show cinema and showtime section
                selectionSection.Style["display"] = "block";

                // Load cinemas and clear previous selections
                LoadCinemas();
                ClearShowtimes();
            }
        }

        protected void rptCinemas_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectCinema")
            {
                string selectedCinemaId = e.CommandArgument.ToString();

                // Remove selected class from all cinema items
                foreach (RepeaterItem item in rptCinemas.Items)
                {
                    LinkButton btn = (LinkButton)item.FindControl("btnCinema");
                    btn.CssClass = "cinema-item";
                }

                // Add selected class to clicked item
                LinkButton clickedBtn = (LinkButton)e.Item.FindControl("btnCinema");
                clickedBtn.CssClass = "cinema-item selected";

                // Store selected cinema
                ViewState["SelectedCinemaId"] = selectedCinemaId;

                // Load showtimes for selected date and cinema
                string selectedDate = ViewState["SelectedDate"]?.ToString();
                if (!string.IsNullOrEmpty(selectedDate))
                {
                    LoadShowtimes(selectedDate, int.Parse(selectedCinemaId));
                }
            }
        }

        protected void rptShowtimes_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectShowtime")
            {
                string selectedShowtimeId = e.CommandArgument.ToString();

                // Remove selected class from all showtime items
                foreach (RepeaterItem item in rptShowtimes.Items)
                {
                    LinkButton btn = (LinkButton)item.FindControl("btnShowtime");
                    btn.CssClass = "showtime-item";
                }

                // Add selected class to clicked item
                LinkButton clickedBtn = (LinkButton)e.Item.FindControl("btnShowtime");
                clickedBtn.CssClass = "showtime-item selected";

                // Store selected showtime
                ViewState["SelectedShowtimeId"] = selectedShowtimeId;

                // Get movie ID from query string
                string movieId = Request.QueryString["id"];
                string selectedDate = ViewState["SelectedDate"]?.ToString();
                string selectedCinemaId = ViewState["SelectedCinemaId"]?.ToString();

                // Redirect to seat selection page with all necessary parameters
                Response.Redirect($"seatSelection.aspx?movieId={movieId}&date={selectedDate}&cinemaId={selectedCinemaId}&showtimeId={selectedShowtimeId}");
            }
        }

        private void LoadCinemas()
        {
            var cinemas = new List<object>
        {
            new { TheaterId = 1, TheaterName = "GSC Pavilion KL", Location = "Pavilion Kuala Lumpur" },
            new { TheaterId = 2, TheaterName = "TGV Sunway Pyramid", Location = "Sunway Pyramid" },
            new { TheaterId = 3, TheaterName = "GSC Mid Valley", Location = "Mid Valley Megamall" },
            new { TheaterId = 4, TheaterName = "TGV KLCC", Location = "Suria KLCC" }
        };

            rptCinemas.DataSource = cinemas;
            rptCinemas.DataBind();
        }

        private void LoadShowtimes(string selectedDate, int cinemaId)
        {
            var showtimes = new List<object>();

            if (cinemaId == 1) // GSC Pavilion KL
            {
                showtimes.AddRange(new[]
                {
                new { ShowtimeId = 1, ShowTime = "2:00 PM", Price = "15.00" },
                new { ShowtimeId = 2, ShowTime = "5:00 PM", Price = "18.00" },
                new { ShowtimeId = 3, ShowTime = "8:00 PM", Price = "20.00" },
                new { ShowtimeId = 4, ShowTime = "10:30 PM", Price = "18.00" }
            });
            }
            else if (cinemaId == 2) // TGV Sunway Pyramid
            {
                showtimes.AddRange(new[]
                {
                new { ShowtimeId = 5, ShowTime = "1:30 PM", Price = "14.00" },
                new { ShowtimeId = 6, ShowTime = "4:30 PM", Price = "17.00" },
                new { ShowtimeId = 7, ShowTime = "7:30 PM", Price = "19.00" },
                new { ShowtimeId = 8, ShowTime = "10:00 PM", Price = "17.00" }
            });
            }
            else if (cinemaId == 3) // GSC Mid Valley
            {
                showtimes.AddRange(new[]
                {
                new { ShowtimeId = 9, ShowTime = "12:00 PM", Price = "13.00" },
                new { ShowtimeId = 10, ShowTime = "3:00 PM", Price = "16.00" },
                new { ShowtimeId = 11, ShowTime = "6:00 PM", Price = "19.00" },
                new { ShowtimeId = 12, ShowTime = "9:00 PM", Price = "19.00" }
            });
            }
            else if (cinemaId == 4) // TGV KLCC
            {
                showtimes.AddRange(new[]
                {
                new { ShowtimeId = 13, ShowTime = "1:00 PM", Price = "16.00" },
                new { ShowtimeId = 14, ShowTime = "4:00 PM", Price = "19.00" },
                new { ShowtimeId = 15, ShowTime = "7:00 PM", Price = "22.00" },
                new { ShowtimeId = 16, ShowTime = "9:45 PM", Price = "20.00" }
            });
            }

            rptShowtimes.DataSource = showtimes;
            rptShowtimes.DataBind();
        }

        private void ClearShowtimes()
        {
            rptShowtimes.DataSource = null;
            rptShowtimes.DataBind();
        }
    }
}
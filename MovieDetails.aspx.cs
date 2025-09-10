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
    public partial class WebForm2 : System.Web.UI.Page
    {
        // Connection string from web.config
        private string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string idStr = Request.QueryString["id"];
                if (!string.IsNullOrEmpty(idStr) && int.TryParse(idStr, out int id))
                {
                    LoadMovieDetails(id);
                    // Load show dates for this specific movie with future showtimes only
                    LoadShowDates(id);
                }
            }
        }

        private void LoadMovieDetails(int movieId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"SELECT MovieID, Title, Genre, Duration, Rating, 
                                   PosterUrl, BannerUrl, Synopsis 
                                   FROM Movies 
                                   WHERE MovieID = @MovieID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@MovieID", movieId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                lblBannerTitle.Text = reader["Title"]?.ToString() ?? "";
                                lblBannerCategory.Text = reader["Genre"]?.ToString() ?? "";
                                lblBannerLang.Text = "English"; // Default language since not in database
                                lblDur.Text = (reader["Duration"]?.ToString() ?? "") + "Mins";
                                lblRating.Text = reader["Rating"]?.ToString() ?? "";
                                lblDesc.Text = reader["Synopsis"]?.ToString() ?? "";

                                string posterUrl = reader["PosterUrl"]?.ToString() ?? "";
                                string bannerUrl = reader["BannerUrl"]?.ToString() ?? "";

                                detailsPos.ImageUrl = posterUrl;
                                bannerSection.Style["background-image"] = $"url('{bannerUrl}')";

                                // You can also set the movie description if you have it
                                // movieDesc would need to be a server control (runat="server")
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
               
                // Handle error - you might want to show an error message
                System.Diagnostics.Debug.WriteLine("Error loading movie details: " + ex.Message);

                Session["ErrorMessage"] = "Sorry, we are unable to load movie details right now. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
        }

        private void LoadShowDates(int movieId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    // Get distinct dates that have future showtimes for this movie
                    // Updated query to join through Halls table
                    string query = @"SELECT DISTINCT CAST(s.ShowtimeDate AS DATE) as ShowDate
                                   FROM Showtimes s
                                   INNER JOIN Halls h ON s.HallID = h.HallID
                                   WHERE s.MovieID = @MovieID 
                                   AND s.ShowtimeDate > @CurrentDateTime
                                   ORDER BY CAST(s.ShowtimeDate AS DATE)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@MovieID", movieId);
                        cmd.Parameters.AddWithValue("@CurrentDateTime", DateTime.Now);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            var showDates = new List<object>();
                            int index = 0;

                            while (reader.Read())
                            {
                                DateTime date = Convert.ToDateTime(reader["ShowDate"]);
                                showDates.Add(new
                                {
                                    ShowDate = date.ToString("yyyy-MM-dd"),
                                    DayNumber = date.Day.ToString(),
                                    MonthName = date.ToString("MMM").ToUpper(),
                                    IsFirst = index == 0 // Mark the first date
                                });
                                index++;
                            }

                            rptShowDates.DataSource = showDates;
                            rptShowDates.DataBind();

                            // Auto-select the first date if there are any dates
                            if (showDates.Count > 0)
                            {
                                AutoSelectFirstDate();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
               
                System.Diagnostics.Debug.WriteLine("Error loading show dates: " + ex.Message);
                Session["ErrorMessage"] = "Sorry, we are unable to load show dates right now. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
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

                // Get the actual first date from the data
                var firstDateData = rptShowDates.DataSource as List<object>;
                if (firstDateData != null && firstDateData.Count > 0)
                {
                    var firstDate = ((dynamic)firstDateData[0]).ShowDate;
                    ViewState["SelectedDate"] = firstDate;

                    // Show cinema and showtime section
                    selectionSection.Style["display"] = "block";

                    // Load cinemas for this date and movie
                    string movieId = Request.QueryString["id"];
                    if (!string.IsNullOrEmpty(movieId))
                    {
                        LoadCinemas(firstDate, int.Parse(movieId));
                    }
                    ClearShowtimes();
                }
            }
        }

        protected void rptShowDates_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                // Check if this is the first item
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

                // Load cinemas for this date and movie
                string movieId = Request.QueryString["id"];
                if (!string.IsNullOrEmpty(movieId))
                {
                    LoadCinemas(selectedDate, int.Parse(movieId));
                }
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
                string movieId = Request.QueryString["id"];

                if (!string.IsNullOrEmpty(selectedDate) && !string.IsNullOrEmpty(movieId))
                {
                    LoadShowtimes(selectedDate, int.Parse(selectedCinemaId), int.Parse(movieId));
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

                // Get parameters for redirect
                string movieId = Request.QueryString["id"];


                // Redirect to seat selection page with all necessary parameters
                Response.Redirect($"seatSelection.aspx?showtimeId={selectedShowtimeId}");
            }
        }

        private void LoadCinemas(string selectedDate, int movieId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    // Updated query to join through Halls table to get cinemas
                    string query = @"SELECT DISTINCT c.CinemaID, c.Name, c.Location 
                                   FROM Cinemas c
                                   INNER JOIN Halls h ON c.CinemaID = h.CinemaID
                                   INNER JOIN Showtimes s ON h.HallID = s.HallID
                                   WHERE s.MovieID = @MovieID 
                                   AND CAST(s.ShowtimeDate AS DATE) = @SelectedDate
                                   AND s.ShowtimeDate > @CurrentDateTime
                                   ORDER BY c.Name";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@MovieID", movieId);
                        cmd.Parameters.AddWithValue("@SelectedDate", DateTime.Parse(selectedDate).Date);
                        cmd.Parameters.AddWithValue("@CurrentDateTime", DateTime.Now);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            var cinemas = new List<object>();
                            while (reader.Read())
                            {
                                cinemas.Add(new
                                {
                                    TheaterId = Convert.ToInt32(reader["CinemaID"]),
                                    TheaterName = reader["Name"]?.ToString() ?? "",
                                    Location = reader["Location"]?.ToString() ?? ""
                                });
                            }

                            rptCinemas.DataSource = cinemas;
                            rptCinemas.DataBind();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, we are unable to load cinemas right now. Please try again later.";
                lblError.Visible = true;
                System.Diagnostics.Debug.WriteLine("Error loading cinemas: " + ex.Message);
            }
        }

        private void LoadShowtimes(string selectedDate, int cinemaId, int movieId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    // Updated query to join through Halls table
                    string query = @"SELECT s.ShowtimeID, s.ShowtimeDate, s.Price, h.HallName
                                   FROM Showtimes s
                                   INNER JOIN Halls h ON s.HallID = h.HallID
                                   WHERE s.MovieID = @MovieID 
                                   AND h.CinemaID = @CinemaID 
                                   AND CAST(s.ShowtimeDate AS DATE) = @SelectedDate
                                   AND s.ShowtimeDate > @CurrentDateTime
                                   ORDER BY s.ShowtimeDate";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@MovieID", movieId);
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        cmd.Parameters.AddWithValue("@SelectedDate", DateTime.Parse(selectedDate).Date);
                        cmd.Parameters.AddWithValue("@CurrentDateTime", DateTime.Now);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            var showtimes = new List<object>();
                            while (reader.Read())
                            {
                                DateTime showDateTime = Convert.ToDateTime(reader["ShowtimeDate"]);
                                decimal price = Convert.ToDecimal(reader["Price"]);

                                showtimes.Add(new
                                {
                                    ShowtimeId = Convert.ToInt32(reader["ShowtimeID"]),
                                    ShowTime = showDateTime.ToString("h:mm tt"), // Format as "2:00 PM"
                                    Price = price.ToString("F2"), // Format as "15.00"
                                    HallName = reader["HallName"]?.ToString() ?? "" // Include hall name
                                });
                            }

                            rptShowtimes.DataSource = showtimes;
                            rptShowtimes.DataBind();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, we are unable to load show times right now. Please try again later.";
                lblError.Visible = true;
                System.Diagnostics.Debug.WriteLine("Error loading showtimes: " + ex.Message);
                // Clear showtimes if there's an error
                ClearShowtimes();
            }
        }

        private void ClearShowtimes()
        {
            rptShowtimes.DataSource = null;
            rptShowtimes.DataBind();
        }
    }
}
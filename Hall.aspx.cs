using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Linq;
using System.Web.Services;
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using System;
using System.IO;
using System.Web;

namespace MovieTicketingSystem
{
    public partial class Hall : System.Web.UI.Page
    {
        // Database connection string
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        // Properties for ViewState management
        public int SelectedCinemaID
        {
            get { return ViewState["SelectedCinemaID"] != null ? (int)ViewState["SelectedCinemaID"] : 1; }
            set { ViewState["SelectedCinemaID"] = value; }
        }

        public DateTime SelectedDate
        {
            get { return ViewState["SelectedDate"] != null ? (DateTime)ViewState["SelectedDate"] : GetMalaysiaTime().Date; }
            set { ViewState["SelectedDate"] = value; }
        }

        // Date type properties with Malaysia timezone
        public bool IsToday => SelectedDate.Date == GetMalaysiaTime().Date;
        public bool IsPastDate => SelectedDate.Date < GetMalaysiaTime().Date;
        public bool IsFuture => SelectedDate.Date > GetMalaysiaTime().Date;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    // Get query parameters with validation
                    if (int.TryParse(Request.QueryString["cinema"], out int cinemaId) && IsValidCinemaID(cinemaId))
                    {
                        SelectedCinemaID = cinemaId;
                    }
                    else
                    {
                        SelectedCinemaID = GetFirstCinemaID();
                    }

                    if (DateTime.TryParse(Request.QueryString["date"], out DateTime selectedDate))
                    {
                        // Validate date range (prevent too far past/future)
                        DateTime today = GetMalaysiaTime().Date;
                        if (selectedDate >= today.AddDays(-30) && selectedDate <= today.AddDays(90))
                        {
                            SelectedDate = selectedDate.Date;
                        }
                    }

                    LoadDateOptions();
                    LoadMovies();
                }

                LoadCinemaTabs();
                LoadHalls();

                // Handle edit modal postback
                HandleEditModalPostback();
                RegisterModalScripts();
            }
            catch (Exception ex)
            {
                LogError("Page_Load", ex);
                ShowUserFriendlyError("Sorry, we are unable to load the hall management page right now. Please try again later.");
                // Redirect to error page for critical errors
                Session["ErrorMessage"] = "Sorry, we are unable to load the hall management page right now. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        // Page-level error handling
        protected void Page_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();

            if (ex != null)
            {
                LogError("Page_Error", ex);

                // Clear the error
                Server.ClearError();

                // Set session error message and redirect to error page
                Session["ErrorMessage"] = "A system error occurred. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        private void RegisterModalScripts()
        {
            // Register script to ensure modals work after postbacks
            string modalScript = @"
        // Ensure global functions are available
        if (typeof window.openAddModal === 'undefined') {
            setTimeout(function() { 
                if (typeof initializeAfterPostback === 'function') {
                    initializeAfterPostback(); 
                }
            }, 100);
        }";

            ClientScript.RegisterStartupScript(this.GetType(), "ModalInit", modalScript, true);
        }

        #region Security and Validation

        private bool IsValidCinemaID(int cinemaId)
        {
            try
            {
                string query = "SELECT COUNT(*) FROM Cinemas WHERE CinemaID = @CinemaID";
                SqlParameter[] parameters = { new SqlParameter("@CinemaID", cinemaId) };
                object result = ExecuteScalar(query, parameters);
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return false;
            }
        }

        private void ValidateInput(string input, string parameterName, int maxLength = 255, bool allowEmpty = false)
        {
            if (!allowEmpty && string.IsNullOrWhiteSpace(input))
            {
                throw new ArgumentException($"{parameterName} cannot be empty");
            }

            if (input != null && input.Length > maxLength)
            {
                throw new ArgumentException($"{parameterName} exceeds maximum length of {maxLength}");
            }

            // Basic XSS prevention
            if (input != null && (input.Contains("<script") || input.Contains("javascript:") || input.Contains("onload=")))
            {
                throw new ArgumentException($"Invalid characters detected in {parameterName}");
            }
        }


        #endregion

        #region Database Seeding

        private void CreateHallsIfNeeded()
        {
            string checkHallsQuery = "SELECT COUNT(*) FROM Halls";
            object hallsCount = ExecuteScalar(checkHallsQuery);

            if (Convert.ToInt32(hallsCount) == 0)
            {
                string getCinemaIds = "SELECT CinemaID FROM Cinemas ORDER BY CinemaID";
                DataTable cinemas = ExecuteQuery(getCinemaIds);

                foreach (DataRow cinema in cinemas.Rows)
                {
                    int cinemaId = Convert.ToInt32(cinema["CinemaID"]);

                    for (int i = 1; i <= 4; i++)
                    {
                        string insertHall = @"
                            INSERT INTO Halls (CinemaID, HallName, HallStatus, HallNotes) 
                            VALUES (@CinemaID, @HallName, 'Available', '')";

                        SqlParameter[] hallParams = {
                            new SqlParameter("@CinemaID", cinemaId),
                            new SqlParameter("@HallName", "Hall " + i.ToString())
                        };

                        ExecuteNonQuery(insertHall, hallParams);
                    }
                }
            }
        }

        private void CreateSampleShowtimes()
        {
            string checkShowtimesQuery = "SELECT COUNT(*) FROM Showtimes";
            object showtimesCount = ExecuteScalar(checkShowtimesQuery);

            if (Convert.ToInt32(showtimesCount) == 0)
            {
                string getHallIds = "SELECT HallID FROM Halls ORDER BY HallID";
                DataTable halls = ExecuteQuery(getHallIds);

                string getMovieIds = "SELECT MovieID, Duration FROM Movies ORDER BY MovieID";
                DataTable movies = ExecuteQuery(getMovieIds);

                if (halls.Rows.Count > 0 && movies.Rows.Count > 0)
                {
                    DateTime baseDate = GetMalaysiaTime().Date;
                    Random rand = new Random();

                    for (int dayOffset = -5; dayOffset <= 10; dayOffset++)
                    {
                        DateTime showtimeDate = baseDate.AddDays(dayOffset);

                        foreach (DataRow hall in halls.Rows)
                        {
                            int hallId = Convert.ToInt32(hall["HallID"]);
                            int showtimeCount = rand.Next(1, 4);

                            for (int s = 0; s < showtimeCount; s++)
                            {
                                DataRow randomMovie = movies.Rows[rand.Next(movies.Rows.Count)];
                                int movieId = Convert.ToInt32(randomMovie["MovieID"]);
                                int duration = Convert.ToInt32(randomMovie["Duration"]);

                                int hour = rand.Next(10, 22);
                                int minute = rand.Next(0, 4) * 15;

                                DateTime showtimeDateTime = showtimeDate.AddHours(hour).AddMinutes(minute);
                                decimal price = (decimal)(15.00 + rand.NextDouble() * 15.00);

                                if (!HasTimeConflictForSeeding(hallId, showtimeDateTime, duration))
                                {
                                    string insertShowtime = @"
                                        INSERT INTO Showtimes (MovieID, HallID, ShowtimeDate, Price) 
                                        VALUES (@MovieID, @HallID, @ShowtimeDate, @Price)";

                                    SqlParameter[] showtimeParams = {
                                        new SqlParameter("@MovieID", movieId),
                                        new SqlParameter("@HallID", hallId),
                                        new SqlParameter("@ShowtimeDate", showtimeDateTime),
                                        new SqlParameter("@Price", Math.Round(price, 2))
                                    };

                                    ExecuteNonQuery(insertShowtime, showtimeParams);
                                }
                            }
                        }
                    }
                }
            }
        }

        private bool HasTimeConflictForSeeding(int hallId, DateTime startTime, int duration)
        {
            try
            {
                DateTime endTime = startTime.AddMinutes(duration + 30);

                string conflictQuery = @"
                    SELECT COUNT(*) FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND s.ShowtimeDate < @EndTime
                    AND DATEADD(MINUTE, m.Duration + 30, s.ShowtimeDate) > @StartTime";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", startTime.Date),
                    new SqlParameter("@StartTime", startTime),
                    new SqlParameter("@EndTime", endTime)
                };

                object result = ExecuteScalar(conflictQuery, parameters);
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return true;
            }
        }

        #endregion

        #region Date and Time Helper Methods

        private DateTime GetMalaysiaTime()
        {
            try
            {
                TimeZoneInfo malaysiaTimeZone = TimeZoneInfo.FindSystemTimeZoneById("Singapore Standard Time");
                return TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, malaysiaTimeZone);
            }
            catch
            {
                return DateTime.UtcNow.AddHours(8);
            }
        }

        private bool IsCurrentlyShowing(int hallId, DateTime date)
        {
            DateTime malaysiaTime = GetMalaysiaTime();

            try
            {
                string query = @"
                    SELECT COUNT(*) FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND s.ShowtimeDate <= @CurrentTime
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) > @CurrentTime";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                object result = ExecuteScalar(query, parameters);
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return false;
            }
        }

        private bool WasRecentlyShowing(int hallId, DateTime date)
        {
            DateTime malaysiaTime = GetMalaysiaTime();
            DateTime thirtyMinutesAgo = malaysiaTime.AddMinutes(-30);

            try
            {
                string query = @"
                    SELECT COUNT(*) FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) > @ThirtyMinutesAgo
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) <= @CurrentTime";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@ThirtyMinutesAgo", thirtyMinutesAgo),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                object result = ExecuteScalar(query, parameters);
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return false;
            }
        }

        private bool IsHallInMaintenanceOrCleaning(int hallId, DateTime date)
        {
            try
            {
                // Check if hall status is manually set to Maintenance or Cleaning for future dates
                string query = "SELECT HallStatus FROM Halls WHERE HallID = @HallID";
                SqlParameter[] parameters = { new SqlParameter("@HallID", hallId) };

                object result = ExecuteScalar(query, parameters);
                if (result != null)
                {
                    string status = result.ToString();
                    return status.Equals("Maintenance", StringComparison.OrdinalIgnoreCase) ||
                           status.Equals("Cleaning", StringComparison.OrdinalIgnoreCase);
                }

                return false;
            }
            catch
            {
                return false;
            }
        }

        #endregion

        #region Data Loading Methods

        private void LoadDateOptions()
        {
            DateTime today = GetMalaysiaTime().Date;
            txtSelectedDate.Text = SelectedDate.ToString("yyyy-MM-dd");

            DateTime minDate = today.AddDays(-30);
            DateTime maxDate = today.AddDays(90);

            txtSelectedDate.Attributes["min"] = minDate.ToString("yyyy-MM-dd");
            txtSelectedDate.Attributes["max"] = maxDate.ToString("yyyy-MM-dd");
        }

        private void LoadCinemaTabs()
        {
            try
            {
                string query = "SELECT CinemaID, Name FROM Cinemas ORDER BY Name";
                DataTable dt = ExecuteQuery(query);

                rptCinemaTabs.DataSource = dt;
                rptCinemaTabs.DataBind();
            }
            catch (Exception ex)
            {
                LogError("LoadCinemaTabs", ex);
                ShowMessage("Sorry, we are unable to load cinemas right now. Please try again later.", false);
            }
        }

        private void LoadMovies()
        {
            try
            {
                string query = "SELECT MovieID, Title, Duration FROM Movies WHERE ReleaseDate <= @CurrentDate ORDER BY Title";
                SqlParameter[] parameters = { new SqlParameter("@CurrentDate", GetMalaysiaTime().Date) };
                DataTable dt = ExecuteQuery(query, parameters);

                ddlMovieSelect.Items.Clear();
                ddlMovieSelect.Items.Add(new ListItem("-- Select a Movie --", ""));

                foreach (DataRow row in dt.Rows)
                {
                    string title = row["Title"].ToString();
                    int duration = Convert.ToInt32(row["Duration"]);
                    string text = $"{title} ({duration} mins)";

                    ListItem item = new ListItem(text, row["MovieID"].ToString());
                    item.Attributes.Add("data-duration", duration.ToString());
                    ddlMovieSelect.Items.Add(item);
                }
            }
            catch (Exception ex)
            {
                LogError("LoadMovies", ex);
                ShowMessage("Sorry, we are unable to load movies right now. Please try again later.", false);
            }
        }

        private void LoadHalls()
        {
            try
            {
                string query = @"
            SELECT h.HallID, h.CinemaID, h.HallName, h.HallStatus, h.HallNotes,
                   c.Name as CinemaName
            FROM Halls h
            INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
            WHERE h.CinemaID = @CinemaID
            ORDER BY h.HallName";

                SqlParameter[] parameters = { new SqlParameter("@CinemaID", SelectedCinemaID) };
                DataTable dt = ExecuteQuery(query, parameters);

                dt.Columns.Add("CalculatedStatus", typeof(string));
                dt.Columns.Add("CalculatedNotes", typeof(string));
                dt.Columns.Add("ShowtimeCount", typeof(int));
                dt.Columns.Add("CurrentShowtime", typeof(string));

                foreach (DataRow row in dt.Rows)
                {
                    int hallId = Convert.ToInt32(row["HallID"]);
                    string hallStatus = row["HallStatus"].ToString();
                    int showtimeCount = GetShowtimesCountForDate(hallId, SelectedDate);

                    row["CalculatedStatus"] = CalculateHallStatusForDate(hallId, hallStatus, SelectedDate);
                    row["CalculatedNotes"] = CalculateHallNotesForDate(hallId, SelectedDate);
                    row["ShowtimeCount"] = showtimeCount;
                    row["CurrentShowtime"] = GetCurrentShowtimeForHall(hallId, SelectedDate);
                }

                rptHalls.DataSource = dt;
                rptHalls.DataBind();
            }
            catch (Exception ex)
            {
                LogError("LoadHalls", ex);
                ShowMessage("Sorry, we are unable to load halls right now. Please try again later.", false);
            }
        }

        private int GetFirstCinemaID()
        {
            try
            {
                string query = "SELECT TOP 1 CinemaID FROM Cinemas ORDER BY CinemaID ASC"; // FIXED: Consistent ordering
                object result = ExecuteScalar(query);
                return result != null ? Convert.ToInt32(result) : 1;
            }
            catch
            {
                return 1;
            }
        }


        #endregion

        #region Status Calculation Methods

        private string CalculateHallStatusForDate(int hallId, string hallStatus, DateTime selectedDate)
        {
            DateTime todayMalaysia = GetMalaysiaTime().Date;

            // For TODAY - use real-time status calculation
            if (selectedDate.Date == todayMalaysia)
            {
                if (hallStatus.Equals("Maintenance", StringComparison.OrdinalIgnoreCase))
                    return "maintenance";
                if (hallStatus.Equals("Cleaning", StringComparison.OrdinalIgnoreCase))
                    return "cleaning";
                if (IsCurrentlyShowing(hallId, selectedDate))
                    return "occupied";
                if (WasRecentlyShowing(hallId, selectedDate))
                    return "cleaning";
                return "available";
            }

            // For PAST dates
            if (selectedDate.Date < todayMalaysia)
                return "past-date";

            // FIXED REQUIREMENT 3: For FUTURE dates - always show as "available" unless manually set to maintenance/cleaning
            if (selectedDate.Date > todayMalaysia)
            {
                if (hallStatus.Equals("Maintenance", StringComparison.OrdinalIgnoreCase))
                    return "maintenance";
                if (hallStatus.Equals("Cleaning", StringComparison.OrdinalIgnoreCase))
                    return "cleaning";

                // FIXED: Future halls with showtimes should still show as "available", not "occupied"
                return "available";
            }

            return "available";
        }

        private bool HasScheduledMaintenance(int hallId, DateTime date)
        {
            try
            {
                string query = "SELECT HallStatus FROM Halls WHERE HallID = @HallID";
                SqlParameter[] parameters = { new SqlParameter("@HallID", hallId) };

                object result = ExecuteScalar(query, parameters);
                if (result != null)
                {
                    return result.ToString().Equals("Maintenance", StringComparison.OrdinalIgnoreCase);
                }

                return false;
            }
            catch
            {
                return false;
            }
        }

        private bool HasScheduledCleaning(int hallId, DateTime date)
        {
            try
            {
                string query = "SELECT HallStatus FROM Halls WHERE HallID = @HallID";
                SqlParameter[] parameters = { new SqlParameter("@HallID", hallId) };

                object result = ExecuteScalar(query, parameters);
                if (result != null)
                {
                    return result.ToString().Equals("Cleaning", StringComparison.OrdinalIgnoreCase);
                }

                return false;
            }
            catch
            {
                return false;
            }
        }

        private string CalculateHallNotesForDate(int hallId, DateTime selectedDate)
        {
            DateTime todayMalaysia = GetMalaysiaTime().Date;
            int showtimesCount = GetShowtimesCountForDate(hallId, selectedDate);

            // For past dates
            if (selectedDate.Date < todayMalaysia)
            {
                return showtimesCount > 0 ? $"{showtimesCount} shows were scheduled" : "No shows were scheduled";
            }

            // For today - real-time notes
            if (selectedDate.Date == todayMalaysia)
            {
                if (IsCurrentlyShowing(hallId, selectedDate))
                {
                    var currentShow = GetCurrentShowDetails(hallId, selectedDate);
                    if (currentShow != null)
                    {
                        return $"Currently screening: {currentShow["Title"]} until {currentShow["EndTime"]}";
                    }
                }
                else if (WasRecentlyShowing(hallId, selectedDate))
                {
                    var recentShow = GetRecentShowDetails(hallId, selectedDate);
                    if (recentShow != null)
                    {
                        return $"Cleaning after screening: {recentShow["Title"]} (ended at {recentShow["EndTime"]})";
                    }
                }
                else if (showtimesCount > 0)
                {
                    var nextShow = GetNextShowDetails(hallId, selectedDate);
                    if (nextShow != null)
                    {
                        return $"Next show: {nextShow["Title"]} at {nextShow["StartTime"]}";
                    }
                    return $"{showtimesCount} shows scheduled today";
                }

                return "Available for booking";
            }

            // For future dates
            if (selectedDate.Date > todayMalaysia)
            {
                return showtimesCount > 0 ? $"Scheduled: {showtimesCount} shows" : "No shows scheduled";
            }

            return "Available for booking";
        }

        private Dictionary<string, string> GetCurrentShowDetails(int hallId, DateTime date)
        {
            try
            {
                DateTime malaysiaTime = GetMalaysiaTime();

                string query = @"
                    SELECT m.Title, 
                           s.ShowtimeDate,
                           m.Duration
                    FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND s.ShowtimeDate <= @CurrentTime
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) > @CurrentTime";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                DataTable dt = ExecuteQuery(query, parameters);
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    DateTime showTime = Convert.ToDateTime(row["ShowtimeDate"]);
                    int duration = Convert.ToInt32(row["Duration"]);
                    DateTime endTime = showTime.AddMinutes(duration);

                    return new Dictionary<string, string>
                    {
                        ["Title"] = row["Title"].ToString(),
                        ["StartTime"] = showTime.ToString("h:mm tt"),
                        ["EndTime"] = endTime.ToString("h:mm tt")
                    };
                }
            }
            catch (Exception ex)
            {
                LogError("GetCurrentShowDetails", ex);
            }
            return null;
        }

        private Dictionary<string, string> GetRecentShowDetails(int hallId, DateTime date)
        {
            try
            {
                DateTime malaysiaTime = GetMalaysiaTime();
                DateTime thirtyMinutesAgo = malaysiaTime.AddMinutes(-30);

                string query = @"
                    SELECT m.Title, 
                           s.ShowtimeDate,
                           m.Duration
                    FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) > @ThirtyMinutesAgo
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) <= @CurrentTime
                    ORDER BY s.ShowtimeDate DESC";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@ThirtyMinutesAgo", thirtyMinutesAgo),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                DataTable dt = ExecuteQuery(query, parameters);
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    DateTime showTime = Convert.ToDateTime(row["ShowtimeDate"]);
                    int duration = Convert.ToInt32(row["Duration"]);
                    DateTime endTime = showTime.AddMinutes(duration);

                    return new Dictionary<string, string>
                    {
                        ["Title"] = row["Title"].ToString(),
                        ["EndTime"] = endTime.ToString("h:mm tt")
                    };
                }
            }
            catch (Exception ex)
            {
                LogError("GetRecentShowDetails", ex);
            }
            return null;
        }

        private Dictionary<string, string> GetNextShowDetails(int hallId, DateTime date)
        {
            try
            {
                DateTime malaysiaTime = GetMalaysiaTime();

                string query = @"
                    SELECT TOP 1 m.Title, 
                           s.ShowtimeDate
                    FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND s.ShowtimeDate > @CurrentTime
                    ORDER BY s.ShowtimeDate";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                DataTable dt = ExecuteQuery(query, parameters);
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    DateTime showTime = Convert.ToDateTime(row["ShowtimeDate"]);

                    return new Dictionary<string, string>
                    {
                        ["Title"] = row["Title"].ToString(),
                        ["StartTime"] = showTime.ToString("h:mm tt")
                    };
                }
            }
            catch (Exception ex)
            {
                LogError("GetNextShowDetails", ex);
            }
            return null;
        }

        private int GetShowtimesCountForDate(int hallId, DateTime date)
        {
            try
            {
                string query = @"
                    SELECT COUNT(*) FROM Showtimes 
                    WHERE HallID = @HallID AND CAST(ShowtimeDate AS DATE) = @Date";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date)
                };

                object result = ExecuteScalar(query, parameters);
                return Convert.ToInt32(result);
            }
            catch
            {
                return 0;
            }
        }

        private string GetCurrentShowtimeForHall(int hallId, DateTime date)
        {
            if (date.Date != GetMalaysiaTime().Date) return null;

            try
            {
                DateTime malaysiaTime = GetMalaysiaTime();

                string query = @"
                    SELECT s.ShowtimeID, s.ShowtimeDate, s.Price, m.Title, m.Genre, m.Duration
                    FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID 
                    AND CAST(s.ShowtimeDate AS DATE) = @Date
                    AND s.ShowtimeDate <= @CurrentTime
                    AND DATEADD(MINUTE, m.Duration, s.ShowtimeDate) > @CurrentTime";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@CurrentTime", malaysiaTime)
                };

                DataTable dt = ExecuteQuery(query, parameters);
                return SerializeShowtimes(dt);
            }
            catch
            {
                return null;
            }
        }

        private string SerializeShowtimes(DataTable dt)
        {
            try
            {
                StringBuilder json = new StringBuilder();
                json.Append("[");

                for (int i = 0; i < dt.Rows.Count; i++)
                {
                    DataRow row = dt.Rows[i];
                    DateTime showTime = Convert.ToDateTime(row["ShowtimeDate"]);
                    int duration = Convert.ToInt32(row["Duration"]);
                    DateTime endTime = showTime.AddMinutes(duration);

                    if (i > 0) json.Append(",");

                    json.Append("{");
                    json.Append($"\"ShowtimeID\":{row["ShowtimeID"]}");
                    json.Append($",\"Title\":\"{EscapeJsonString(row["Title"].ToString())}\"");
                    json.Append($",\"Genre\":\"{EscapeJsonString(row["Genre"].ToString())}\"");
                    json.Append($",\"StartTime\":\"{showTime:h:mm tt}\"");
                    json.Append($",\"EndTime\":\"{endTime:h:mm tt}\"");
                    json.Append($",\"StartTime24\":\"{showTime:HH:mm}\"");
                    json.Append("}");
                }

                json.Append("]");
                return json.ToString();
            }
            catch
            {
                return "[]";
            }
        }

        private string EscapeJsonString(string input)
        {
            if (string.IsNullOrEmpty(input)) return "";
            return input.Replace("\"", "\\\"").Replace("\r", "\\r").Replace("\n", "\\n");
        }

        #endregion

        #region Event Handlers

        protected void txtSelectedDate_TextChanged(object sender, EventArgs e)
        {
            try
            {
                if (DateTime.TryParse(txtSelectedDate.Text, out DateTime newDate))
                {
                    // Validate date range
                    DateTime today = GetMalaysiaTime().Date;
                    if (newDate >= today.AddDays(-30) && newDate <= today.AddDays(90))
                    {
                        SelectedDate = newDate.Date;
                        LoadHalls();
                    }
                    else
                    {
                        ShowMessage("Please select a date within the valid range.", false);
                        txtSelectedDate.Text = SelectedDate.ToString("yyyy-MM-dd");
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("txtSelectedDate_TextChanged", ex);
                ShowMessage("Sorry, we are unable to update the date right now. Please try again later.", false);
            }
        }

        protected void lnkCinemaTab_Command(object sender, CommandEventArgs e)
        {
            try
            {
                if (int.TryParse(e.CommandArgument.ToString(), out int cinemaId) && IsValidCinemaID(cinemaId))
                {
                    SelectedCinemaID = cinemaId;
                    LoadHalls();

                    string newUrl = $"Hall.aspx?cinema={cinemaId}&date={SelectedDate:yyyy-MM-dd}";
                    Response.Redirect(newUrl, false);
                }
                else
                {
                    ShowMessage("Invalid cinema selection.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("lnkCinemaTab_Command", ex);
                ShowMessage("Sorry, we are unable to change cinema right now. Please try again later.", false);
            }
        }

        protected void btnEditHall_Command(object sender, CommandEventArgs e)
        {
            try
            {
                if (int.TryParse(e.CommandArgument.ToString(), out int hallId))
                {
                    LoadHallDataForEditing(hallId);
                }
                else
                {
                    ShowMessage("Invalid hall selection.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("btnEditHall_Command", ex);
                ShowMessage("Sorry, we are unable to load hall data right now. Please try again later.", false);
            }
        }

        protected void btnSaveHall_Click(object sender, EventArgs e)
        {
            try
            {
                if (!Page.IsValid) return;

                string mode = hdnModalMode.Value;
                string hallName = txtHallName.Text.Trim();
                string hallNotes = txtHallNotes.Text.Trim();
                string hallStatus = ddlHallStatus.SelectedValue;

                ValidateInput(hallName, "Hall Name", 50, false);
                ValidateInput(hallNotes, "Hall Notes", 255, true);

                if (!Regex.IsMatch(hallName, @"^[a-zA-Z0-9\s\-]{1,50}$"))
                {
                    ShowMessage("Hall name can only contain letters, numbers, spaces, and hyphens.", false);
                    return;
                }

                bool success = false;

                if (mode == "add")
                {
                    if (HallNameExists(SelectedCinemaID, hallName))
                    {
                        ShowMessage("A hall with this name already exists in this cinema.", false);
                        return;
                    }
                    success = CreateHall(SelectedCinemaID, hallName, hallNotes);
                }
                else if (mode == "edit" && int.TryParse(hdnHallID.Value, out int hallId))
                {
                    if (HallNameExists(SelectedCinemaID, hallName, hallId))
                    {
                        ShowMessage("A hall with this name already exists in this cinema.", false);
                        return;
                    }

                    success = UpdateHall(hallId, hallName, hallNotes, !string.IsNullOrEmpty(hallStatus) ? hallStatus : "Available");
                }

                if (success)
                {
                    ShowMessage(mode == "add" ? "Hall created successfully!" : "Hall updated successfully!", true);
                    LoadHalls();
                    ClearModalFields();
                }
                else
                {
                    ShowMessage("Failed to save hall. Please try again.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("btnSaveHall_Click", ex);
                ShowMessage("Sorry, we are unable to save the hall right now. Please try again later.", false);
            }
        }

        protected void btnDeleteHall_Click(object sender, EventArgs e)
        {
            try
            {
                if (int.TryParse(hdnHallID.Value, out int hallId))
                {
                    bool success = DeleteHall(hallId);

                    if (success)
                    {
                        ShowMessage("Hall deleted successfully!", true);
                        LoadHalls();
                        ClearModalFields();
                    }
                    else
                    {
                        ShowMessage("Failed to delete hall. It may have scheduled showtimes or bookings.", false);
                    }
                }
                else
                {
                    ShowMessage("Invalid hall selection.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("btnDeleteHall_Click", ex);
                ShowMessage("Sorry, we are unable to delete the hall right now. Please try again later.", false);
            }
        }

        protected void btnAssignMovie_Click(object sender, EventArgs e)
        {
            try
            {
                if (!Page.IsValid)
                {
                    ShowMessage("Please fix validation errors.", false);
                    return;
                }

                if (!int.TryParse(hdnAssignHallID.Value, out int hallId))
                {
                    ShowMessage("Invalid hall selection.", false);
                    return;
                }

                if (!int.TryParse(ddlMovieSelect.SelectedValue, out int movieId))
                {
                    ShowMessage("Please select a movie.", false);
                    return;
                }

                if (!TimeSpan.TryParse(txtStartTime.Text, out TimeSpan startTime))
                {
                    ShowMessage("Please enter a valid start time.", false);
                    return;
                }

                if (!decimal.TryParse(txtPrice.Text, out decimal price) || price <= 0 || price > 999.99m)
                {
                    ShowMessage("Please enter a valid price between RM 0.01 and RM 999.99.", false);
                    return;
                }

                DateTime showtimeDate = SelectedDate.Date.Add(startTime);
                DateTime malaysiaTime = GetMalaysiaTime();

                // Allow assignment for today and future dates, but not for past times on today
                if (SelectedDate.Date == malaysiaTime.Date && showtimeDate < malaysiaTime)
                {
                    ShowMessage("Cannot assign movies to past times today.", false);
                    return;
                }

                // Don't allow assignment to past dates
                if (SelectedDate.Date < malaysiaTime.Date)
                {
                    ShowMessage("Cannot assign movies to past dates.", false);
                    return;
                }

                // Validate hall exists and belongs to selected cinema
                if (!ValidateHallOwnership(hallId, SelectedCinemaID))
                {
                    ShowMessage("Invalid hall selection.", false);
                    return;
                }

                // Check for time conflicts
                if (HasTimeConflictForAssignment(hallId, showtimeDate, movieId))
                {
                    ShowMessage("Time slot conflicts with existing showtime or cleaning period.", false);
                    return;
                }

                bool success = AssignMovieToHall(hallId, movieId, showtimeDate, price);

                if (success)
                {
                    ShowMessage("Movie assigned successfully!", true);
                    LoadHalls();
                    ClearAssignModalFields();
                }
                else
                {
                    ShowMessage("Failed to assign movie. Please try again.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("btnAssignMovie_Click", ex);
                ShowMessage("Sorry, we are unable to assign the movie right now. Please try again later.", false);
            }
        }

        private void HandleEditModalPostback()
        {
            string eventTarget = Request["__EVENTTARGET"] ?? "";
            string eventArgument = Request["__EVENTARGUMENT"] ?? "";

            // Debug logging
            System.Diagnostics.Debug.WriteLine($"EventTarget: {eventTarget}, EventArgument: {eventArgument}");

            // Handle direct edit command from JavaScript
            if (eventArgument.StartsWith("edit_"))
            {
                string hallIdStr = eventArgument.Replace("edit_", "");
                if (int.TryParse(hallIdStr, out int hallId))
                {
                    LoadHallDataForEditing(hallId);
                }
            }
            // Handle LinkButton postback as fallback
            else if (!string.IsNullOrEmpty(eventTarget) && eventTarget.Contains("btnEditHall"))
            {
                // Extract hall ID from the control that triggered the postback
                string controlId = eventTarget;
                // This is a fallback - the primary method should be through eventArgument
                System.Diagnostics.Debug.WriteLine($"LinkButton edit triggered: {controlId}");
            }
        }

        #endregion

        #region CRUD Operations

        private bool ValidateHallOwnership(int hallId, int cinemaId)
        {
            try
            {
                string query = "SELECT COUNT(*) FROM Halls WHERE HallID = @HallID AND CinemaID = @CinemaID";
                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@CinemaID", cinemaId)
                };

                object result = ExecuteScalar(query, parameters);
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return false;
            }
        }

        private bool HallNameExists(int cinemaId, string hallName, int excludeHallId = 0)
        {
            try
            {
                string query = "SELECT COUNT(*) FROM Halls WHERE CinemaID = @CinemaID AND HallName = @HallName";
                List<SqlParameter> parameters = new List<SqlParameter>
                {
                    new SqlParameter("@CinemaID", cinemaId),
                    new SqlParameter("@HallName", hallName)
                };

                if (excludeHallId > 0)
                {
                    query += " AND HallID != @ExcludeHallID";
                    parameters.Add(new SqlParameter("@ExcludeHallID", excludeHallId));
                }

                object result = ExecuteScalar(query, parameters.ToArray());
                return Convert.ToInt32(result) > 0;
            }
            catch
            {
                return false;
            }
        }

        private bool CreateHall(int cinemaId, string hallName, string hallNotes)
        {
            try
            {
                string query = @"
                    INSERT INTO Halls (CinemaID, HallName, HallStatus, HallNotes)
                    VALUES (@CinemaID, @HallName, 'Available', @HallNotes)";

                SqlParameter[] parameters = {
                    new SqlParameter("@CinemaID", cinemaId),
                    new SqlParameter("@HallName", hallName),
                    new SqlParameter("@HallNotes", hallNotes ?? "")
                };

                int result = ExecuteNonQuery(query, parameters);
                return result > 0;
            }
            catch (Exception ex)
            {
                LogError("CreateHall", ex);
                return false;
            }
        }

        private bool UpdateHall(int hallId, string hallName, string hallNotes, string hallStatus)
        {
            try
            {
                string query = @"
                    UPDATE Halls 
                    SET HallName = @HallName, HallNotes = @HallNotes, HallStatus = @HallStatus
                    WHERE HallID = @HallID";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@HallName", hallName),
                    new SqlParameter("@HallNotes", hallNotes ?? ""),
                    new SqlParameter("@HallStatus", hallStatus ?? "Available")
                };

                int result = ExecuteNonQuery(query, parameters);
                return result > 0;
            }
            catch (Exception ex)
            {
                LogError("UpdateHall", ex);
                return false;
            }
        }

        private bool DeleteHall(int hallId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Delete all related bookings first
                            string deleteBookingsQuery = @"
                        DELETE FROM Bookings 
                        WHERE ShowtimeID IN (
                            SELECT ShowtimeID FROM Showtimes WHERE HallID = @HallID
                        )";
                            using (SqlCommand cmd = new SqlCommand(deleteBookingsQuery, conn, transaction))
                            {
                                cmd.Parameters.Add(new SqlParameter("@HallID", hallId));
                                cmd.ExecuteNonQuery();
                            }

                            // Delete all seat schedules
                            string deleteSeatSchedulesQuery = @"
                        DELETE FROM SeatSchedule 
                        WHERE ShowTimeID IN (
                            SELECT ShowtimeID FROM Showtimes WHERE HallID = @HallID
                        )";
                            using (SqlCommand cmd = new SqlCommand(deleteSeatSchedulesQuery, conn, transaction))
                            {
                                cmd.Parameters.Add(new SqlParameter("@HallID", hallId));
                                cmd.ExecuteNonQuery();
                            }

                            // Delete all showtimes
                            string deleteShowtimesQuery = "DELETE FROM Showtimes WHERE HallID = @HallID";
                            using (SqlCommand cmd = new SqlCommand(deleteShowtimesQuery, conn, transaction))
                            {
                                cmd.Parameters.Add(new SqlParameter("@HallID", hallId));
                                cmd.ExecuteNonQuery();
                            }

                            // Finally delete the hall
                            string deleteHallQuery = "DELETE FROM Halls WHERE HallID = @HallID";
                            using (SqlCommand cmd = new SqlCommand(deleteHallQuery, conn, transaction))
                            {
                                cmd.Parameters.Add(new SqlParameter("@HallID", hallId));
                                int result = cmd.ExecuteNonQuery();

                                if (result > 0)
                                {
                                    transaction.Commit();
                                    return true;
                                }
                                else
                                {
                                    transaction.Rollback();
                                    return false;
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            LogError("DeleteHall - Transaction", ex);
                            return false;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("DeleteHall", ex);
                return false;
            }
        }

        private bool AssignMovieToHall(int hallId, int movieId, DateTime showtimeDate, decimal price)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Insert showtime
                            string query = @"
                        INSERT INTO Showtimes (MovieID, HallID, ShowtimeDate, Price, ShowtimeStatus)
                        VALUES (@MovieID, @HallID, @ShowtimeDate, @Price, 'Upcoming')";

                            using (SqlCommand cmd = new SqlCommand(query, conn, transaction))
                            {
                                cmd.Parameters.AddRange(new SqlParameter[] {
                            new SqlParameter("@MovieID", movieId),
                            new SqlParameter("@HallID", hallId),
                            new SqlParameter("@ShowtimeDate", showtimeDate),
                            new SqlParameter("@Price", price)
                        });

                                int result = cmd.ExecuteNonQuery();

                                if (result > 0)
                                {
                                    // FIXED REQUIREMENT 3: Keep hall status as "Available", don't change to "Occupied"
                                    // The trigger will automatically create seat schedules
                                    transaction.Commit();
                                    return true;
                                }
                                else
                                {
                                    transaction.Rollback();
                                    return false;
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            LogError("AssignMovieToHall - Transaction", ex);
                            return false;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("AssignMovieToHall", ex);
                return false;
            }
        }

        private bool HasTimeConflictForAssignment(int hallId, DateTime startTime, int movieId)
        {
            try
            {
                // First check if hall has any showtimes for the selected date
                string checkExistingQuery = @"
            SELECT COUNT(*) FROM Showtimes 
            WHERE HallID = @HallID AND CAST(ShowtimeDate AS DATE) = @Date";

                SqlParameter[] checkParams = {
            new SqlParameter("@HallID", hallId),
            new SqlParameter("@Date", startTime.Date)
        };

                object existingResult = ExecuteScalar(checkExistingQuery, checkParams);
                int existingShowtimes = Convert.ToInt32(existingResult);

                // If no existing showtimes, no conflict possible
                if (existingShowtimes == 0)
                {
                    return false;
                }

                // Get movie duration
                string durationQuery = "SELECT Duration FROM Movies WHERE MovieID = @MovieID";
                SqlParameter[] durationParams = { new SqlParameter("@MovieID", movieId) };
                object durationResult = ExecuteScalar(durationQuery, durationParams);

                if (durationResult == null) return true;

                int duration = Convert.ToInt32(durationResult);
                DateTime endTime = startTime.AddMinutes(duration);
                DateTime endTimeWithCleaning = endTime.AddMinutes(30); // Add 30 minutes cleaning time

                // Check conflicts with existing showtimes including cleaning buffer
                string conflictQuery = @"
            SELECT COUNT(*) FROM Showtimes s
            INNER JOIN Movies m ON s.MovieID = m.MovieID
            WHERE s.HallID = @HallID 
            AND CAST(s.ShowtimeDate AS DATE) = @Date
            AND (
                -- New showtime starts during existing showtime + cleaning
                (@StartTime >= s.ShowtimeDate AND @StartTime < DATEADD(MINUTE, m.Duration + 30, s.ShowtimeDate))
                OR
                -- New showtime + cleaning overlaps with existing showtime start
                (@EndTimeWithCleaning > s.ShowtimeDate AND @StartTime < s.ShowtimeDate)
                OR
                -- Existing showtime starts during new showtime + cleaning
                (s.ShowtimeDate >= @StartTime AND s.ShowtimeDate < @EndTimeWithCleaning)
            )";

                SqlParameter[] conflictParams = {
            new SqlParameter("@HallID", hallId),
            new SqlParameter("@Date", startTime.Date),
            new SqlParameter("@StartTime", startTime),
            new SqlParameter("@EndTimeWithCleaning", endTimeWithCleaning)
        };

                object conflictResult = ExecuteScalar(conflictQuery, conflictParams);
                return Convert.ToInt32(conflictResult) > 0;
            }
            catch (Exception ex)
            {
                LogError("HasTimeConflictForAssignment", ex);
                return true; // Assume conflict on error for safety
            }
        }


        #endregion

        #region Web Methods for AJAX

        [WebMethod]
        public static object CheckTimeConflict(int hallId, string startTime, int duration, string selectedDate)
        {
            try
            {
                if (!TimeSpan.TryParse(startTime, out TimeSpan time))
                    return new { hasConflict = false, message = "Invalid time format" };

                if (!DateTime.TryParse(selectedDate, out DateTime date))
                    return new { hasConflict = false, message = "Invalid date format" };

                DateTime startDateTime = date.Date.Add(time);

                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();

                    // First check if hall has any existing showtimes
                    string checkExistingQuery = @"
                SELECT COUNT(*) FROM Showtimes 
                WHERE HallID = @HallID AND CAST(ShowtimeDate AS DATE) = @Date";

                    using (SqlCommand checkCmd = new SqlCommand(checkExistingQuery, conn))
                    {
                        checkCmd.Parameters.AddRange(new SqlParameter[] {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date)
                });

                        int existingShowtimes = Convert.ToInt32(checkCmd.ExecuteScalar());

                        // If no existing showtimes, no conflict
                        if (existingShowtimes == 0)
                        {
                            return new { hasConflict = false, message = "No existing showtimes - no conflict" };
                        }
                    }

                    DateTime endDateTime = startDateTime.AddMinutes(duration);
                    DateTime endTimeWithCleaning = endDateTime.AddMinutes(30); // Include cleaning buffer

                    // Check showtime conflicts with cleaning time
                    string conflictQuery = @"
                SELECT COUNT(*) FROM Showtimes s
                INNER JOIN Movies m ON s.MovieID = m.MovieID
                WHERE s.HallID = @HallID 
                AND CAST(s.ShowtimeDate AS DATE) = @Date
                AND (
                    (@StartTime >= s.ShowtimeDate AND @StartTime < DATEADD(MINUTE, m.Duration + 30, s.ShowtimeDate))
                    OR
                    (@EndTimeWithCleaning > s.ShowtimeDate AND @StartTime < s.ShowtimeDate)
                    OR
                    (s.ShowtimeDate >= @StartTime AND s.ShowtimeDate < @EndTimeWithCleaning)
                )";

                    using (SqlCommand cmd = new SqlCommand(conflictQuery, conn))
                    {
                        cmd.Parameters.AddRange(new SqlParameter[] {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date),
                    new SqlParameter("@StartTime", startDateTime),
                    new SqlParameter("@EndTimeWithCleaning", endTimeWithCleaning)
                });

                        int conflicts = Convert.ToInt32(cmd.ExecuteScalar());
                        if (conflicts > 0)
                        {
                            return new { hasConflict = true, message = "Time conflicts with existing showtime (including 30-minute cleaning period)" };
                        }
                    }
                }

                return new { hasConflict = false, message = "No conflict detected" };
            }
            catch (Exception ex)
            {
                LogError("CheckTimeConflict", ex);
                return new { hasConflict = false, message = "Sorry, we are unable to check time conflicts right now. Please try again later." };
            }
        }

        #endregion

        #region Helper Methods for Display

        protected string GetDateDisplayText()
        {
            if (IsToday)
                return SelectedDate.ToString("MMMM d, yyyy") + " (Today)";
            else
                return SelectedDate.ToString("MMMM d, yyyy");
        }

        protected string GetStatusIcon(string status)
        {
            switch (status?.ToLower())
            {
                case "occupied":
                    return "<i class=\"fas fa-film\"></i>";
                case "available":
                    return "<i class=\"fas fa-door-open\"></i>";
                case "maintenance":
                    return "<i class=\"fas fa-tools\"></i>";
                case "cleaning":
                    return "<i class=\"fas fa-broom\"></i>";
                case "past-date":
                    return "<i class=\"fas fa-history\"></i>";
                default:
                    return "<i class=\"fas fa-question\"></i>";
            }
        }

        protected string GetStatusText(string status)
        {
            switch (status?.ToLower())
            {
                case "occupied":
                    return IsToday ? "Now Showing" : "Has Shows";
                case "available":
                    return "Available";
                case "maintenance":
                    return "Maintenance";
                case "cleaning":
                    return "Cleaning";
                case "past-date":
                    return "Past Shows";
                default:
                    return "Unknown";
            }
        }

        protected string GetShowtimeDisplay(object dataItem)
        {
            try
            {
                DataRowView row = dataItem as DataRowView;
                int hallId = Convert.ToInt32(row["HallID"]);
                int showtimeCount = Convert.ToInt32(row["ShowtimeCount"]);
                string currentShowtimeJson = row["CurrentShowtime"]?.ToString() ?? "";

                // Get all showtimes for this hall and date
                DataTable showtimes = GetShowtimesForHall(hallId, SelectedDate);

                if (showtimes.Rows.Count == 0)
                {
                    return $@"
                        <div class=""no-shows"">
                            <div class=""no-shows-icon"">
                                <i class=""fas fa-calendar-times""></i>
                            </div>
                            <div class=""no-shows-content"">
                                <div class=""no-shows-title"">No Shows Scheduled</div>
                                <div class=""no-shows-subtitle"">{(IsFuture ? "Available for movie assignment" : IsPastDate ? "Hall was not in use" : "Available for booking")}</div>
                            </div>
                        </div>";
                }

                StringBuilder html = new StringBuilder();

                // Show current movie if today and currently playing
                if (!string.IsNullOrEmpty(currentShowtimeJson) && IsToday)
                {
                    try
                    {
                        Dictionary<string, object> currentShowtime = ParseCurrentShowtime(currentShowtimeJson);
                        if (currentShowtime != null)
                        {
                            html.Append($@"
                                <div class=""current-movie"">
                                    <div class=""current-movie-header"">
                                        <i class=""fas fa-play-circle""></i>
                                        <span>Currently Playing</span>
                                    </div>
                                    <div class=""movie-title"">{currentShowtime["Title"]}</div>
                                    <div class=""show-time current"">{currentShowtime["StartTime"]} - {currentShowtime["EndTime"]}</div>
                                </div>");
                        }
                    }
                    catch (Exception ex)
                    {
                        LogError("GetShowtimeDisplay - Current Movie", ex);
                    }
                }

                // Show schedule section
                html.Append($@"<div class=""schedule-section"">
                            <div class=""schedule-header"">
                                <i class=""fas fa-calendar-day""></i>
                                <span>{showtimes.Rows.Count} Shows {(IsFuture ? "Scheduled" : (IsToday ? "Today" : "Were Scheduled"))}</span>
                            </div>
                            <div class=""schedule-list"">");

                int displayCount = Math.Min(4, showtimes.Rows.Count);
                for (int i = 0; i < displayCount; i++)
                {
                    DataRow showtime = showtimes.Rows[i];
                    DateTime startTime = Convert.ToDateTime(showtime["ShowtimeDate"]);
                    DateTime endTime = startTime.AddMinutes(Convert.ToInt32(showtime["Duration"]));

                    // Check if this is the current showtime
                    bool isCurrent = false;
                    if (!string.IsNullOrEmpty(currentShowtimeJson) && IsToday)
                    {
                        try
                        {
                            Dictionary<string, object> currentShowtime = ParseCurrentShowtime(currentShowtimeJson);
                            if (currentShowtime != null &&
                                currentShowtime["ShowtimeID"].ToString() == showtime["ShowtimeID"].ToString())
                            {
                                isCurrent = true;
                            }
                        }
                        catch { }
                    }

                    html.Append($@"
                        <div class=""schedule-item{(isCurrent ? " current" : "")}"">
                            <div class=""schedule-content"">
                                <div class=""movie-name"">{showtime["Title"]}</div>
                                <div class=""movie-genre"">{showtime["Genre"]}</div>
                            </div>
                            <div class=""time-slot"">
                                {startTime:h:mm tt} - {endTime:h:mm tt}
                            </div>
                        </div>");
                }

                if (showtimes.Rows.Count > 4)
                {
                    int moreCount = showtimes.Rows.Count - 4;
                    html.Append($@"
                        <div class=""more-shows"">
                            <i class=""fas fa-plus-circle""></i>
                            +{moreCount} more shows
                        </div>");
                }

                html.Append("</div></div>");
                return html.ToString();
            }
            catch (Exception ex)
            {
                LogError("GetShowtimeDisplay", ex);
                return "<div class=\"no-shows\"><div class=\"no-shows-title\">Error loading showtimes</div></div>";
            }
        }

        private Dictionary<string, object> ParseCurrentShowtime(string json)
        {
            if (string.IsNullOrEmpty(json) || json == "[]") return null;

            try
            {
                json = json.Trim();
                if (!json.StartsWith("[") || !json.EndsWith("]")) return null;

                json = json.Substring(1, json.Length - 2).Trim(); // Remove [ ]
                if (string.IsNullOrEmpty(json)) return null;

                Dictionary<string, object> result = new Dictionary<string, object>();
                string[] pairs = json.Split(',');

                foreach (string pair in pairs)
                {
                    string[] keyValue = pair.Split(':');
                    if (keyValue.Length == 2)
                    {
                        string key = keyValue[0].Trim().Trim('"');
                        string value = keyValue[1].Trim().Trim('"');
                        result[key] = value;
                    }
                }

                return result.Count > 0 ? result : null;
            }
            catch
            {
                return null;
            }
        }

        protected string GetNotesDisplay(string notes)
        {
            if (string.IsNullOrEmpty(notes) || IsPastDate) return "";

            return $@"
                <div class=""hall-notes"">
                    <i class=""fas fa-info-circle""></i>
                    <span>{Server.HtmlEncode(notes)}</span>
                </div>";
        }

        protected string GetAssignButtonDisplay(string status, string hallId, string hallName)
        {
            if (IsToday || IsFuture)
            {
                string escapedHallName = Server.HtmlEncode(hallName)
                    .Replace("'", "\\'")
                    .Replace("\"", "&quot;");

                return $@"
            <button type='button' class='action-btn assign-btn' 
                    onclick='return openAssignModal({hallId}, ""{escapedHallName}"");'>
                <i class='fas fa-plus-circle'></i> Assign Movie
            </button>";
            }
            return "";
        }

        private DataTable GetShowtimesForHall(int hallId, DateTime date)
        {
            try
            {
                string query = @"
                    SELECT s.ShowtimeID, s.ShowtimeDate, m.Title, m.Genre, m.Duration
                    FROM Showtimes s
                    INNER JOIN Movies m ON s.MovieID = m.MovieID
                    WHERE s.HallID = @HallID AND CAST(s.ShowtimeDate AS DATE) = @Date
                    ORDER BY s.ShowtimeDate";

                SqlParameter[] parameters = {
                    new SqlParameter("@HallID", hallId),
                    new SqlParameter("@Date", date.Date)
                };

                return ExecuteQuery(query, parameters);
            }
            catch
            {
                return new DataTable();
            }
        }

        private void LoadHallDataForEditing(int hallId)
        {
            try
            {
                // Validate hall ownership
                if (!ValidateHallOwnership(hallId, SelectedCinemaID))
                {
                    ShowMessage("Invalid hall selection.", false);
                    return;
                }

                string query = @"
            SELECT h.HallID, h.HallName, h.HallStatus, h.HallNotes,
                   c.Name as CinemaName
            FROM Halls h
            INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
            WHERE h.HallID = @HallID";

                SqlParameter[] parameters = { new SqlParameter("@HallID", hallId) };
                DataTable dt = ExecuteQuery(query, parameters);

                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];

                    hdnHallID.Value = hallId.ToString();
                    hdnModalMode.Value = "edit";
                    txtHallName.Text = row["HallName"].ToString();
                    txtHallNotes.Text = row["HallNotes"].ToString();

                    // Set hall status dropdown
                    string currentStatus = row["HallStatus"].ToString();
                    ListItem statusItem = ddlHallStatus.Items.FindByValue(currentStatus);
                    if (statusItem != null)
                    {
                        ddlHallStatus.SelectedValue = currentStatus;
                    }

                    // Configure modal sections
                    StringBuilder script = new StringBuilder();
                    script.Append("setTimeout(function() {");
                    script.Append("document.getElementById('modalTitle').innerHTML = '<i class=\"fas fa-edit\"></i> Edit Hall';");
                    script.Append($"var deleteBtn = document.getElementById('{btnDeleteHall.ClientID}');");
                    script.Append("if (deleteBtn) deleteBtn.style.display = 'block';");

                    // Show status change section for today or future dates
                    if (IsToday || IsFuture)
                    {
                        statusChangeSection.Visible = true;
                        script.Append($"var statusSection = document.getElementById('{statusChangeSection.ClientID}');");
                        script.Append("if (statusSection) statusSection.style.display = 'block';");

                        // Update dropdown options
                        ddlHallStatus.Items.Clear();
                        ddlHallStatus.Items.Add(new ListItem("Available", "Available"));
                        ddlHallStatus.Items.Add(new ListItem("Maintenance", "Maintenance"));
                        ddlHallStatus.Items.Add(new ListItem("Cleaning", "Cleaning"));

                        // Select current status
                        ListItem item = ddlHallStatus.Items.FindByValue(currentStatus);
                        if (item != null)
                        {
                            ddlHallStatus.SelectedValue = currentStatus;
                        }
                    }

                    script.Append("openEditModal();");
                    script.Append("}, 200);");

                    ScriptManager.RegisterStartupScript(this, GetType(), "ShowEditModal", script.ToString(), true);
                }
                else
                {
                    ShowMessage("Hall not found.", false);
                }
            }
            catch (Exception ex)
            {
                LogError("LoadHallDataForEditing", ex);
                ShowMessage("Error loading hall data: " + ex.Message, false);
            }
        }


        private void ClearModalFields()
        {
            txtHallName.Text = "";
            txtHallNotes.Text = "";
            hdnHallID.Value = "";
            hdnModalMode.Value = "";
            ddlHallStatus.SelectedIndex = 0;
            statusChangeSection.Visible = false;

            // Close modal using JavaScript
            string script = @"
        setTimeout(function() { 
            closeModal(); 
            // Reset any button states
            var editButtons = document.querySelectorAll('.action-btn.edit-btn');
            editButtons.forEach(function(btn) {
                btn.innerHTML = '<i class=""fas fa-edit""></i> Edit Hall';
                btn.disabled = false;
            });
        }, 100);";

            ScriptManager.RegisterStartupScript(this, GetType(), "CloseModal", script, true);
        }

        private void ClearAssignModalFields()
        {
            ddlMovieSelect.SelectedIndex = 0;
            txtStartTime.Text = "";
            txtPrice.Text = "";
            txtEndTimeDisplay.Text = "";
            hdnAssignHallID.Value = "";

            string script = @"
        setTimeout(function() { 
            closeAssignModal();
            clearAssignModalFields();
        }, 100);";

            ScriptManager.RegisterStartupScript(this, GetType(), "CloseAssignModal", script, true);
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            try
            {
                string alertType = isSuccess ? "Success" : "Error";
                string escapedMessage = message
                    .Replace("\\", "\\\\")
                    .Replace("'", "\\'")
                    .Replace("\r", "")
                    .Replace("\n", "");

                string script = $@"
            setTimeout(function() {{
                alert('{alertType}: {escapedMessage}');
            }}, 100);";

                ScriptManager.RegisterStartupScript(this, GetType(), "ShowMessage", script, true);
            }
            catch (Exception ex)
            {
                LogError("ShowMessage", ex);
            }
        }

        #endregion

        #region Database Helper Methods



        // Helper method to show user-friendly errors (since this page doesn't use lblError)
        private void ShowUserFriendlyError(string message)
        {
            try
            {
                ShowMessage(message, false);
            }
            catch (Exception ex)
            {
                LogError("ShowUserFriendlyError", ex);
                // If we can't show the error message, redirect to error page
                Session["ErrorMessage"] = message;
                Response.Redirect("~/error.aspx");
            }
        }

        private static DataTable ExecuteQuery(string query, SqlParameter[] parameters = null)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        if (parameters != null)
                        {
                            cmd.Parameters.AddRange(parameters);
                        }

                        using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                        {
                            DataTable dt = new DataTable();
                            adapter.Fill(dt);
                            return dt;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("ExecuteQuery", ex);
                throw new Exception("Sorry, we are unable to access the database right now. Please try again later.");
            }
        }

        private int ExecuteNonQuery(string query, SqlParameter[] parameters = null)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        if (parameters != null)
                        {
                            cmd.Parameters.AddRange(parameters);
                        }
                        return cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("ExecuteNonQuery", ex);
                throw new Exception("Sorry, we are unable to execute the database operation right now. Please try again later.");
            }
        }

        private object ExecuteScalar(string query, SqlParameter[] parameters = null)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(ConnectionString))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        if (parameters != null)
                        {
                            cmd.Parameters.AddRange(parameters);
                        }
                        return cmd.ExecuteScalar();
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("ExecuteScalar", ex);
                throw new Exception("Sorry, we are unable to access the database right now. Please try again later.");
            }
        }
        private static void LogError(string method, Exception ex)
        {
            try
            {
                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var errorFile = Path.Combine(logPath, $"hall_errors_{DateTime.Now:yyyy-MM-dd}.log");
                    var errorMessage = $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} - ERROR in {method}: {ex.Message}";

                    if (ex.InnerException != null)
                        errorMessage += $" | Inner: {ex.InnerException.Message}";

                    errorMessage += $" | IP: {HttpContext.Current?.Request?.UserHostAddress}";

                    File.AppendAllText(errorFile, errorMessage + Environment.NewLine);
                }

                // Also log to System Event Log for critical errors (following MovieDetails pattern)
                System.Diagnostics.Debug.WriteLine($"Error in {method}: {ex.Message}");
            }
            catch
            {
                // If logging fails, at least output to debug (following MovieDetails pattern)
                System.Diagnostics.Debug.WriteLine($"Critical Error - Failed to log error in {method}: {ex.Message}");
            }
        }

        #endregion
    }

}
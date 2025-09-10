using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Script.Serialization;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO;
using System.Web;

namespace MovieTicketingSystem
{
    public partial class Dashboard : System.Web.UI.Page
    {
        private static string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    // Page loads, data will be fetched via AJAX calls
                }
            }
            catch (Exception ex)
            {
                LogError("Page_Load", ex);
                Session["ErrorMessage"] = "Sorry, we are unable to load the dashboard right now. Please try again later.";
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

        [WebMethod]
        public static string GetDashboardStats(int cinemaId)
        {
            try
            {
                var stats = new
                {
                    totalShows = GetTodayTotalShows(cinemaId),
                    totalOrders = GetMonthlyCompletedOrders(cinemaId),
                    totalSeats = GetMonthlySeatsBooked(cinemaId),
                    totalRevenue = GetMonthlyRevenue(cinemaId)
                };

                return new JavaScriptSerializer().Serialize(stats);
            }
            catch (Exception ex)
            {
                LogError("GetDashboardStats", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load dashboard statistics right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetCinemas()
        {
            try
            {
                List<object> cinemas = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = "SELECT CinemaID, Name FROM Cinemas ORDER BY Name";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cinemas.Add(new
                            {
                                cinemaId = Convert.ToInt32(reader["CinemaID"]),
                                name = reader["Name"].ToString()
                            });
                        }
                    }
                }

                return new JavaScriptSerializer().Serialize(cinemas);
            }
            catch (Exception ex)
            {
                LogError("GetCinemas", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load cinemas right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetMovieShowCounts(int cinemaId)
        {
            try
            {
                List<object> movieShows = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT m.Title, COUNT(s.ShowtimeID) as ShowCount
                        FROM Movies m
                        INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND CAST(s.ShowtimeDate AS DATE) = CAST(GETDATE() AS DATE)
                        GROUP BY m.Title, m.MovieID
                        ORDER BY ShowCount DESC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                movieShows.Add(new
                                {
                                    title = reader["Title"].ToString(),
                                    showCount = Convert.ToInt32(reader["ShowCount"])
                                });
                            }
                        }
                    }
                }

                return new JavaScriptSerializer().Serialize(movieShows);
            }
            catch (Exception ex)
            {
                LogError("GetMovieShowCounts", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load movie show counts right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetAvailableGenres(int cinemaId)
        {
            try
            {
                List<string> genres = new List<string>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT DISTINCT LTRIM(RTRIM(m.Genre)) as Genre
                        FROM Movies m
                        INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND s.ShowtimeStatus = 'On Show'
                        AND m.Genre IS NOT NULL
                        AND LTRIM(RTRIM(m.Genre)) != ''
                        ORDER BY Genre";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                string genre = reader["Genre"].ToString().Trim();
                                if (!string.IsNullOrEmpty(genre))
                                {
                                    genres.Add(genre);
                                }
                            }
                        }
                    }
                }

                return new JavaScriptSerializer().Serialize(genres);
            }
            catch (Exception ex)
            {
                LogError("GetAvailableGenres", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load genres right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetRunningShows(int cinemaId, string genre = "all")
        {
            try
            {
                List<object> shows = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"
                    SELECT 
                        m.Title, 
                        ISNULL(LTRIM(RTRIM(m.Genre)), 'Unknown') AS Genre,
                        m.PosterUrl AS ImagePath,
                        COUNT(s.ShowtimeID) AS ShowCount,
                        (
                            SELECT TOP 1 h2.HallName
                            FROM Halls h2
                            INNER JOIN Showtimes s2 ON h2.HallID = s2.HallID
                            WHERE s2.MovieID = m.MovieID 
                                AND h2.CinemaID = @CinemaID
                                AND CAST(s2.ShowtimeDate AS DATE) = CAST(GETDATE() AS DATE)
                                AND s2.ShowtimeStatus = 'On Show'
                            ORDER BY s2.ShowtimeDate ASC
                        ) AS HallName
                    FROM Movies m
                    INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                    INNER JOIN Halls h ON s.HallID = h.HallID
                    WHERE h.CinemaID = @CinemaID 
                        AND CAST(s.ShowtimeDate AS DATE) = CAST(GETDATE() AS DATE)
                        AND s.ShowtimeStatus = 'On Show'";

                    if (genre != "all")
                    {
                        query += " AND LOWER(LTRIM(RTRIM(ISNULL(m.Genre, '')))) = LOWER(@Genre)";
                    }

                    query += @" GROUP BY m.Title, m.Genre, m.PosterUrl, m.MovieID ORDER BY ShowCount DESC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        if (genre != "all")
                        {
                            cmd.Parameters.AddWithValue("@Genre", genre.Trim());
                        }

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                shows.Add(new
                                {
                                    title = reader["Title"].ToString(),
                                    genre = reader["Genre"]?.ToString() ?? "Unknown",
                                    shows = Convert.ToInt32(reader["ShowCount"]),
                                    image = reader["ImagePath"]?.ToString() ?? "",
                                    hallName = reader["HallName"]?.ToString() ?? "TBA"
                                });
                            }
                        }
                    }
                }

                return new JavaScriptSerializer().Serialize(shows);
            }
            catch (Exception ex)
            {
                LogError("GetRunningShows", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load running shows right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetHallStatus(int cinemaId)
        {
            try
            {
                List<object> halls = new List<object>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT h.HallID, h.HallName, h.HallStatus,
                               m.Title as MovieTitle,
                               s.ShowtimeDate,
                               ISNULL(s.Duration, m.Duration) as Duration,
                               s.ShowtimeStatus
                        FROM Halls h
                        LEFT JOIN (
                            SELECT s1.HallID, s1.MovieID, s1.ShowtimeDate, s1.Duration, s1.ShowtimeStatus,
                                   ROW_NUMBER() OVER (PARTITION BY s1.HallID ORDER BY 
                                        CASE 
                                            WHEN s1.ShowtimeDate <= GETDATE() AND DATEADD(MINUTE, ISNULL(s1.Duration, 120), s1.ShowtimeDate) > GETDATE() THEN 1
                                            WHEN s1.ShowtimeDate > GETDATE() THEN 2
                                            ELSE 3
                                        END,
                                        s1.ShowtimeDate ASC
                                   ) as rn
                            FROM Showtimes s1
                            WHERE CAST(s1.ShowtimeDate AS DATE) = CAST(GETDATE() AS DATE)
                            AND s1.ShowtimeStatus = 'On Show'
                        ) s ON h.HallID = s.HallID AND s.rn = 1
                        LEFT JOIN Movies m ON s.MovieID = m.MovieID
                        WHERE h.CinemaID = @CinemaID
                        ORDER BY h.HallName";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                string status = "free";
                                string movie = "FREE";
                                string time = "";

                                string hallStatus = reader["HallStatus"].ToString();

                                // Check hall maintenance status first
                                if (hallStatus.Equals("Maintenance", StringComparison.OrdinalIgnoreCase))
                                {
                                    status = "maintenance";
                                    movie = "MAINTENANCE";
                                }
                                else if (hallStatus.Equals("Cleaning", StringComparison.OrdinalIgnoreCase))
                                {
                                    status = "cleaning";
                                    movie = "CLEANING";
                                }
                                else if (!reader.IsDBNull(reader.GetOrdinal("MovieTitle")))
                                {
                                    // Hall has showtimes today
                                    DateTime showtime = Convert.ToDateTime(reader["ShowtimeDate"]);
                                    int duration = reader.IsDBNull(reader.GetOrdinal("Duration")) ? 120 : Convert.ToInt32(reader["Duration"]);
                                    DateTime endTime = showtime.AddMinutes(duration);
                                    DateTime now = DateTime.Now;

                                    // Check if currently showing
                                    if (showtime <= now && endTime > now)
                                    {
                                        status = "occupied";
                                        movie = reader["MovieTitle"].ToString();
                                        time = showtime.ToString("hh:mm tt") + " - " + endTime.ToString("hh:mm tt");
                                    }
                                    else if (showtime > now)
                                    {
                                        // Next show today
                                        status = "free";
                                        movie = "Next: " + reader["MovieTitle"].ToString();
                                        time = "at " + showtime.ToString("hh:mm tt");
                                    }
                                    else
                                    {
                                        // Show ended
                                        status = "free";
                                        movie = "FREE";
                                    }
                                }

                                halls.Add(new
                                {
                                    id = Convert.ToInt32(reader["HallID"]),
                                    name = reader["HallName"].ToString(),
                                    movie = movie,
                                    time = time,
                                    status = status
                                });
                            }
                        }
                    }
                }

                return new JavaScriptSerializer().Serialize(halls);
            }
            catch (Exception ex)
            {
                LogError("GetHallStatus", ex);
                return new JavaScriptSerializer().Serialize(new { error = "Sorry, we are unable to load hall status right now. Please try again later." });
            }
        }

        private static int GetTodayTotalShows(int cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT COUNT(s.ShowtimeID) 
                        FROM Showtimes s
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND CAST(s.ShowtimeDate AS DATE) = CAST(GETDATE() AS DATE)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        object result = cmd.ExecuteScalar();
                        return result == null ? 0 : Convert.ToInt32(result);
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetTodayTotalShows", ex);
                return 0;
            }
        }

        private static int GetMonthlyCompletedOrders(int cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT COUNT(b.BookingID)
                        FROM Bookings b
                        INNER JOIN Showtimes s ON b.ShowtimeID = s.ShowtimeID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND b.Status = 'Completed'
                        AND b.BookingDate >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
                        AND b.BookingDate < DATEFROMPARTS(YEAR(DATEADD(MONTH, 1, GETDATE())), MONTH(DATEADD(MONTH, 1, GETDATE())), 1)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        object result = cmd.ExecuteScalar();
                        return result == null ? 0 : Convert.ToInt32(result);
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetMonthlyCompletedOrders", ex);
                return 0;
            }
        }

        private static int GetMonthlySeatsBooked(int cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT COUNT(t.TicketID)
                        FROM Ticket t
                        INNER JOIN Bookings b ON t.BookingID = b.BookingID
                        INNER JOIN Showtimes s ON b.ShowtimeID = s.ShowtimeID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND b.Status = 'Completed'
                        AND b.BookingDate >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
                        AND b.BookingDate < DATEFROMPARTS(YEAR(DATEADD(MONTH, 1, GETDATE())), MONTH(DATEADD(MONTH, 1, GETDATE())), 1)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        object result = cmd.ExecuteScalar();
                        return result == null ? 0 : Convert.ToInt32(result);
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetMonthlySeatsBooked", ex);
                return 0;
            }
        }

        private static decimal GetMonthlyRevenue(int cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT ISNULL(SUM(b.TotalPrice), 0)
                        FROM Bookings b
                        INNER JOIN Showtimes s ON b.ShowtimeID = s.ShowtimeID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaID 
                        AND b.Status = 'Completed'
                        AND b.BookingDate >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
                        AND b.BookingDate < DATEFROMPARTS(YEAR(DATEADD(MONTH, 1, GETDATE())), MONTH(DATEADD(MONTH, 1, GETDATE())), 1)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);
                        object result = cmd.ExecuteScalar();
                        return result == null || result == DBNull.Value ? 0 : Convert.ToDecimal(result);
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetMonthlyRevenue", ex);
                return 0;
            }
        }

        /// <summary>
        /// Logs errors for debugging and monitoring (following MovieDetails pattern)
        /// </summary>
        /// <param name="method">Method name where error occurred</param>
        /// <param name="ex">Exception details</param>
        public static void LogError(string method, Exception ex)
        {
            try
            {
                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var errorFile = Path.Combine(logPath, $"dashboard_errors_{DateTime.Now:yyyy-MM-dd}.log");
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
    }
}
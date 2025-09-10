using static MovieTicketingSystem.MovieManagement;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Web.Script.Serialization;
using System.Globalization;
using System;

namespace MovieTicketingSystem
{
    public partial class MovieManagement : System.Web.UI.Page
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    // Update all showtime statuses on page load
                    UpdateAllShowtimeStatuses();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error in Page_Load: " + ex.Message);
                Session["ErrorMessage"] = "Sorry, we are unable to load the page right now. Please try again later.";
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

                // Set session error message and redirect to error page for critical errors
                Session["ErrorMessage"] = "A system error occurred. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        #region Real-time Status Update Methods

        /// <summary>
        /// Updates all showtime statuses in the database based on current time
        /// </summary>
        [WebMethod]
        public static string UpdateAllShowtimeStatuses()
        {
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var now = DateTime.Now;

                    // Update all showtimes based on current time
                    var updateQuery = @"
                        UPDATE s SET ShowtimeStatus = 
                            CASE 
                                WHEN CAST(s.ShowtimeDate AS DATE) < CAST(@Now AS DATE) THEN 'Ended'
                                WHEN CAST(s.ShowtimeDate AS DATE) > CAST(@Now AS DATE) THEN 'Upcoming'
                                WHEN CAST(s.ShowtimeDate AS DATE) = CAST(@Now AS DATE) THEN
                                    CASE 
                                        WHEN s.ShowtimeDate <= @Now AND DATEADD(minute, m.Duration, s.ShowtimeDate) > @Now THEN 'On Show'
                                        WHEN s.ShowtimeDate > @Now THEN 'Upcoming'
                                        ELSE 'Ended'
                                    END
                                ELSE 'Ended'
                            END
                        FROM Showtimes s
                        INNER JOIN Movies m ON s.MovieID = m.MovieID";

                    using (var command = new SqlCommand(updateQuery, connection))
                    {
                        command.Parameters.AddWithValue("@Now", now);
                        var updatedCount = command.ExecuteNonQuery();

                        var serializer = new JavaScriptSerializer();
                        return serializer.Serialize(new { success = true, updatedCount = updatedCount });
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("UpdateAllShowtimeStatuses", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = ex.Message });
            }
        }

        /// <summary>
        /// Gets the current movie status based on its showtimes for a specific date
        /// </summary>
        public static string GetMovieStatusFromDatabase(int movieId, DateTime date)
        {
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    // Get all showtimes for this movie on the specific date
                    var query = @"
                        SELECT ShowtimeStatus, COUNT(*) as StatusCount
                        FROM Showtimes 
                        WHERE MovieID = @MovieId 
                        AND CAST(ShowtimeDate AS DATE) = @Date
                        GROUP BY ShowtimeStatus";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@MovieId", movieId);
                        command.Parameters.AddWithValue("@Date", date.Date);

                        var statusCounts = new Dictionary<string, int>();
                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var status = reader["ShowtimeStatus"].ToString();
                                var count = Convert.ToInt32(reader["StatusCount"]);
                                statusCounts[status] = count;
                            }
                        }

                        // Determine movie status based on showtime statuses
                        if (statusCounts.ContainsKey("On Show"))
                            return "On Show";
                        if (statusCounts.ContainsKey("Upcoming"))
                            return "Upcoming";
                        if (statusCounts.ContainsKey("Ended"))
                            return "Ended";

                        // If no showtimes today, check for future dates
                        return CheckFutureShowtimes(movieId, date);
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetMovieStatusFromDatabase", ex);
                return "Unknown";
            }
        }

        private static string CheckFutureShowtimes(int movieId, DateTime currentDate)
        {
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var futureQuery = @"
                        SELECT COUNT(*) 
                        FROM Showtimes 
                        WHERE MovieID = @MovieId 
                        AND CAST(ShowtimeDate AS DATE) > @Date";

                    using (var command = new SqlCommand(futureQuery, connection))
                    {
                        command.Parameters.AddWithValue("@MovieId", movieId);
                        command.Parameters.AddWithValue("@Date", currentDate.Date);

                        var futureCount = Convert.ToInt32(command.ExecuteScalar());
                        return futureCount > 0 ? "Upcoming" : "Ended";
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("CheckFutureShowtimes", ex);
                return "Ended";
            }
        }

        #endregion

        #region Web Methods for AJAX calls

        [WebMethod]
        public static string GetCinemas()
        {
            try
            {
                var cinemas = new List<object>();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                SELECT CinemaID, Name, Location 
                FROM Cinemas 
                ORDER BY Name";

                    using (var command = new SqlCommand(query, connection))
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cinemas.Add(new
                            {
                                id = Convert.ToInt32(reader["CinemaID"]),
                                name = reader["Name"].ToString(),
                                location = reader["Location"].ToString()
                            });
                        }
                    }
                }

                var result = new { success = true, cinemas = cinemas };
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(result);
            }
            catch (Exception ex)
            {
                LogError("GetCinemas", ex);
                var errorResult = new { success = false, message = "Sorry, we are unable to load cinemas right now. Please try again later." };
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(errorResult);
            }
        }

        [WebMethod]
        public static string GetRatings()
        {
            try
            {
                var ratings = new List<string>();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                        SELECT DISTINCT Rating 
                        FROM Movies 
                        WHERE Rating IS NOT NULL AND Rating != ''
                        ORDER BY Rating";

                    using (var command = new SqlCommand(query, connection))
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            var rating = reader["Rating"].ToString();
                            if (!string.IsNullOrEmpty(rating) && !ratings.Contains(rating))
                            {
                                ratings.Add(rating);
                            }
                        }
                    }
                }

                // Add default ratings if none exist in database
                if (ratings.Count == 0)
                {
                    ratings.AddRange(new[] { "G", "PG", "PG-13", "R", "NC-17" });
                }

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = true, ratings = ratings });
            }
            catch (Exception ex)
            {
                LogError("GetRatings", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load ratings right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetGenres()
        {
            try
            {
                var genres = new List<string>();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                SELECT DISTINCT Genre 
                FROM Movies 
                WHERE Genre IS NOT NULL AND Genre != ''
                ORDER BY Genre";

                    using (var command = new SqlCommand(query, connection))
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            var genre = reader["Genre"].ToString();
                            if (!string.IsNullOrEmpty(genre) && !genres.Contains(genre))
                            {
                                genres.Add(genre);
                            }
                        }
                    }
                }

                // Add default genres if none exist in database
                if (genres.Count == 0)
                {
                    genres.AddRange(new[] { "Action", "Animation", "Biography", "Comedy", "Drama", "Horror", "Romance", "Sci-Fi", "Thriller" });
                }

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = true, genres = genres });
            }
            catch (Exception ex)
            {
                LogError("GetGenres", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load genres right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetShowtimes(int cinemaId, string date)
        {
            try
            {
                // Update showtime statuses first
                UpdateAllShowtimeStatuses();

                var showtimes = new List<object>();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                        SELECT s.ShowtimeID, s.ShowtimeDate, s.ShowtimeStatus, m.Title, m.Duration, h.HallName,
                               CONVERT(varchar(5), s.ShowtimeDate, 108) as StartTime,
                               DATEADD(minute, m.Duration, s.ShowtimeDate) as EndDateTime
                        FROM Showtimes s
                        INNER JOIN Movies m ON s.MovieID = m.MovieID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE h.CinemaID = @CinemaId
                        AND CAST(s.ShowtimeDate AS DATE) = @Date
                        ORDER BY s.ShowtimeDate";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@CinemaId", cinemaId);
                        command.Parameters.AddWithValue("@Date", DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture));

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var endTime = Convert.ToDateTime(reader["EndDateTime"]);
                                showtimes.Add(new
                                {
                                    id = Convert.ToInt32(reader["ShowtimeID"]),
                                    startTime = reader["StartTime"].ToString(),
                                    endTime = endTime.ToString("HH:mm"),
                                    movieTitle = reader["Title"].ToString(),
                                    duration = Convert.ToInt32(reader["Duration"]),
                                    hallName = reader["HallName"].ToString(),
                                    status = reader["ShowtimeStatus"].ToString()
                                });
                            }
                        }
                    }
                }

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = true, showtimes = showtimes });
            }
            catch (Exception ex)
            {
                LogError("GetShowtimes", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load show times right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetHalls(int cinemaId)
        {
            try
            {
                var halls = new List<object>();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                        SELECT HallID, HallName 
                        FROM Halls 
                        WHERE CinemaID = @CinemaId AND HallStatus = 'Available'
                        ORDER BY HallName";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@CinemaId", cinemaId);

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                halls.Add(new
                                {
                                    id = Convert.ToInt32(reader["HallID"]),
                                    name = reader["HallName"].ToString()
                                });
                            }
                        }
                    }
                }

                // Add default halls if none exist
                if (halls.Count == 0)
                {
                    for (int i = 1; i <= 6; i++)
                    {
                        halls.Add(new { id = i, name = $"Hall {i}" });
                    }
                }

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = true, halls = halls });
            }
            catch (Exception ex)
            {
                LogError("GetHalls", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load halls right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetMovies(int cinemaId, string date, int? showtimeId, string search)
        {
            try
            {
                // Update all showtime statuses first
                UpdateAllShowtimeStatuses();

                var movies = new List<object>();
                var targetDate = DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture);

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    string query;
                    if (showtimeId.HasValue && showtimeId.Value > 0)
                    {
                        // Get specific movie for specific showtime
                        query = @"
                    SELECT DISTINCT m.MovieID, m.Title, m.Genre, m.Duration, m.Rating, 
                           m.Synopsis, m.PosterUrl, h.HallName
                    FROM Movies m
                    INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                    INNER JOIN Halls h ON s.HallID = h.HallID
                    WHERE s.ShowtimeID = @ShowtimeId";
                    }
                    else
                    {
                        // Get all movies for the selected date and cinema
                        query = @"
                    SELECT DISTINCT m.MovieID, m.Title, m.Genre, m.Duration, m.Rating, 
                           m.Synopsis, m.PosterUrl, 
                           STUFF((SELECT DISTINCT ', ' + h2.HallName
                                  FROM Showtimes s2
                                  INNER JOIN Halls h2 ON s2.HallID = h2.HallID
                                  WHERE s2.MovieID = m.MovieID 
                                  AND h2.CinemaID = @CinemaId
                                  AND CAST(s2.ShowtimeDate AS DATE) = @Date
                                  FOR XML PATH('')), 1, 2, '') as HallName
                    FROM Movies m
                    INNER JOIN Showtimes s ON m.MovieID = s.MovieID
                    INNER JOIN Halls h ON s.HallID = h.HallID
                    WHERE h.CinemaID = @CinemaId
                    AND CAST(s.ShowtimeDate AS DATE) = @Date";

                        if (!string.IsNullOrEmpty(search))
                        {
                            query += " AND (m.Title LIKE @Search OR m.Genre LIKE @Search)";
                        }
                    }

                    using (var command = new SqlCommand(query, connection))
                    {
                        if (showtimeId.HasValue && showtimeId.Value > 0)
                        {
                            command.Parameters.AddWithValue("@ShowtimeId", showtimeId.Value);
                        }
                        else
                        {
                            command.Parameters.AddWithValue("@CinemaId", cinemaId);
                            command.Parameters.AddWithValue("@Date", targetDate);

                            if (!string.IsNullOrEmpty(search))
                            {
                                command.Parameters.AddWithValue("@Search", "%" + search + "%");
                            }
                        }

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var movieId = Convert.ToInt32(reader["MovieID"]);

                                movies.Add(new
                                {
                                    id = movieId,
                                    title = reader["Title"].ToString(),
                                    genre = reader["Genre"]?.ToString() ?? "",
                                    duration = Convert.ToInt32(reader["Duration"]),
                                    rating = reader["Rating"]?.ToString(),
                                    synopsis = reader["Synopsis"]?.ToString(),
                                    posterUrl = reader["PosterUrl"]?.ToString(),
                                    hallName = reader["HallName"]?.ToString() ?? "",
                                    status = GetMovieStatusFromDatabase(movieId, targetDate),
                                    showtimes = GetMovieShowtimes(movieId, cinemaId, date)
                                });
                            }
                        }
                    }
                }

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = true, movies = movies });
            }
            catch (Exception ex)
            {
                LogError("GetMovies", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load movies right now. Please try again later." });
            }
        }

        private static List<object> GetMovieShowtimes(int movieId, int cinemaId, string date)
        {
            var showtimes = new List<object>();

            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = @"
                        SELECT s.ShowtimeDate, s.ShowtimeStatus, h.HallName, c.Name as CinemaName, m.Duration
                        FROM Showtimes s
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                        INNER JOIN Movies m ON s.MovieID = m.MovieID
                        WHERE s.MovieID = @MovieId 
                        AND h.CinemaID = @CinemaId
                        AND CAST(s.ShowtimeDate AS DATE) = @Date
                        ORDER BY s.ShowtimeDate";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@MovieId", movieId);
                        command.Parameters.AddWithValue("@CinemaId", cinemaId);
                        command.Parameters.AddWithValue("@Date", DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture));

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var showtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]);
                                var duration = Convert.ToInt32(reader["Duration"]);
                                var endTime = showtimeDate.AddMinutes(duration);

                                showtimes.Add(new
                                {
                                    date = showtimeDate.ToString("yyyy-MM-dd"),
                                    startTime = showtimeDate.ToString("HH:mm"),
                                    endTime = endTime.ToString("HH:mm"),
                                    hallName = reader["HallName"].ToString(),
                                    cinemaName = reader["CinemaName"].ToString(),
                                    status = reader["ShowtimeStatus"].ToString()
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetMovieShowtimes", ex);
            }

            return showtimes;
        }

        [WebMethod]
        public static string GetMovieDetails(int movieId, int? cinemaId, string date)
        {
            try
            {
                // Update showtime statuses first
                UpdateAllShowtimeStatuses();

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    // Get movie details
                    var movieQuery = @"
                        SELECT MovieID, Title, Genre, Duration, Rating, Synopsis, PosterUrl, BannerUrl
                        FROM Movies 
                        WHERE MovieID = @MovieId";

                    object movie = null;
                    var targetDate = !string.IsNullOrEmpty(date) ? DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture) : DateTime.Now.Date;

                    using (var command = new SqlCommand(movieQuery, connection))
                    {
                        command.Parameters.AddWithValue("@MovieId", movieId);

                        using (var reader = command.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                movie = new
                                {
                                    id = Convert.ToInt32(reader["MovieID"]),
                                    title = reader["Title"].ToString(),
                                    genre = reader["Genre"]?.ToString() ?? "",
                                    duration = Convert.ToInt32(reader["Duration"]),
                                    rating = reader["Rating"]?.ToString(),
                                    synopsis = reader["Synopsis"]?.ToString(),
                                    posterUrl = reader["PosterUrl"]?.ToString(),
                                    bannerUrl = reader["BannerUrl"]?.ToString(),
                                    status = GetMovieStatusFromDatabase(movieId, targetDate)
                                };
                            }
                        }
                    }

                    if (movie == null)
                    {
                        var serializer = new JavaScriptSerializer();
                        return serializer.Serialize(new { success = false, message = "Movie not found" });
                    }

                    // Get showtimes
                    var showtimes = GetDetailedShowtimes(movieId, cinemaId, date);

                    var result = new
                    {
                        movie = movie,
                        showtimes = showtimes
                    };

                    var serializer2 = new JavaScriptSerializer();
                    return serializer2.Serialize(new { success = true, data = result });
                }
            }
            catch (Exception ex)
            {
                LogError("GetMovieDetails", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to load movie details right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string SaveMovie(string movieData, string showtimeData)
        {
            try
            {
                var serializer = new JavaScriptSerializer();
                var movie = serializer.Deserialize<MovieModel>(movieData);
                var showtime = string.IsNullOrEmpty(showtimeData) ? null : serializer.Deserialize<ShowtimeModel>(showtimeData);

                // Validate movie data
                var validation = ValidateMovie(movie);
                if (!validation.Success)
                {
                    return serializer.Serialize(new { success = false, message = string.Join(", ", validation.Errors) });
                }

                // Validate showtime data if provided
                if (showtime != null)
                {
                    var showtimeValidation = ValidateShowtime(showtime);
                    if (!showtimeValidation.Success)
                    {
                        return serializer.Serialize(new { success = false, message = string.Join(", ", showtimeValidation.Errors) });
                    }

                    // Check time conflicts for new movies only
                    if (movie.MovieID == 0)
                    {
                        var conflictCheck = CheckTimeConflictInternal(showtime.HallID, showtime.Date, showtime.StartTime, movie.Duration);
                        if (conflictCheck.HasConflict)
                        {
                            return serializer.Serialize(new { success = false, message = "Time slot conflicts with existing showtime!" });
                        }
                    }
                }

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    using (var transaction = connection.BeginTransaction())
                    {
                        try
                        {
                            int movieId;

                            if (movie.MovieID == 0)
                            {
                                // Insert new movie
                                var insertMovieQuery = @"
                            INSERT INTO Movies (Title, Genre, Duration, ReleaseDate, Synopsis, PosterUrl, BannerUrl, Rating)
                            VALUES (@Title, @Genre, @Duration, @ReleaseDate, @Synopsis, @PosterUrl, @BannerUrl, @Rating);
                            SELECT SCOPE_IDENTITY();";

                                using (var command = new SqlCommand(insertMovieQuery, connection, transaction))
                                {
                                    command.Parameters.AddWithValue("@Title", movie.Title);
                                    command.Parameters.AddWithValue("@Genre", movie.Genre ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@Duration", movie.Duration);
                                    command.Parameters.AddWithValue("@ReleaseDate", DateTime.Now.Date);
                                    command.Parameters.AddWithValue("@Synopsis", movie.Synopsis ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@PosterUrl", movie.PosterUrl ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@BannerUrl", movie.BannerUrl ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@Rating", movie.Rating ?? (object)DBNull.Value);

                                    var result = command.ExecuteScalar();
                                    if (result != null)
                                    {
                                        movieId = Convert.ToInt32(result);
                                    }
                                    else
                                    {
                                        throw new Exception("Failed to create movie record");
                                    }
                                }
                            }
                            else
                            {
                                // Update existing movie
                                movieId = movie.MovieID;
                                var updateMovieQuery = @"
                            UPDATE Movies 
                            SET Title = @Title, Genre = @Genre, Duration = @Duration, 
                                Synopsis = @Synopsis, PosterUrl = @PosterUrl, BannerUrl = @BannerUrl, Rating = @Rating
                            WHERE MovieID = @MovieID";

                                using (var command = new SqlCommand(updateMovieQuery, connection, transaction))
                                {
                                    command.Parameters.AddWithValue("@MovieID", movieId);
                                    command.Parameters.AddWithValue("@Title", movie.Title);
                                    command.Parameters.AddWithValue("@Genre", movie.Genre ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@Duration", movie.Duration);
                                    command.Parameters.AddWithValue("@Synopsis", movie.Synopsis ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@PosterUrl", movie.PosterUrl ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@BannerUrl", movie.BannerUrl ?? (object)DBNull.Value);
                                    command.Parameters.AddWithValue("@Rating", movie.Rating ?? (object)DBNull.Value);

                                    var rowsAffected = command.ExecuteNonQuery();
                                    if (rowsAffected == 0)
                                    {
                                        throw new Exception("Movie not found or no changes made");
                                    }
                                }
                            }

                            // Insert showtime if provided (for new movies only)
                            if (showtime != null && movie.MovieID == 0)
                            {
                                var showtimeDateTime = DateTime.ParseExact($"{showtime.Date} {showtime.StartTime}",
                                    "yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture);

                                // Determine initial status
                                var initialStatus = "Upcoming";
                                if (showtimeDateTime.Date < DateTime.Now.Date)
                                    initialStatus = "Ended";
                                else if (showtimeDateTime.Date == DateTime.Now.Date)
                                {
                                    var now = DateTime.Now;
                                    var endTime = showtimeDateTime.AddMinutes(movie.Duration);
                                    if (now >= showtimeDateTime && now < endTime)
                                        initialStatus = "On Show";
                                    else if (now >= endTime)
                                        initialStatus = "Ended";
                                }

                                // Check if this exact showtime already exists to prevent duplicates
                                var checkDuplicateQuery = @"
                                    SELECT COUNT(*) FROM Showtimes 
                                    WHERE MovieID = @MovieID AND HallID = @HallID AND ShowtimeDate = @ShowtimeDate";

                                using (var checkCommand = new SqlCommand(checkDuplicateQuery, connection, transaction))
                                {
                                    checkCommand.Parameters.AddWithValue("@MovieID", movieId);
                                    checkCommand.Parameters.AddWithValue("@HallID", showtime.HallID);
                                    checkCommand.Parameters.AddWithValue("@ShowtimeDate", showtimeDateTime);

                                    var duplicateCount = Convert.ToInt32(checkCommand.ExecuteScalar());

                                    if (duplicateCount == 0)
                                    {
                                        var insertShowtimeQuery = @"
                                            INSERT INTO Showtimes (MovieID, HallID, ShowtimeDate, Price, ShowtimeStatus)
                                            VALUES (@MovieID, @HallID, @ShowtimeDate, @Price, @ShowtimeStatus)";

                                        using (var command = new SqlCommand(insertShowtimeQuery, connection, transaction))
                                        {
                                            command.Parameters.AddWithValue("@MovieID", movieId);
                                            command.Parameters.AddWithValue("@HallID", showtime.HallID);
                                            command.Parameters.AddWithValue("@ShowtimeDate", showtimeDateTime);
                                            command.Parameters.AddWithValue("@Price", showtime.Price);
                                            command.Parameters.AddWithValue("@ShowtimeStatus", initialStatus);

                                            command.ExecuteNonQuery();
                                        }
                                    }
                                    else
                                    {
                                        // Log but don't fail - showtime already exists
                                        LogActivity("Duplicate Showtime Skipped",
                                                   $"Showtime for movie {movieId} already exists for {showtimeDateTime}", movieId);
                                    }
                                }
                            }

                            transaction.Commit();

                            LogActivity($"{(movie.MovieID == 0 ? "Create" : "Update")} Movie",
                                       $"Movie '{movie.Title}' was {(movie.MovieID == 0 ? "created" : "updated")}", movieId);

                            return serializer.Serialize(new
                            {
                                success = true,
                                message = movie.MovieID == 0 ? "Movie added successfully!" : "Movie updated successfully!",
                                movieId = movieId
                            });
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
                LogError("SaveMovie", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to save the movie right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string DeleteMovie(int movieId)
        {
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    using (var transaction = connection.BeginTransaction())
                    {
                        try
                        {
                            // Get movie title for logging
                            string movieTitle = "";
                            var titleQuery = "SELECT Title FROM Movies WHERE MovieID = @MovieId";
                            using (var titleCommand = new SqlCommand(titleQuery, connection, transaction))
                            {
                                titleCommand.Parameters.AddWithValue("@MovieId", movieId);
                                movieTitle = titleCommand.ExecuteScalar()?.ToString() ?? "Unknown";
                            }

                            // 1. First, delete all tickets for this movie
                            var deleteTicketsQuery = @"
                        DELETE FROM Ticket 
                        WHERE BookingID IN (
                            SELECT BookingID FROM Bookings WHERE ShowtimeID IN (
                                SELECT ShowtimeID FROM Showtimes WHERE MovieID = @MovieId
                            )
                        )";
                            using (var command = new SqlCommand(deleteTicketsQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                var ticketsDeleted = command.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted {ticketsDeleted} tickets");
                            }

                            // 2. Delete all payments for this movie
                            var deletePaymentsQuery = @"
                        DELETE FROM Payment 
                        WHERE BookingID IN (
                            SELECT BookingID FROM Bookings WHERE ShowtimeID IN (
                                SELECT ShowtimeID FROM Showtimes WHERE MovieID = @MovieId
                            )
                        )";
                            using (var command = new SqlCommand(deletePaymentsQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                var paymentsDeleted = command.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted {paymentsDeleted} payments");
                            }

                            // 3. Delete all bookings for this movie
                            var deleteBookingsQuery = @"
                        DELETE FROM Bookings 
                        WHERE ShowtimeID IN (
                            SELECT ShowtimeID FROM Showtimes WHERE MovieID = @MovieId
                        )";
                            using (var command = new SqlCommand(deleteBookingsQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                var bookingsDeleted = command.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted {bookingsDeleted} bookings");
                            }

                            // 4. Delete all seat schedules for this movie
                            var deleteSeatsQuery = @"
                        DELETE FROM SeatSchedule 
                        WHERE ShowTimeID IN (
                            SELECT ShowtimeID FROM Showtimes WHERE MovieID = @MovieId
                        )";
                            using (var command = new SqlCommand(deleteSeatsQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                var seatsDeleted = command.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted {seatsDeleted} seat schedules");
                            }

                            // 5. Delete all showtimes for this movie
                            var deleteShowtimesQuery = "DELETE FROM Showtimes WHERE MovieID = @MovieId";
                            using (var command = new SqlCommand(deleteShowtimesQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                var showtimesDeleted = command.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted {showtimesDeleted} showtimes");
                            }

                            // 6. Finally, delete the movie
                            var deleteMovieQuery = "DELETE FROM Movies WHERE MovieID = @MovieId";
                            using (var command = new SqlCommand(deleteMovieQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                int rowsAffected = command.ExecuteNonQuery();

                                if (rowsAffected > 0)
                                {
                                    transaction.Commit();

                                    LogActivity("Delete Movie",
                                               $"Movie '{movieTitle}' and all related data deleted successfully",
                                               movieId);

                                    var serializer = new JavaScriptSerializer();
                                    return serializer.Serialize(new
                                    {
                                        success = true,
                                        message = $"Movie '{movieTitle}' and all related data deleted successfully!"
                                    });
                                }
                                else
                                {
                                    transaction.Rollback();
                                    var serializer = new JavaScriptSerializer();
                                    return serializer.Serialize(new
                                    {
                                        success = false,
                                        message = "Movie not found or already deleted."
                                    });
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            LogError("DeleteMovie Transaction", ex);
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("DeleteMovie", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new
                {
                    success = false,
                    message = "Sorry, we are unable to delete the movie right now. Please try again later."
                });
            }
        }

        [WebMethod]
        public static string DeleteMovieShowtime(int movieId, int cinemaId, string date)
        {
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    using (var transaction = connection.BeginTransaction())
                    {
                        try
                        {
                            // Get movie title for logging
                            string movieTitle = "";
                            var titleQuery = "SELECT Title FROM Movies WHERE MovieID = @MovieId";
                            using (var titleCommand = new SqlCommand(titleQuery, connection, transaction))
                            {
                                titleCommand.Parameters.AddWithValue("@MovieId", movieId);
                                movieTitle = titleCommand.ExecuteScalar()?.ToString() ?? "Unknown";
                            }

                            // Get showtime IDs to delete associated seats first
                            var getShowtimeIdsQuery = @"
                        SELECT s.ShowtimeID FROM Showtimes s
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE s.MovieID = @MovieId 
                        AND h.CinemaID = @CinemaId 
                        AND CAST(s.ShowtimeDate AS DATE) = @Date";

                            var showtimeIds = new List<int>();
                            using (var getIdsCommand = new SqlCommand(getShowtimeIdsQuery, connection, transaction))
                            {
                                getIdsCommand.Parameters.AddWithValue("@MovieId", movieId);
                                getIdsCommand.Parameters.AddWithValue("@CinemaId", cinemaId);
                                getIdsCommand.Parameters.AddWithValue("@Date", DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture));

                                using (var reader = getIdsCommand.ExecuteReader())
                                {
                                    while (reader.Read())
                                    {
                                        showtimeIds.Add(Convert.ToInt32(reader["ShowtimeID"]));
                                    }
                                }
                            }

                            // Delete seats for each showtime
                            foreach (var showtimeId in showtimeIds)
                            {
                                var deleteSeatsQuery = "DELETE FROM SeatSchedule WHERE ShowTimeID = @ShowtimeId";
                                using (var deleteSeatsCommand = new SqlCommand(deleteSeatsQuery, connection, transaction))
                                {
                                    deleteSeatsCommand.Parameters.AddWithValue("@ShowtimeId", showtimeId);
                                    deleteSeatsCommand.ExecuteNonQuery();
                                }
                            }

                            // Now delete the showtimes
                            var deleteShowtimesQuery = @"
                        DELETE s FROM Showtimes s
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        WHERE s.MovieID = @MovieId 
                        AND h.CinemaID = @CinemaId 
                        AND CAST(s.ShowtimeDate AS DATE) = @Date";

                            int deletedCount = 0;
                            using (var command = new SqlCommand(deleteShowtimesQuery, connection, transaction))
                            {
                                command.Parameters.AddWithValue("@MovieId", movieId);
                                command.Parameters.AddWithValue("@CinemaId", cinemaId);
                                command.Parameters.AddWithValue("@Date", DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture));

                                deletedCount = command.ExecuteNonQuery();
                            }

                            if (deletedCount > 0)
                            {
                                transaction.Commit();
                                LogActivity("Delete Movie Showtime",
                                           $"Deleted {deletedCount} showtimes for movie '{movieTitle}' at cinema {cinemaId} on {date}",
                                           movieId);

                                var serializer = new JavaScriptSerializer();
                                return serializer.Serialize(new
                                {
                                    success = true,
                                    message = $"Movie showtime(s) deleted successfully! ({deletedCount} showtime(s) removed)"
                                });
                            }
                            else
                            {
                                transaction.Rollback();
                                var serializer = new JavaScriptSerializer();
                                return serializer.Serialize(new
                                {
                                    success = false,
                                    message = "No showtimes found to delete for the selected criteria."
                                });
                            }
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
                LogError("DeleteMovieShowtime", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to delete movie showtime right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string CheckTimeConflict(int hallId, string date, string startTime, int duration)
        {
            try
            {
                var conflictCheck = CheckTimeConflictInternal(hallId, date, startTime, duration);

                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new
                {
                    success = true,
                    hasConflict = conflictCheck.HasConflict,
                    endTime = conflictCheck.EndTime,
                    message = conflictCheck.HasConflict ? "Time slot conflicts with existing showtime" : "Time slot is available"
                });
            }
            catch (Exception ex)
            {
                LogError("CheckTimeConflict", ex);
                var serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { success = false, message = "Sorry, we are unable to check time conflicts right now. Please try again later." });
            }
        }

        private static TimeConflictResult CheckTimeConflictInternal(int hallId, string date, string startTime, int duration)
        {
            try
            {
                var startDateTime = DateTime.ParseExact($"{date} {startTime}", "yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture);
                var endDateTime = startDateTime.AddMinutes(duration);

                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    var query = @"
                        SELECT COUNT(*) 
                        FROM Showtimes s
                        INNER JOIN Movies m ON s.MovieID = m.MovieID
                        WHERE s.HallID = @HallId
                        AND CAST(s.ShowtimeDate AS DATE) = @Date
                        AND (
                            (s.ShowtimeDate <= @StartTime AND DATEADD(minute, m.Duration, s.ShowtimeDate) > @StartTime) OR
                            (s.ShowtimeDate < @EndTime AND DATEADD(minute, m.Duration, s.ShowtimeDate) >= @EndTime) OR
                            (s.ShowtimeDate >= @StartTime AND DATEADD(minute, m.Duration, s.ShowtimeDate) <= @EndTime)
                        )";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@HallId", hallId);
                        command.Parameters.AddWithValue("@Date", startDateTime.Date);
                        command.Parameters.AddWithValue("@StartTime", startDateTime);
                        command.Parameters.AddWithValue("@EndTime", endDateTime);

                        var conflictCount = Convert.ToInt32(command.ExecuteScalar());

                        return new TimeConflictResult
                        {
                            HasConflict = conflictCount > 0,
                            EndTime = endDateTime.ToString("HH:mm")
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("CheckTimeConflictInternal", ex);
                return new TimeConflictResult
                {
                    HasConflict = true, // Return true to be safe
                    EndTime = ""
                };
            }
        }

        private static List<object> GetDetailedShowtimes(int movieId, int? cinemaId, string date)
        {
            var showtimes = new List<object>();

            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();

                    var query = @"
                        SELECT s.ShowtimeID, s.ShowtimeDate, s.Price, s.ShowtimeStatus, h.HallName, c.Name as CinemaName, c.CinemaID, m.Duration
                        FROM Showtimes s
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                        INNER JOIN Movies m ON s.MovieID = m.MovieID
                        WHERE s.MovieID = @MovieId";

                    var parameters = new List<SqlParameter>
                    {
                        new SqlParameter("@MovieId", movieId)
                    };

                    if (cinemaId.HasValue)
                    {
                        query += " AND c.CinemaID = @CinemaId";
                        parameters.Add(new SqlParameter("@CinemaId", cinemaId.Value));
                    }

                    if (!string.IsNullOrEmpty(date))
                    {
                        query += " AND CAST(s.ShowtimeDate AS DATE) = @Date";
                        parameters.Add(new SqlParameter("@Date", DateTime.ParseExact(date, "yyyy-MM-dd", CultureInfo.InvariantCulture)));
                    }

                    query += " ORDER BY s.ShowtimeDate";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddRange(parameters.ToArray());

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var showtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]);
                                var duration = Convert.ToInt32(reader["Duration"]);
                                var endTime = showtimeDate.AddMinutes(duration);

                                showtimes.Add(new
                                {
                                    showtimeId = Convert.ToInt32(reader["ShowtimeID"]),
                                    date = showtimeDate.ToString("yyyy-MM-dd"),
                                    startTime = showtimeDate.ToString("HH:mm"),
                                    endTime = endTime.ToString("HH:mm"),
                                    hallName = reader["HallName"].ToString(),
                                    cinemaName = reader["CinemaName"].ToString(),
                                    cinemaId = Convert.ToInt32(reader["CinemaID"]),
                                    price = Convert.ToDecimal(reader["Price"]),
                                    status = reader["ShowtimeStatus"].ToString()
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetDetailedShowtimes", ex);
            }

            return showtimes;
        }

        #endregion

        #region Model Classes

        public class MovieModel
        {
            public int MovieID { get; set; }
            public string Title { get; set; }
            public string Genre { get; set; }
            public int Duration { get; set; }
            public string Synopsis { get; set; }
            public string PosterUrl { get; set; }
            public string BannerUrl { get; set; }
            public string Rating { get; set; }
        }

        public class ShowtimeModel
        {
            public int HallID { get; set; }
            public string Date { get; set; }
            public string StartTime { get; set; }
            public decimal Price { get; set; }
        }

        public class ValidationResult
        {
            public bool Success { get; set; }
            public List<string> Errors { get; set; } = new List<string>();
        }

        public class TimeConflictResult
        {
            public bool HasConflict { get; set; }
            public string EndTime { get; set; }
        }

        #endregion

        #region Helper Methods

        /// <summary>
        /// Validates movie data before saving
        /// </summary>
        /// <param name="movie">Movie model to validate</param>
        /// <returns>Validation result with success flag and error messages</returns>
        public static ValidationResult ValidateMovie(MovieModel movie)
        {
            var result = new ValidationResult { Success = true, Errors = new List<string>() };

            if (string.IsNullOrWhiteSpace(movie.Title))
                result.Errors.Add("Movie title is required.");

            if (movie.Duration <= 0 || movie.Duration > 500)
                result.Errors.Add("Duration must be between 1 and 500 minutes.");

            if (string.IsNullOrWhiteSpace(movie.Genre))
                result.Errors.Add("Genre is required.");

            if (string.IsNullOrWhiteSpace(movie.Rating))
                result.Errors.Add("Rating is required.");

            // Check for duplicate movie titles (only if not updating the same movie)
            try
            {
                using (var connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    var query = "SELECT COUNT(*) FROM Movies WHERE LOWER(Title) = LOWER(@Title)";

                    if (movie.MovieID > 0)
                        query += " AND MovieID != @MovieID";

                    using (var command = new SqlCommand(query, connection))
                    {
                        command.Parameters.AddWithValue("@Title", movie.Title?.Trim());

                        if (movie.MovieID > 0)
                            command.Parameters.AddWithValue("@MovieID", movie.MovieID);

                        var count = Convert.ToInt32(command.ExecuteScalar());

                        if (count > 0)
                            result.Errors.Add("A movie with this title already exists.");
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("ValidateMovie - Duplicate Check", ex);
                result.Errors.Add("Error checking for duplicate movie titles.");
            }

            result.Success = result.Errors.Count == 0;
            return result;
        }

        /// <summary>
        /// Validates showtime data before saving
        /// </summary>
        /// <param name="showtime">Showtime model to validate</param>
        /// <returns>Validation result with success flag and error messages</returns>
        public static ValidationResult ValidateShowtime(ShowtimeModel showtime)
        {
            var result = new ValidationResult { Success = true, Errors = new List<string>() };

            if (showtime.HallID <= 0)
                result.Errors.Add("Hall selection is required.");

            if (string.IsNullOrWhiteSpace(showtime.Date))
                result.Errors.Add("Date is required.");
            else
            {
                if (DateTime.TryParseExact(showtime.Date, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var date))
                {
                    if (date.Date < DateTime.Now.Date)
                        result.Errors.Add("Cannot schedule showtimes for past dates.");
                }
                else
                {
                    result.Errors.Add("Invalid date format.");
                }
            }

            if (string.IsNullOrWhiteSpace(showtime.StartTime))
                result.Errors.Add("Start time is required.");

            if (showtime.Price <= 0)
                result.Errors.Add("Seat price must be greater than 0.");

            result.Success = result.Errors.Count == 0;
            return result;
        }

        protected void ShowError(string message)
        {
            try
            {
                lblError.Text = message;
                lblError.Visible = true;
            }
            catch (Exception ex)
            {
                LogError("ShowError", ex);
                Session["ErrorMessage"] = message;
                Response.Redirect("~/error.aspx");
            }
        }

        public static void LogActivity(string action, string details, int? relatedId = null)
        {
            try
            {
                var logEntry = new
                {
                    Timestamp = DateTime.Now,
                    Action = action,
                    Details = details,
                    RelatedId = relatedId,
                    IPAddress = HttpContext.Current?.Request?.UserHostAddress,
                    UserAgent = HttpContext.Current?.Request?.UserAgent
                };

                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var logFile = Path.Combine(logPath, $"movie_management_{DateTime.Now:yyyy-MM-dd}.log");
                    var logMessage = $"{logEntry.Timestamp:yyyy-MM-dd HH:mm:ss} - {logEntry.Action}: {logEntry.Details} (ID: {logEntry.RelatedId}, IP: {logEntry.IPAddress})";

                    File.AppendAllText(logFile, logMessage + Environment.NewLine);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Logging error: {ex.Message}");
            }
        }

        /// <summary>
        /// Logs errors for debugging and monitoring (following MovieDetails.aspx.cs pattern)
        /// </summary>
        /// <param name="method">Method name where error occurred</param>
        /// <param name="ex">Exception details</param>
        public static void LogError(string method, Exception ex)
        {
            try
            {
                var errorEntry = new
                {
                    Timestamp = DateTime.Now,
                    Method = method,
                    Message = ex.Message,
                    StackTrace = ex.StackTrace,
                    InnerException = ex.InnerException?.Message,
                    IPAddress = HttpContext.Current?.Request?.UserHostAddress
                };

                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var errorFile = Path.Combine(logPath, $"movie_errors_{DateTime.Now:yyyy-MM-dd}.log");
                    var errorMessage = $"{errorEntry.Timestamp:yyyy-MM-dd HH:mm:ss} - ERROR in {errorEntry.Method}: {errorEntry.Message}";

                    if (!string.IsNullOrEmpty(errorEntry.InnerException))
                        errorMessage += $" | Inner: {errorEntry.InnerException}";

                    errorMessage += $" | IP: {errorEntry.IPAddress}";

                    File.AppendAllText(errorFile, errorMessage + Environment.NewLine);
                }

                System.Diagnostics.Debug.WriteLine($"Error in {method}: {ex.Message}");
            }
            catch
            {
                System.Diagnostics.Debug.WriteLine($"Critical Error - Failed to log error in {method}: {ex.Message}");
            }
        }

        #endregion
    }
}
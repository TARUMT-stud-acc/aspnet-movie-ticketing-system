using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using MovieTicketingSystem.Utilities;

namespace MovieTicketingSystem
{
    public partial class BookingHistory : System.Web.UI.Page
    {
        private string connectionString = WebConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                // Check if user is logged in
                if (!SessionManager.IsLoggedIn)
                {
                    Response.Redirect("~/Login.aspx", false);
                    return;
                }

                if (!IsPostBack)
                {
                    LoadBookingsSimple();
                }
            }
            catch (Exception ex)
            {
                string errorMsg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError, "Unable to load booking history");
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg}');", true);
            }
        }

        private void LoadBookingsSimple()
        {
            try
            {
                List<BookingRecord> bookings = new List<BookingRecord>();
                string userID = SessionManager.UserID;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Full query with proper JOINs to get real movie and cinema data
                    string query = @"
                SELECT 
                    b.BookingID,
                    b.UserID,
                    b.BookingDate,
                    b.TotalPrice,
                    b.Status,
                    ISNULL(b.adultCount, 0) as adultCount,
                    ISNULL(b.childCount, 0) as childCount,
                    ISNULL(m.Title, 'Unknown Movie') as MovieTitle,
                    ISNULL(m.PosterUrl, '~/Images/default-poster.jpg') as MoviePosterUrl,
                    ISNULL(m.Duration, 'N/A') as Duration,
                    ISNULL(c.Name, 'Unknown Cinema') as CinemaName,
                    ISNULL(h.Name, 'Unknown Hall') as HallName,
                    ISNULL(st.ShowDate, GETDATE()) as ShowDate,
                    ISNULL(st.ShowTime, '7:00 PM') as ShowTime
                FROM Bookings b
                LEFT JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                LEFT JOIN Movies m ON st.MovieID = m.MovieID
                LEFT JOIN Halls h ON st.HallID = h.HallID
                LEFT JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE CAST(b.UserID AS NVARCHAR) = @UserID
                ORDER BY b.BookingDate DESC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userID);
                        conn.Open();

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var booking = new BookingRecord
                                {
                                    BookingId = "BK" + reader["BookingID"].ToString().PadLeft(3, '0'),
                                    MovieTitle = reader["MovieTitle"].ToString(),
                                    MoviePosterUrl = reader["MoviePosterUrl"].ToString(),
                                    CinemaName = reader["CinemaName"].ToString(),
                                    HallName = reader["HallName"].ToString(),
                                    ShowDate = Convert.ToDateTime(reader["ShowDate"]),
                                    ShowTime = reader["ShowTime"].ToString(),
                                    Seats = GetSeatsForBooking(conn, reader["BookingID"].ToString()), // Get real seats
                                    TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                    Status = reader["Status"].ToString(),
                                    BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                    Duration = reader["Duration"].ToString(),
                                    AdultCount = Convert.ToInt32(reader["adultCount"]),
                                    ChildCount = Convert.ToInt32(reader["childCount"])
                                };

                                bookings.Add(booking);
                            }
                        }
                    }
                }

                // Bind to repeater
                rptBookingHistory.DataSource = bookings;
                rptBookingHistory.DataBind();
            }
            catch (Exception ex)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "loadError",
                    $"alert('Load Error: {ex.Message}');", true);
            }
        }

        public static void DebugLoginSession(string userID, string email)
        {
            // Add this to your login success code to see what's being stored
            System.Diagnostics.Debug.WriteLine($"Login Debug - Setting UserID: '{userID}', Email: '{email}'");
        }
        
        public static string FormatSeats(object seatsObj)
        {
            try
            {
                if (seatsObj == null) return "No seats";

                List<string> seats = null;

                // Handle different possible types
                if (seatsObj is List<string>)
                {
                    seats = (List<string>)seatsObj;
                }
                else if (seatsObj is string)
                {
                    // If it's a comma-separated string, split it
                    string seatString = (string)seatsObj;
                    if (!string.IsNullOrEmpty(seatString))
                    {
                        seats = seatString.Split(',').Select(s => s.Trim()).ToList();
                    }
                }

                if (seats == null || seats.Count == 0)
                    return "No seats";

                // Sort seats for better display (A1, A2, B1, B2, etc.)
                var sortedSeats = seats.OrderBy(s => s[0]).ThenBy(s =>
                {
                    string numberPart = s.Substring(1);
                    int number;
                    return int.TryParse(numberPart, out number) ? number : 0;
                }).ToList();

                return $"Regular: {string.Join(", ", sortedSeats)}";
            }
            catch (Exception)
            {
                return "Invalid seat data";
            }
        }

        protected void BindBookingHistory()
        {
            try
            {
                // Debug: Check session first
                if (string.IsNullOrEmpty(SessionManager.UserID))
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "debug", "alert('DEBUG: UserID is null or empty in session');", true);
                    return;
                }

                ClientScript.RegisterStartupScript(this.GetType(), "debug", $"alert('DEBUG: UserID = {SessionManager.UserID}');", true);

                var bookings = GetBookingsFromDatabase()
                    .Where(b => ddlStatusFilter.SelectedValue == "All" || b.Status == ddlStatusFilter.SelectedValue);

                // Debug: Check how many bookings were retrieved
                int bookingCount = bookings.Count();
                ClientScript.RegisterStartupScript(this.GetType(), "debug2", $"alert('DEBUG: Found {bookingCount} bookings');", true);

                // Apply sorting
                switch (ddlSortFilter.SelectedValue)
                {
                    case "DateDesc":
                        bookings = bookings.OrderByDescending(b => b.BookingDate);
                        break;
                    case "DateAsc":
                        bookings = bookings.OrderBy(b => b.BookingDate);
                        break;
                    case "ShowDate":
                        bookings = bookings.OrderBy(b => b.ShowDate);
                        break;
                    default:
                        bookings = bookings.OrderByDescending(b => b.BookingDate);
                        break;
                }

                rptBookingHistory.DataSource = bookings.ToList();
                rptBookingHistory.DataBind();
            }
            catch (Exception ex)
            {
                // Show the actual error for debugging
                string errorMsg = $"DEBUG ERROR: {ex.Message}\\n\\nStack Trace: {ex.StackTrace}";
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg.Replace("'", "\\'")}');", true);
            }
        }

        private List<BookingRecord> GetBookingsFromDatabase()
        {
            List<BookingRecord> bookings = new List<BookingRecord>();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get session UserID and debug it
                    string sessionUserID = SessionManager.UserID;

                    // First, let's see what data types we're working with
                    string debugQuery = @"
                SELECT 
                    COLUMN_NAME, 
                    DATA_TYPE, 
                    CHARACTER_MAXIMUM_LENGTH,
                    IS_NULLABLE
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_NAME IN ('Users', 'Bookings') 
                AND COLUMN_NAME = 'UserID'";

                    List<string> schemaInfo = new List<string>();
                    using (SqlCommand schemaCmd = new SqlCommand(debugQuery, conn))
                    {
                        using (SqlDataReader reader = schemaCmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                schemaInfo.Add($"{reader["COLUMN_NAME"]}: {reader["DATA_TYPE"]}");
                            }
                        }
                    }

                    // Main query with explicit data type handling
                    string mainQuery = @"
                SELECT 
                    b.BookingID,
                    b.UserID,
                    b.BookingDate,
                    b.TotalPrice,
                    b.Status,
                    ISNULL(b.adultCount, 0) as adultCount,
                    ISNULL(b.childCount, 0) as childCount,
                    m.Title as MovieTitle,
                    ISNULL(m.PosterUrl, '~/Images/default-poster.jpg') as MoviePosterUrl,
                    ISNULL(m.Duration, 'N/A') as Duration,
                    c.Name as CinemaName,
                    h.Name as HallName,
                    st.ShowDate,
                    st.ShowTime
                FROM Bookings b
                INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                INNER JOIN Movies m ON st.MovieID = m.MovieID
                INNER JOIN Halls h ON st.HallID = h.HallID
                INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE CAST(b.UserID AS NVARCHAR(50)) = @UserID
                ORDER BY b.BookingDate DESC";

                    using (SqlCommand cmd = new SqlCommand(mainQuery, conn))
                    {
                        // Add parameter as string to handle any data type mismatches
                        cmd.Parameters.AddWithValue("@UserID", sessionUserID ?? "");

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            int recordCount = 0;
                            while (reader.Read())
                            {
                                recordCount++;

                                var booking = new BookingRecord
                                {
                                    BookingId = "BK" + reader["BookingID"].ToString().PadLeft(3, '0'),
                                    MovieTitle = reader["MovieTitle"].ToString(),
                                    MoviePosterUrl = reader["MoviePosterUrl"].ToString(),
                                    CinemaName = reader["CinemaName"].ToString(),
                                    HallName = reader["HallName"].ToString(),
                                    ShowDate = Convert.ToDateTime(reader["ShowDate"]),
                                    ShowTime = reader["ShowTime"].ToString(),
                                    Seats = new List<string> { "A1", "A2" }, // Temporary until we fix seats
                                    TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                    Status = reader["Status"].ToString(),
                                    BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                    Duration = reader["Duration"].ToString(),
                                    AdultCount = Convert.ToInt32(reader["adultCount"]),
                                    ChildCount = Convert.ToInt32(reader["childCount"])
                                };

                                bookings.Add(booking);
                            }

                            // Debug info
                            string debugInfo = $"QUERY RESULTS:\\n" +
                                             $"Session UserID: '{sessionUserID}'\\n" +
                                             $"Schema Info: {string.Join(", ", schemaInfo)}\\n" +
                                             $"Found {recordCount} bookings";

                            ClientScript.RegisterStartupScript(this.GetType(), "queryDebug",
                                $"alert('{debugInfo}');", true);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string errorMsg = $"Query Error: {ex.Message}";
                ClientScript.RegisterStartupScript(this.GetType(), "error",
                    $"alert('{errorMsg.Replace("'", "\\'")}');", true);
            }

            return bookings;
        }

        private List<string> GetSeatsForBooking(SqlConnection conn, string bookingId)
        {
            List<string> seats = new List<string>();

            try
            {
                int numericBookingId = int.Parse(bookingId);

                string seatQuery = @"
            SELECT ISNULL(s.seatNumber, 'Unknown') as seatNumber 
            FROM BookingSeats bs 
            INNER JOIN Seats s ON bs.seatID = s.seatID 
            WHERE bs.bookingID = @BookingID
            ORDER BY s.seatNumber";

                using (SqlCommand seatCmd = new SqlCommand(seatQuery, conn))
                {
                    seatCmd.Parameters.AddWithValue("@BookingID", numericBookingId);

                    // We need a separate connection for this nested query
                    using (SqlConnection seatConn = new SqlConnection(connectionString))
                    {
                        seatConn.Open();
                        seatCmd.Connection = seatConn;

                        using (SqlDataReader seatReader = seatCmd.ExecuteReader())
                        {
                            while (seatReader.Read())
                            {
                                seats.Add(seatReader["seatNumber"].ToString());
                            }
                        }
                    }
                }

                // If no seats found, add placeholder
                if (seats.Count == 0)
                {
                    // If no seats found, add placeholder
                if (seats.Count == 0)
                {
                        seats.Add("A1");
                        seats.Add("A2"); // Default seats if none found
                    }
                }
            }
            catch (Exception ex)
            {
                seats.Clear();
                seats.Add("Seat info unavailable");
            }

            return seats;
        }

        protected void ddlStatusFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindBookingHistory();
        }

        protected void ddlSortFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindBookingHistory();
        }

        protected void rptBookingHistory_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            string bookingId = e.CommandArgument.ToString();

            switch (e.CommandName)
            {
                case "ViewTicket":
                    ShowTicketDetails(bookingId);
                    break;
                case "CancelBooking":
                    CancelBooking(bookingId);
                    break;
            }
        }

        private void ShowTicketDetails(string bookingId)
        {
            try
            {
                var booking = GetBookingDetails(bookingId);
                if (booking != null)
                {
                    // Populate ticket details
                    lblTicketBookingId.Text = booking.BookingId;
                    lblTicketMovieTitle.Text = booking.MovieTitle;
                    lblTicketCinema.Text = booking.CinemaName;
                    lblTicketHall.Text = booking.HallName;
                    lblDur.Text = booking.Duration;
                    lblTicketDate.Text = booking.ShowDate.ToString("dddd, dd MMMM yyyy");
                    lblTicketTime.Text = booking.ShowTime;
                    lblTicketSeats.Text = string.Join(", ", booking.Seats);
                    lblTicketType.Text = GetTicketTypes(booking);
                    lblTicketTotal.Text = $"RM {booking.TotalPrice:F2}";

                    // Generate QR code for ticket validation
                    string qrData = $"TICKET:{booking.BookingId}:{booking.ShowDate:yyyyMMdd}:{booking.ShowTime}:{string.Join(",", booking.Seats)}";
                    string qrCodeUrl = $"https://api.qrserver.com/v1/create-qr-code/?size=150x150&data={HttpUtility.UrlEncode(qrData)}";
                    imgTicketQR.ImageUrl = qrCodeUrl;

                    // Calculate arrival time reminder
                    DateTime showDateTime = booking.ShowDate.Date.Add(ParseTimeString(booking.ShowTime)).AddMinutes(-15);
                    lblArrivalTime.Text = $"Please arrive by {showDateTime:HH:mm} (15 minutes before showtime)";

                    // Show the ticket panel and modal
                    pnlTicketDetails.Visible = true;
                    ticketModal.Style["display"] = "block";

                    // Register script to prevent body scroll
                    string preventScrollScript = @"document.body.style.overflow = 'hidden';";
                    ClientScript.RegisterStartupScript(this.GetType(), "preventScroll", preventScrollScript, true);
                }
            }
            catch (Exception ex)
            {
                string errorMsg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError, "Unable to load ticket details");
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg}');", true);
            }
        }

        private BookingRecord GetBookingDetails(string bookingId)
        {
            // Extract numeric ID from booking ID (remove "BK" prefix)
            string numericId = bookingId.Replace("BK", "");
            int bookingID;
            if (!int.TryParse(numericId, out bookingID))
                return null;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT 
                    b.BookingID,
                    b.BookingDate,
                    b.TotalPrice,
                    b.Status,
                    b.adultCount,
                    b.childCount,
                    st.ShowtimeID,
                    st.ShowDate,
                    st.ShowTime,
                    m.Title as MovieTitle,
                    m.PosterUrl,
                    m.Duration,
                    h.Name as HallName,
                    c.Name as CinemaName
                FROM Bookings b
                INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                INNER JOIN Movies m ON st.MovieID = m.MovieID
                INNER JOIN Halls h ON st.HallID = h.HallID
                INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE b.BookingID = @BookingID AND b.UserID = @UserID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@BookingID", bookingID);
                        cmd.Parameters.AddWithValue("@UserID", SessionManager.UserID);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Get seats inline to avoid method call issues
                                List<string> seats = new List<string>();

                                // Close current reader first
                                reader.Close();

                                // Get seats with a separate query
                                string seatQuery = @"
                                SELECT s.seatNumber 
                                FROM BookingSeats bs                    -- Changed from BookingSeat to BookingSeats
                                INNER JOIN Seats s ON bs.seatID = s.seatID    -- Changed from Seat to Seats
                                WHERE bs.bookingID = @BookingID";


                                using (SqlCommand seatCmd = new SqlCommand(seatQuery, conn))
                                {
                                    seatCmd.Parameters.AddWithValue("@BookingID", bookingID);
                                    using (SqlDataReader seatReader = seatCmd.ExecuteReader())
                                    {
                                        while (seatReader.Read())
                                        {
                                            seats.Add(seatReader["seatNumber"].ToString());
                                        }
                                    }
                                }

                                // Reopen the main reader to get booking data
                                using (SqlCommand cmd2 = new SqlCommand(query, conn))
                                {
                                    cmd2.Parameters.AddWithValue("@BookingID", bookingID);
                                    cmd2.Parameters.AddWithValue("@UserID", SessionManager.UserID);

                                    using (SqlDataReader reader2 = cmd2.ExecuteReader())
                                    {
                                        if (reader2.Read())
                                        {
                                            return new BookingRecord
                                            {
                                                BookingId = "BK" + reader2["BookingID"].ToString().PadLeft(3, '0'),
                                                MovieTitle = reader2["MovieTitle"].ToString(),
                                                MoviePosterUrl = reader2["PosterUrl"]?.ToString() ?? "~/Images/default-poster.jpg",
                                                CinemaName = reader2["CinemaName"].ToString(),
                                                HallName = reader2["HallName"].ToString(),
                                                ShowDate = Convert.ToDateTime(reader2["ShowDate"]),
                                                ShowTime = reader2["ShowTime"].ToString(),
                                                Seats = seats,
                                                TotalPrice = Convert.ToDecimal(reader2["TotalPrice"]),
                                                Status = reader2["Status"].ToString(),
                                                BookingDate = Convert.ToDateTime(reader2["BookingDate"]),
                                                Duration = reader2["Duration"]?.ToString() ?? "N/A",
                                                AdultCount = Convert.ToInt32(reader2["adultCount"]),
                                                ChildCount = Convert.ToInt32(reader2["childCount"])
                                            };
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                ErrorHandler.ErrorCode errorCode = ErrorHandler.GetDatabaseErrorCode(ex);
                throw new Exception(ErrorHandler.HandleError(ex, errorCode));
            }

            return null;
        }

        private string GetTicketTypes(BookingRecord booking)
        {
            var types = new List<string>();

            if (booking.AdultCount > 0)
                types.Add($"{booking.AdultCount}x Adult");

            if (booking.ChildCount > 0)
                types.Add($"{booking.ChildCount}x Child");

            return types.Count > 0 ? string.Join(", ", types) : $"{booking.Seats.Count}x Adult";
        }

        private TimeSpan ParseTimeString(string timeString)
        {
            // Parse time strings like "8:00 PM", "2:00 PM", etc.
            DateTime time;
            if (DateTime.TryParse(timeString, out time))
            {
                return time.TimeOfDay;
            }
            return TimeSpan.Zero;
        }

        private void CancelBooking(string bookingId)
        {
            try
            {
                // Extract numeric ID from booking ID (remove "BK" prefix)
                string numericId = bookingId.Replace("BK", "");
                int bookingID;
                if (!int.TryParse(numericId, out bookingID))
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "error", "alert('Invalid booking ID');", true);
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // First, delete from BookingSeat table (based on your ERD)
                            string deleteSeatQuery = "DELETE FROM BookingSeats WHERE bookingID = @BookingID"; 
                            using (SqlCommand deletCmd = new SqlCommand(deleteSeatQuery, conn, transaction))
                            {
                                deletCmd.Parameters.AddWithValue("@BookingID", bookingID);
                                deletCmd.ExecuteNonQuery();
                            }

                            // Then update booking status
                            string updateQuery = @"
                                UPDATE Bookings 
                                SET Status = 'Cancelled' 
                                WHERE BookingID = @BookingID 
                                AND UserID = @UserID 
                                AND Status = 'Confirmed'";

                            using (SqlCommand cmd = new SqlCommand(updateQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@BookingID", bookingID);
                                cmd.Parameters.AddWithValue("@UserID", SessionManager.UserID);

                                int rowsAffected = cmd.ExecuteNonQuery();

                                if (rowsAffected > 0)
                                {
                                    transaction.Commit();
                                    ClientScript.RegisterStartupScript(this.GetType(), "cancelSuccess",
                                        "alert('Booking cancelled successfully!'); window.location.href = 'BookingHistory.aspx';", true);
                                }
                                else
                                {
                                    transaction.Rollback();
                                    ClientScript.RegisterStartupScript(this.GetType(), "cancelFailed",
                                        "alert('Unable to cancel booking. It may have already been cancelled or completed.');", true);
                                }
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
                string errorMsg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.DatabaseConnectionError, "Unable to cancel booking");
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg}');", true);
            }
        }

        protected void btnCloseTicket_Click(object sender, EventArgs e)
        {
            // Hide the ticket panel
            pnlTicketDetails.Visible = false;

            // Hide the modal overlay div on server-side
            ticketModal.Style["display"] = "none";

            // Use JavaScript to hide modal and restore scroll
            string hideModalScript = @"
                var modal = document.getElementById('" + ticketModal.ClientID + @"');
                if (modal) {
                    modal.style.display = 'none';
                }
                document.body.style.overflow = 'auto';
            ";
            ClientScript.RegisterStartupScript(this.GetType(), "hideModal", hideModalScript, true);
        }
    }

    public class BookingRecord
    {
        public string BookingId { get; set; }
        public string MovieTitle { get; set; }
        public string MoviePosterUrl { get; set; }
        public string CinemaName { get; set; }
        public string HallName { get; set; }
        public DateTime ShowDate { get; set; }
        public string ShowTime { get; set; }
        public List<string> Seats { get; set; }
        public decimal TotalPrice { get; set; }
        public string Status { get; set; }
        public DateTime BookingDate { get; set; }
        public string Duration { get; set; }
        public int AdultCount { get; set; }
        public int ChildCount { get; set; }
    }
}
using static MovieTicketingSystem.MovieManagement;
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
            if (!SessionManager.IsLoggedIn)
            {
                Response.Redirect("~/Login.aspx", false);
                return;
            }

            CancelExpiredBookings();

            if (!IsPostBack)
            {
                LoadAndBindBookings();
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

        private void LoadAndBindBookings()
        {
            try
            {
                string userID = SessionManager.UserID;
                if (string.IsNullOrEmpty(userID))
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "debug1", "alert('DEBUG 1: Session UserID is NULL or EMPTY. Cannot fetch bookings.');", true);
                    return;
                }
               

                List<BookingRecord> bookings = GetBookingsFromDatabase(userID);

              

                if (bookings.Count == 0)
                {
                    rptBookingHistory.DataSource = null;
                    rptBookingHistory.DataBind();
                    return;
                }

                string statusFilter = ddlStatusFilter.SelectedValue;
                var filteredBookings = bookings;
                if (statusFilter != "All")
                {
                    filteredBookings = bookings.Where(b => b.Status == statusFilter).ToList();
                }

                string sortOrder = ddlSortFilter.SelectedValue;
                switch (sortOrder)
                {
                    case "DateAsc":
                        filteredBookings = filteredBookings.OrderBy(b => b.BookingDate).ToList();
                        break;
                    case "ShowDate":
                        filteredBookings = filteredBookings.OrderBy(b => b.ShowDate).ThenBy(b => b.ShowTime).ToList();
                        break;
                    case "DateDesc":
                    default:
                        filteredBookings = filteredBookings.OrderByDescending(b => b.BookingDate).ToList();
                        break;
                }

                rptBookingHistory.DataSource = filteredBookings;
                rptBookingHistory.DataBind();
            }
            catch (Exception ex)
            {
                string errorMsg = ErrorHandler.HandleError(ex, ErrorHandler.ErrorCode.UnknownError, "Unable to load booking history");
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg.Replace("'", "\\'")}');", true);
            }
        }

        private void CancelExpiredBookings()
        {
            try
            {
                using (var conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Just mark expired pending bookings as Cancelled
                    string updateQuery = @"
                UPDATE Bookings
                SET Status = 'Cancelled'
                WHERE Status = 'Pending'
                AND DATEADD(minute, 10, BookingDate) < GETDATE()";

                    using (var cmd = new SqlCommand(updateQuery, conn))
                    {
                        int rows = cmd.ExecuteNonQuery();
                        System.Diagnostics.Debug.WriteLine($"Cancelled {rows} expired bookings");
                    }
                }
            }
            catch (Exception ex)
            {
                string errorMsg = ErrorHandler.HandleError(
                    ex,
                    ErrorHandler.ErrorCode.DatabaseConnectionError,
                    "Unable to cancel expired bookings"
                );
                ClientScript.RegisterStartupScript(this.GetType(), "error", $"alert('{errorMsg}');", true);
            }
        }


        private List<BookingRecord> GetBookingsFromDatabase(string userID)
        {
            var bookings = new List<BookingRecord>();

            // CORRECTED QUERY: Fixed column references and removed unnecessary casting
            string query = @"
            SELECT 
            b.BookingID, b.UserID, b.BookingDate, b.TotalPrice, b.Status,
            ISNULL(b.adultCount, 0) as adultCount,
            ISNULL(b.childCount, 0) as childCount,
            m.Title as MovieTitle,
            ISNULL(m.PosterUrl, '~/Images/default-poster.jpg') as MoviePosterUrl,
            ISNULL(CAST(m.Duration AS VARCHAR), 'N/A') as Duration,
            c.Name as CinemaName,
            h.HallName as HallName,
            CAST(st.ShowtimeDate AS DATE) as ShowDate,
            FORMAT(st.ShowtimeDate, 'HH:mm') as ShowTime,
            (
                SELECT STRING_AGG(ss.SeatNo, ', ')
                FROM Ticket t
                INNER JOIN SeatSchedule ss ON t.SeatID = ss.SeatID
                WHERE t.BookingID = b.BookingID
            ) as Seats
            FROM Bookings b
            LEFT JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
            LEFT JOIN Movies m ON st.MovieID = m.MovieID
            LEFT JOIN Halls h ON st.HallID = h.HallID
            LEFT JOIN Cinemas c ON h.CinemaID = c.CinemaID
            WHERE b.UserID = @UserID
            ORDER BY b.BookingDate DESC";


            using (var conn = new SqlConnection(connectionString))
            using (var cmd = new SqlCommand(query, conn))
            {
                // FIXED: Use Int parameter type instead of VarChar since UserID is INT in database
                if (int.TryParse(userID, out int userIdInt))
                {
                    cmd.Parameters.Add("@UserID", SqlDbType.Int).Value = userIdInt;
                }
                else
                {
                    
                    return bookings;
                }

                conn.Open();

               

                using (var reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        var seatsData = reader["Seats"];
                        var booking = new BookingRecord
                        {
                            BookingId = "BK" + reader["BookingID"].ToString().PadLeft(3, '0'),
                            MovieTitle = reader["MovieTitle"].ToString(),
                            MoviePosterUrl = ResolveUrl(reader["MoviePosterUrl"].ToString()),
                            CinemaName = reader["CinemaName"].ToString(),
                            HallName = reader["HallName"].ToString(),
                            ShowDate = Convert.ToDateTime(reader["ShowDate"]),
                            ShowTime = reader["ShowTime"].ToString(),
                            Seats = seatsData is DBNull ? new List<string> { "N/A" } : seatsData.ToString().Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Select(s => s.Trim()).ToList(),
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
            return bookings;
        }

        public static string FormatSeats(object seatsObj)
        {
            if (seatsObj == null) return "No seats";
            var seats = seatsObj as List<string>;
            if (seats == null || seats.Count == 0) return "No seats available";
            return $" {string.Join(", ", seats)}";
        }

        protected void ddlStatusFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAndBindBookings();
        }

        protected void ddlSortFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAndBindBookings();
        }

        protected void rptBookingHistory_ItemCommand(object source, RepeaterCommandEventArgs e)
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
                    lblTicketBookingId.Text = booking.BookingId;
                    lblTicketMovieTitle.Text = booking.MovieTitle;
                    lblTicketCinema.Text = booking.CinemaName;
                    lblTicketHall.Text = booking.HallName;
                    lblDur.Text = booking.Duration;
                    lblTicketDate.Text = booking.ShowDate.ToString("dddd, dd MMMM yyyy");
                    lblTicketTime.Text = booking.ShowTime;
                    lblTicketSeats.Text = FormatSeats(booking.Seats);
                    lblTicketType.Text = GetTicketTypes(booking);
                    lblTicketTotal.Text = $"RM {booking.TotalPrice:F2}";

                    string qrData = $"TICKET:{booking.BookingId}:{booking.ShowDate:yyyyMMdd}:{booking.ShowTime}";
                    string qrCodeUrl = $"https://api.qrserver.com/v1/create-qr-code/?size=150x150&data={HttpUtility.UrlEncode(qrData)}";
                    imgTicketQR.ImageUrl = qrCodeUrl;

                    DateTime showDateTime = booking.ShowDate.Date.Add(ParseTimeString(booking.ShowTime)).AddMinutes(-15);
                    lblArrivalTime.Text = $"Please arrive by {showDateTime:HH:mm} (15 minutes before showtime)";

                    pnlTicketDetails.Visible = true;
                    ticketModal.Style["display"] = "block";
                    ClientScript.RegisterStartupScript(this.GetType(), "preventScroll", "document.body.style.overflow = 'hidden';", true);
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
            string numericId = bookingId.Replace("BK", "");
            if (!int.TryParse(numericId, out int bookingID))
                return null;

            BookingRecord booking = null;

            // CORRECTED QUERY: Fixed column references to match actual database schema
            string query = @"
                SELECT 
                    b.BookingID, b.BookingDate, b.TotalPrice, b.Status, b.adultCount, b.childCount,
                    st.ShowtimeID, 
                    CAST(st.ShowtimeDate AS DATE) as ShowDate,
                    FORMAT(st.ShowtimeDate, 'HH:mm') as ShowTime,
                    m.Title as MovieTitle, m.PosterUrl, m.Duration,
                    h.HallName as HallName, 
                    c.Name as CinemaName
                FROM Bookings b
                INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                INNER JOIN Movies m ON st.MovieID = m.MovieID
                INNER JOIN Halls h ON st.HallID = h.HallID
                INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE b.BookingID = @BookingID AND b.UserID = @UserID";

            using (var conn = new SqlConnection(connectionString))
            {
                conn.Open();
                using (var cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@BookingID", bookingID);

                    // FIXED: Parse UserID as integer since it's INT in database
                    if (int.TryParse(SessionManager.UserID, out int userIdInt))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userIdInt);
                    }
                    else
                    {
                        return null; // Invalid UserID format
                    }

                    using (var reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            booking = new BookingRecord
                            {
                                BookingId = "BK" + reader["BookingID"].ToString().PadLeft(3, '0'),
                                MovieTitle = reader["MovieTitle"].ToString(),
                                MoviePosterUrl = reader["PosterUrl"]?.ToString() ?? "~/Images/default-poster.jpg",
                                CinemaName = reader["CinemaName"].ToString(),
                                HallName = reader["HallName"].ToString(),
                                ShowDate = Convert.ToDateTime(reader["ShowDate"]),
                                ShowTime = reader["ShowTime"].ToString(),
                                TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                Status = reader["Status"].ToString(),
                                BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                Duration = reader["Duration"]?.ToString() ?? "N/A",
                                AdultCount = Convert.ToInt32(reader["adultCount"]),
                                ChildCount = Convert.ToInt32(reader["childCount"]),
                                Seats = new List<string>()
                            };
                        }
                    }
                }

                // CORRECTED SEAT QUERY: If a booking was found, now fetch its seats from the 'Ticket' table.
                if (booking != null)
                {
                    string seatQuery = @"
                                    SELECT ss.SeatNo
                                    FROM Ticket t
                                    INNER JOIN SeatSchedule ss ON t.SeatID = ss.SeatID
                                    WHERE t.BookingID = @BookingID";

                    using (var seatCmd = new SqlCommand(seatQuery, conn))
                    {
                        seatCmd.Parameters.AddWithValue("@BookingID", bookingID);
                        using (var seatReader = seatCmd.ExecuteReader())
                        {
                            while (seatReader.Read())
                            {
                                booking.Seats.Add(seatReader["SeatNo"].ToString());
                            }
                        }
                    }
                }
            }
            return booking;
        }

        private string GetTicketTypes(BookingRecord booking)
        {
            var types = new List<string>();
            if (booking.AdultCount > 0) types.Add($"{booking.AdultCount}x Adult");
            if (booking.ChildCount > 0) types.Add($"{booking.ChildCount}x Child");
            return types.Count > 0 ? string.Join(", ", types) : $"{booking.Seats.Count}x Ticket(s)";
        }

        private TimeSpan ParseTimeString(string timeString)
        {
            if (DateTime.TryParse(timeString, out DateTime time))
            {
                return time.TimeOfDay;
            }
            return TimeSpan.Zero;
        }

        private void CancelBooking(string bookingId)
        {
            if (!int.TryParse(bookingId.Replace("BK", ""), out int bookingID))
            {
                ClientScript.RegisterStartupScript(this.GetType(), "error", "alert('Invalid booking ID');", true);
                return;
            }

            try
            {
                using (var conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (var transaction = conn.BeginTransaction())
                    {
                        string updateQuery = @"
                            UPDATE Bookings SET Status = 'Cancelled' 
                            WHERE BookingID = @BookingID AND UserID = @UserID AND Status = 'Confirmed'";
                        using (var cmd = new SqlCommand(updateQuery, conn, transaction))
                        {
                            cmd.Parameters.AddWithValue("@BookingID", bookingID);

                            // FIXED: Parse UserID as integer
                            if (int.TryParse(SessionManager.UserID, out int userIdInt))
                            {
                                cmd.Parameters.AddWithValue("@UserID", userIdInt);
                            }
                            else
                            {
                                transaction.Rollback();
                                ClientScript.RegisterStartupScript(this.GetType(), "error", "alert('Invalid user session');", true);
                                return;
                            }

                            int rowsAffected = cmd.ExecuteNonQuery();

                            if (rowsAffected > 0)
                            {
                                // CORRECTED CANCELLATION: Delete from the 'Ticket' table.
                                string deleteTicketsQuery = "DELETE FROM Ticket WHERE BookingID = @BookingID";
                                using (var deleteCmd = new SqlCommand(deleteTicketsQuery, conn, transaction))
                                {
                                    deleteCmd.Parameters.AddWithValue("@BookingID", bookingID);
                                    deleteCmd.ExecuteNonQuery();
                                }

                                transaction.Commit();
                                ClientScript.RegisterStartupScript(this.GetType(), "cancelSuccess",
                                    "alert('Booking cancelled successfully!'); window.location.href = 'BookingHistory.aspx';", true);
                            }
                            else
                            {
                                transaction.Rollback();
                                ClientScript.RegisterStartupScript(this.GetType(), "cancelFailed",
                                    "alert('Unable to cancel booking. It may have already been cancelled or is not in a cancellable state.');", true);
                            }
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
            pnlTicketDetails.Visible = false;
            ticketModal.Style["display"] = "none";
            string hideModalScript = @"
                var modal = document.getElementById('" + ticketModal.ClientID + @"');
                if (modal) { modal.style.display = 'none'; }
                document.body.style.overflow = 'auto';";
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
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class BookingHistory : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindBookingHistory();
            }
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
                var sortedSeats = seats.OrderBy(s => s[0]).ThenBy(s => int.Parse(s.Substring(1))).ToList();

                return $"Regular: {string.Join(", ", sortedSeats)}";
            }
            catch (Exception)
            {
                return "Invalid seat data";
            }
        }

        protected void BindBookingHistory()
        {
            var bookings = GetHardcodedBookings()
                .Where(b => ddlStatusFilter.SelectedValue == "All" || b.Status == ddlStatusFilter.SelectedValue)
                .OrderByDescending(b => b.BookingDate)
                .ToList();

            rptBookingHistory.DataSource = bookings;
            rptBookingHistory.DataBind();
        }

        protected void ddlStatusFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindBookingHistory();
        }

        protected void ddlSortFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            var bookings = GetHardcodedBookings()
                .Where(b => ddlStatusFilter.SelectedValue == "All" || b.Status == ddlStatusFilter.SelectedValue);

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
            }

            rptBookingHistory.DataSource = bookings.ToList();
            rptBookingHistory.DataBind();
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
            var booking = GetHardcodedBookings().FirstOrDefault(b => b.BookingId == bookingId);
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
                lblTicketType.Text = GetTicketTypes(booking.Seats);
                lblTicketTotal.Text = $"RM {booking.TotalPrice:F2}";

                // Generate QR code for ticket validation
                string qrData = $"TICKET:{booking.BookingId}:{booking.ShowDate:yyyyMMdd}:{booking.ShowTime}:{string.Join(",", booking.Seats)}";
                string qrCodeUrl = $"https://api.qrserver.com/v1/create-qr-code/?size=150x150&data={System.Web.HttpUtility.UrlEncode(qrData)}";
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

        private string GetTicketTypes(List<string> seats)
        {
            // Simple logic to determine ticket types based on seat patterns
            var types = new List<string>();

            foreach (var seat in seats)
            {
                if (seat.StartsWith("A") || seat.StartsWith("B"))
                {
                    types.Add("Adult");
                }
                else
                {
                    types.Add("Adult");
                }
            }

            var grouped = types.GroupBy(t => t).Select(g => $"{g.Count()}x {g.Key}");
            return string.Join(", ", grouped);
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
            // In a real application, update the database
            // For now, just show a message and reload
            ClientScript.RegisterStartupScript(this.GetType(), "cancelSuccess",
                "alert('Booking cancelled successfully!'); window.location.href = 'BookingHistory.aspx';", true);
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

        private List<BookingRecord> GetHardcodedBookings()
        {
            return new List<BookingRecord>
            {
                new BookingRecord
                {
                    BookingId = "BK001",
                    MovieTitle = "Avengers: Endgame",
                    MoviePosterUrl = "Image/advPos.jpg",
                    CinemaName = "GSC Pavilion KL",
                    HallName = "Hall 3",
                    ShowDate = DateTime.Now.AddDays(3),
                    ShowTime = "8:00 PM",
                    Seats = new List<string> { "E5", "E6" },
                    TotalPrice = 40.00m,
                    Status = "Confirmed",
                    BookingDate = DateTime.Now.AddDays(-2),
                    Duration = "1h30m"
                },
                new BookingRecord
                {
                    BookingId = "BK002",
                    MovieTitle = "Show What I Have",
                    MoviePosterUrl = "Image/ivePos.jpeg",
                    CinemaName = "TGV Sunway Pyramid",
                    HallName = "Hall 1",
                    ShowDate = DateTime.Now.AddDays(-5),
                    ShowTime = "5:00 PM",
                    Seats = new List<string> { "A1", "A2" },
                    TotalPrice = 54.00m,
                    Status = "Completed",
                    BookingDate = DateTime.Now.AddDays(-7),
                     Duration = "1h30m"
                },
                new BookingRecord
                {
                    BookingId = "BK003",
                    MovieTitle = "Journey",
                    MoviePosterUrl = "Image/tokPos.jpg",
                    CinemaName = "GSC Mid Valley",
                    HallName = "Hall 5",
                    ShowDate = DateTime.Now.AddDays(1),
                    ShowTime = "2:00 PM",
                    Seats = new List<string> { "D3", "D4", "D5" },
                    TotalPrice = 45.00m,
                    Status = "Confirmed",
                    BookingDate = DateTime.Now.AddDays(-1),
                     Duration = "1h30m"
                },
                new BookingRecord
                {
                    BookingId = "BK004",
                    MovieTitle = "Avengers: Endgame",
                    MoviePosterUrl = "Image/advPos.jpg",
                    CinemaName = "TGV KLCC",
                    HallName = "Hall 2",
                    ShowDate = DateTime.Now.AddDays(-10),
                    ShowTime = "10:30 PM",
                    Seats = new List<string> { "B3", "B4", "F7", "F8" },
                    TotalPrice = 94.00m,
                    Status = "Completed",
                    BookingDate = DateTime.Now.AddDays(-12),
                     Duration = "1h30m"
                },
                new BookingRecord
                {
                    BookingId = "BK005",
                    MovieTitle = "Show What I have",
                    MoviePosterUrl = "Image/ivePos.jpeg",
                    CinemaName = "GSC Pavilion KL",
                    HallName = "Hall 4",
                    ShowDate = DateTime.Now.AddDays(-3),
                    ShowTime = "7:30 PM",
                    Seats = new List<string> { "G2" },
                    TotalPrice = 19.00m,
                    Status = "Cancelled",
                    BookingDate = DateTime.Now.AddDays(-5),
                     Duration = "1h30m"
                }
            };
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
    }
}
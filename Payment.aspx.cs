using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class Payment : System.Web.UI.Page
    {
        private DateTime PaymentStartTime
        {
            get
            {
                if (ViewState["PaymentStartTime"] == null)
                    ViewState["PaymentStartTime"] = DateTime.Now;
                return (DateTime)ViewState["PaymentStartTime"];
            }
            set
            {
                ViewState["PaymentStartTime"] = value;
            }
        }

        private void GenerateBookingId()
        {
            // Generate a unique booking ID based on current date and time
            string datePart = DateTime.Now.ToString("yyyyMMdd");
            string timePart = DateTime.Now.ToString("HHmmss");
            Random random = new Random();
            string randomPart = random.Next(100, 999).ToString();

            string bookingId = $"BK{datePart}{randomPart}";
            lblBookingId.Text = bookingId;

            // Store booking ID in ViewState for later use
            ViewState["BookingId"] = bookingId;
        }

        protected void BtnCancelBooking_Click(object sender, EventArgs e)
        {
            string paymentDetails = "canceled";
            ShowPaymentResult("canceled", ViewState["BookingId"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
        }


        private string SelectedPaymentMethod
        {
            get
            {
                return ViewState["SelectedPaymentMethod"] as string ?? "";
            }
            set
            {
                ViewState["SelectedPaymentMethod"] = value;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Initialize payment start time
                PaymentStartTime = DateTime.Now;

                // Load booking details from query string
                LoadBookingDetails();

                // Populate bank options
                PopulateBankOptions();
            }
            RegisterCountdownScript();
            // Always check if payment time has expired
            CheckPaymentTimeout();
        }

        private void PopulateBankOptions()
        {
            rblBankOptions.Items.Clear();
            rblBankOptions.Items.Add(new ListItem("Maybank2u", "maybank"));
            rblBankOptions.Items.Add(new ListItem("CIMB Clicks", "cimb"));
            rblBankOptions.Items.Add(new ListItem("Public Bank", "publicbank"));
            rblBankOptions.Items.Add(new ListItem("Hong Leong Bank", "hongleong"));
            rblBankOptions.Items.Add(new ListItem("RHB Bank", "rhb"));
            rblBankOptions.Items.Add(new ListItem("AmBank", "ambank"));
        }

        private void LoadBookingDetails()
        {
            // Get parameters from query string
            string movieId = Request.QueryString["movieId"];
            string date = Request.QueryString["date"];
            string cinemaId = Request.QueryString["cinemaId"];
            string showtimeId = Request.QueryString["showtimeId"];
            string seats = Request.QueryString["seats"];
            string adultCount = Request.QueryString["adult"];
            string childElderlyCount = Request.QueryString["childElderly"];
            string voucherCode = Request.QueryString["voucher"];
            string discountAmount = Request.QueryString["discount"];

            if (string.IsNullOrEmpty(movieId) || string.IsNullOrEmpty(seats))
            {
                Response.Redirect("SeatSelection.aspx");
                return;
            }

            // Generate and set booking ID
            GenerateBookingId();

            // Load movie, cinema, and showtime details
            var movie = GetMovieById(int.Parse(movieId));
            var cinema = GetCinemaById(int.Parse(cinemaId));
            var showtime = GetShowtimeById(int.Parse(showtimeId));

            if (movie != null && cinema != null && showtime != null)
            {
                // Set booking details
                lblMovieTitle.Text = movie.Title;
                lblCinemaName.Text = cinema.TheaterName;
                lblShowDate.Text = DateTime.Parse(date).ToString("dddd, dd MMMM yyyy");
                lblShowTime.Text = showtime.ShowTime;

                // Process seats - all seats are now regular seats
                var selectedSeats = seats.Split(',').ToList();

                // Display seats
                lblSelectedSeats.Text = string.Join(", ", selectedSeats.OrderBy(s => s[0]).ThenBy(s => int.Parse(s.Substring(1))));

                // Calculate pricing
                decimal ticketPrice = decimal.Parse(showtime.Price);
                decimal adultPrice = ticketPrice;
                decimal childElderlyPrice = ticketPrice * 0.8m;

                int adults = int.Parse(adultCount ?? "0");
                int childElderly = int.Parse(childElderlyCount ?? "0");

                // Show pricing breakdown
                if (adults > 0)
                {
                    divAdultTickets.Visible = true;
                    lblAdultQuantity.Text = adults.ToString();
                    lblAdultPrice.Text = adultPrice.ToString("F2");
                    lblAdultTotal.Text = (adults * adultPrice).ToString("F2");
                }

                if (childElderly > 0)
                {
                    divChildElderlyTickets.Visible = true;
                    lblChildElderlyQuantity.Text = childElderly.ToString();
                    lblChildElderlyPrice.Text = childElderlyPrice.ToString("F2");
                    lblChildElderlyTotal.Text = (childElderly * childElderlyPrice).ToString("F2");
                }

                // Calculate totals - removed couple seat calculations
                decimal subtotal = (adults * adultPrice) + (childElderly * childElderlyPrice);
                decimal discount = decimal.Parse(discountAmount ?? "0");
                decimal finalTotal = subtotal - discount;

                lblSubtotal.Text = subtotal.ToString("F2");

                if (discount > 0)
                {
                    divDiscount.Visible = true;
                    lblVoucherCode.Text = voucherCode;
                    lblDiscountAmount.Text = discount.ToString("F2");
                }

                lblFinalTotal.Text = finalTotal.ToString("F2");

                // Store values for processing - FIXED: Using serializable class instead of anonymous type
                ViewState["FinalTotal"] = finalTotal;
                ViewState["BookingDetails"] = new BookingDetails
                {
                    MovieId = movieId,
                    Date = date,
                    CinemaId = cinemaId,
                    ShowtimeId = showtimeId,
                    Seats = seats,
                    AdultCount = adults,
                    ChildElderlyCount = childElderly,
                    VoucherCode = voucherCode,
                    Discount = discount,
                    Total = finalTotal
                };
            }
        }

        private void RegisterCountdownScript()
        {
            // Calculate remaining time on server-side
            TimeSpan elapsed = DateTime.Now - PaymentStartTime;
            TimeSpan remaining = TimeSpan.FromMinutes(5) - elapsed;

            if (remaining.TotalSeconds <= 0)
            {
                ShowPaymentResult("timeout", "", "", "");
                return;
            }

            // Get total remaining seconds for JavaScript countdown
            int remainingSeconds = (int)remaining.TotalSeconds;

            // Register JavaScript countdown that updates every second
            string countdownScript = $@"
        <script type='text/javascript'>
            var timeLeft = {remainingSeconds};
            var countdownTimer;
            
            function updateCountdown() {{
                if (timeLeft <= 0) {{
                    document.getElementById('{lblCountdown.ClientID}').innerHTML = '00:00';
                    clearInterval(countdownTimer);
                    
                    // Auto-submit timeout after countdown reaches zero
                    setTimeout(function() {{
                        __doPostBack('{btnTimeoutHidden.UniqueID}', '');
                    }}, 1000);
                    return;
                }}
                
                var minutes = Math.floor(timeLeft / 60);
                var seconds = timeLeft % 60;
                
                var display = minutes.toString().padStart(2, '0') + ':' + 
                             seconds.toString().padStart(2, '0');
                
                document.getElementById('{lblCountdown.ClientID}').innerHTML = display;
                timeLeft--;
            }}
            
            // Start the countdown immediately
            updateCountdown();
            
            // Then update every second
            countdownTimer = setInterval(updateCountdown, 1000);
            
            // Warning at 1 minute remaining
            setTimeout(function() {{
                if (timeLeft > 0 && timeLeft <= 60) {{
                    document.getElementById('{lblCountdown.ClientID}').style.color = '#ff4444';
                    document.getElementById('{lblCountdown.ClientID}').style.fontWeight = 'bold';
                }}
            }}, (timeLeft - 60) * 1000);
        </script>";

            ClientScript.RegisterStartupScript(this.GetType(), "countdownScript", countdownScript, false);
        }

        protected void PaymentMethod_Click(object sender, EventArgs e)
        {
            LinkButton clickedButton = sender as LinkButton;
            string paymentMethod = clickedButton.CommandArgument;

            SelectedPaymentMethod = paymentMethod;

            // Reset all payment method styles
            lnkEWallet.CssClass = "payment-option";
            lnkOnlineBanking.CssClass = "payment-option";
            lnkCreditCard.CssClass = "payment-option";

            // Hide all payment detail sections first
            divCardDetails.Visible = false;
            divBankSelection.Visible = false;
            divEWalletQR.Visible = false;

            // Highlight selected payment method and show relevant section
            switch (paymentMethod)
            {
                case "ewallet":
                    lnkEWallet.CssClass = "payment-option selected";
                    divEWalletQR.Visible = true;
                    GenerateQRCode();
                    break;
                case "banking":
                    lnkOnlineBanking.CssClass = "payment-option selected";
                    divBankSelection.Visible = true;
                    btnProceedPayment.Text = "I have Approve Payment";
                    break;
                case "card":
                    lnkCreditCard.CssClass = "payment-option selected";
                    divCardDetails.Visible = true;
                    break;
            }

            // Show the proceed button
            btnProceedPayment.Visible = true;
        }

        protected void BtnTimeoutHidden_Click(object sender, EventArgs e)
        {
            // Handle timeout when countdown reaches zero
            ShowPaymentResult("timeout", "", "", "");
        }

        private void GenerateQRCode()
        {
            // Generate QR code data with payment information
            decimal amount = (decimal)ViewState["FinalTotal"];
            string bookingId = ViewState["BookingId"].ToString();

            // Create QR code content (you can format this according to your payment gateway requirements)
            string qrContent = $"PAY:{amount}:BOOKING:{bookingId}:CINEMA_PAYMENT";

            // For demo purposes, we'll use a QR code generator URL
            // In production, you might want to use a proper QR code library
            string qrCodeUrl = $"https://api.qrserver.com/v1/create-qr-code/?size=200x200&data={HttpUtility.UrlEncode(qrContent)}";

            imgQRCode.ImageUrl = qrCodeUrl;
            lblQRInstructions.Text = $"Scan this QR code with your e-wallet app to pay RM {amount:F2}";
        }

        protected void BtnProceedPayment_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(SelectedPaymentMethod))
            {
                lblPaymentError.Text = "Please select a payment method.";
                lblPaymentError.Visible = true;
                return;
            }

            // Validate based on selected payment method
            bool isValid = true;
            string errorMessage = "";

            switch (SelectedPaymentMethod)
            {
                case "card":
                    // For card payments, validation is handled by ASP.NET validators
                    if (!Page.IsValid)
                    {
                        return;
                    }
                    break;

                case "banking":
                    // Check if a bank is selected
                    if (string.IsNullOrEmpty(rblBankOptions.SelectedValue))
                    {
                        isValid = false;
                        errorMessage = "Please select a bank for online banking payment.";
                    }
                    break;

                case "ewallet":
                    // For e-wallet, we assume QR code scanning is the validation
                    // In a real implementation, you'd check with the payment gateway
                    break;
            }

            if (!isValid)
            {
                lblPaymentError.Text = errorMessage;
                lblPaymentError.Visible = true;
                return;
            }

            // Hide error message if validation passes
            lblPaymentError.Visible = false;

            // Check timeout one more time
            CheckPaymentTimeout();

            // Process payment based on selected method
            ProcessPayment();
        }

        // Custom validator for expiry date to check if card has expired
        protected void cvExpiryDate_ServerValidate(object source, ServerValidateEventArgs args)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(args.Value))
                {
                    args.IsValid = false;
                    return;
                }

                // Check if it matches MM/YY pattern first
                if (!System.Text.RegularExpressions.Regex.IsMatch(args.Value, @"^(0[1-9]|1[0-2])\/\d{2}$"))
                {
                    args.IsValid = false;
                    return;
                }

                var parts = args.Value.Split('/');
                int month = int.Parse(parts[0]);
                int year = 2000 + int.Parse(parts[1]);
                var expiryDate = new DateTime(year, month, DateTime.DaysInMonth(year, month));

                args.IsValid = expiryDate >= DateTime.Now;
            }
            catch
            {
                args.IsValid = false;
            }
        }

        private void ProcessPayment()
        {
            // Simulate payment processing time
            System.Threading.Thread.Sleep(2000);

            // For demo purposes, randomly simulate success/failure (90% success rate)
            Random random = new Random();
            bool paymentSuccess = random.Next(1, 11) <= 9; // 90% success rate

            var bookingDetails = (BookingDetails)ViewState["BookingDetails"];
            string paymentDetails = "";

            // Store payment method specific details
            switch (SelectedPaymentMethod)
            {
                case "card":
                    paymentDetails = $"Card ending in {txtCardNumber.Text.Substring(txtCardNumber.Text.Length - 4)}";
                    break;
                case "banking":
                    string selectedBank = rblBankOptions.SelectedItem.Text;
                    paymentDetails = $"Online Banking - {selectedBank}";
                    break;
                case "ewallet":
                    paymentDetails = "E-Wallet Payment";
                    break;
            }

            if (paymentSuccess)
            {
                // Show success modal
                ShowPaymentResult("success", ViewState["BookingId"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
            }
            else
            {
                // Show failure modal
                ShowPaymentResult("failed", ViewState["BookingId"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
            }
        }

        private void ShowPaymentResult(string status, string bookingId, string paymentMethod, string amount)
        {
            // Hide the main payment content
            divMainContent.Visible = false;

            // Show the modal overlay
            divPaymentModal.Visible = true;

            switch (status)
            {
                case "success":
                    lblSuccessTitle.Text = "Payment Successful!";
                    lblSuccessBookingId.Text = bookingId;
                    lblSuccessPaymentMethod.Text = paymentMethod;
                    lblSuccessAmount.Text = $"RM {amount}";
                    lblSuccessMessage.Text = "Your booking has been confirmed. You will receive a confirmation email shortly.";
                    lblSuccessNote.Text = "Please save your booking ID for future reference.";
                    btnModalAction.Text = "Continue";

                    // Show success modal, hide others
                    divSuccessModal.Visible = true;
                    divFailedModal.Visible = false;
                    divTimeoutModal.Visible = false;

                    // Set button command for postback
                    btnModalAction.CommandName = "Success";
                    break;

                case "canceled":
                    lblTimeoutTitle.Text = "Payment Canceled";
                    lblTimeoutMessage.Text = "Your payment has been canceled.";
                    lblTimeoutNote.Text = "Please feel free to start a new booking";
                    btnModalAction.Text = "Start Over";

                    // Show timeout modal, hide others
                    divSuccessModal.Visible = false;
                    divFailedModal.Visible = false;
                    divTimeoutModal.Visible = true;

                    // Set button command for postback
                    btnModalAction.CommandName = "Timeout";
                    break;

                case "failed":
                    lblFailedTitle.Text = "Payment Failed";
                    lblFailedBookingId.Text = bookingId;
                    lblFailedPaymentMethod.Text = paymentMethod;
                    lblFailedMessage.Text = "Unfortunately, your payment could not be processed.";
                    lblFailedNote.Text = "Please try again with a different payment method or contact customer support if the problem persists.";
                    btnModalAction.Text = "Try Again";

                    // Show failed modal, hide others
                    divSuccessModal.Visible = false;
                    divFailedModal.Visible = true;
                    divTimeoutModal.Visible = false;

                    // Set button command for postback
                    btnModalAction.CommandName = "Retry";
                    break;

                case "timeout":
                    lblTimeoutTitle.Text = "Payment Timeout";
                    lblTimeoutMessage.Text = "Your payment session has expired due to inactivity.";
                    lblTimeoutNote.Text = "For security reasons, payment sessions are limited to 5 minutes. Please start a new booking to continue.";
                    btnModalAction.Text = "Start Over";

                    // Show timeout modal, hide others
                    divSuccessModal.Visible = false;
                    divFailedModal.Visible = false;
                    divTimeoutModal.Visible = true;

                    // Set button command for postback
                    btnModalAction.CommandName = "Timeout";
                    break;
            }
        }

        protected void BtnModalAction_Click(object sender, EventArgs e)
        {
            Button btn = (Button)sender;

            switch (btn.CommandName)
            {
                case "Success":
                case "Timeout":

                    // Redirect to home page
                    Response.Redirect("MovieList.aspx");
                    break;
                case "Retry":
                    Response.Redirect("MovieList.aspx");
                    break;

            }
        }

        private void CheckPaymentTimeout()
        {
            TimeSpan elapsed = DateTime.Now - PaymentStartTime;
            if (elapsed.TotalMinutes >= 5)
            {
                // Show timeout modal instead of redirect
                ShowPaymentResult("timeout", "", "", "");
            }
        }

        #region Helper Methods
        private Movie GetMovieById(int movieId)
        {
            var movies = new List<Movie>
            {
                new Movie { MovieId = 1, Title = "Avengers", Category = "Action", Language = "English", Rating = "P13", PosterUrl = "img/advPos.jpg", BanUrl = "img/advPos.jpg" },
                new Movie { MovieId = 2, Title = "My Puppy", Category = "Comedy", Language = "Malay", Rating = "P13", PosterUrl = "img/ivePos.jpeg", BanUrl = "img/iveban.jpg" },
                new Movie { MovieId = 3, Title = "Journey", Category = "Drama", Language = "Chinese", Rating = "P13", PosterUrl = "img/tokPos.jpg", BanUrl = "img/iveban.jpg" }
            };

            return movies.FirstOrDefault(m => m.MovieId == movieId);
        }

        private Cinema GetCinemaById(int cinemaId)
        {
            var cinemas = new List<Cinema>
            {
                new Cinema { TheaterId = 1, TheaterName = "GSC Pavilion KL", Location = "Pavilion Kuala Lumpur" },
                new Cinema { TheaterId = 2, TheaterName = "TGV Sunway Pyramid", Location = "Sunway Pyramid" },
                new Cinema { TheaterId = 3, TheaterName = "GSC Mid Valley", Location = "Mid Valley Megamall" },
                new Cinema { TheaterId = 4, TheaterName = "TGV KLCC", Location = "Suria KLCC" }
            };

            return cinemas.FirstOrDefault(c => c.TheaterId == cinemaId);
        }

        private Showtime GetShowtimeById(int showtimeId)
        {
            var showtimes = new List<Showtime>
            {
                new Showtime { ShowtimeId = 1, ShowTime = "2:00 PM", Price = "15.00" },
                new Showtime { ShowtimeId = 2, ShowTime = "5:00 PM", Price = "18.00" },
                new Showtime { ShowtimeId = 3, ShowTime = "8:00 PM", Price = "20.00" },
                new Showtime { ShowtimeId = 4, ShowTime = "10:30 PM", Price = "18.00" },
                new Showtime { ShowtimeId = 5, ShowTime = "1:30 PM", Price = "14.00" },
                new Showtime { ShowtimeId = 6, ShowTime = "4:30 PM", Price = "17.00" },
                new Showtime { ShowtimeId = 7, ShowTime = "7:30 PM", Price = "19.00" },
                new Showtime { ShowtimeId = 8, ShowTime = "10:00 PM", Price = "17.00" },
                new Showtime { ShowtimeId = 9, ShowTime = "12:00 PM", Price = "13.00" },
                new Showtime { ShowtimeId = 10, ShowTime = "3:00 PM", Price = "16.00" },
                new Showtime { ShowtimeId = 11, ShowTime = "6:00 PM", Price = "19.00" },
                new Showtime { ShowtimeId = 12, ShowTime = "9:00 PM", Price = "19.00" },
                new Showtime { ShowtimeId = 13, ShowTime = "1:00 PM", Price = "16.00" },
                new Showtime { ShowtimeId = 14, ShowTime = "4:00 PM", Price = "19.00" },
                new Showtime { ShowtimeId = 15, ShowTime = "7:00 PM", Price = "22.00" },
                new Showtime { ShowtimeId = 16, ShowTime = "9:45 PM", Price = "20.00" }
            };

            return showtimes.FirstOrDefault(s => s.ShowtimeId == showtimeId);
        }
        #endregion
    }

    // FIXED: Added [Serializable] attribute to make it compatible with ViewState
    [Serializable]
    public class BookingDetails
    {
        public string MovieId { get; set; }
        public string Date { get; set; }
        public string CinemaId { get; set; }
        public string ShowtimeId { get; set; }
        public string Seats { get; set; }
        public int AdultCount { get; set; }
        public int ChildElderlyCount { get; set; }
        public string VoucherCode { get; set; }
        public decimal Discount { get; set; }
        public decimal Total { get; set; }
    }

    // Helper classes
    [Serializable]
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
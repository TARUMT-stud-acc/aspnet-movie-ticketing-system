using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Configuration;

namespace MovieTicketingSystem
{
    public partial class Payment : System.Web.UI.Page
    {
        // Connection string from web.config
        private string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        private DateTime PaymentStartTime
        {
            get
            {
                // Use session-based payment time limit instead of ViewState
                if (Session["PaymentTimeLimit"] != null)
                {
                    return (DateTime)Session["PaymentTimeLimit"];
                }
                // Fallback if session is null
                if (ViewState["PaymentStartTime"] == null)
                    ViewState["PaymentStartTime"] = DateTime.Now;
                return (DateTime)ViewState["PaymentStartTime"];
            }
            set
            {
                ViewState["PaymentStartTime"] = value;
            }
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
                // Check if PaymentTimeLimit exists in session
                if (Session["PaymentTimeLimit"] == null)
                {
                    // If no payment time limit set, redirect back
                    Response.Redirect("MovieList.aspx");
                    return;
                }

                // Load booking details from database using BookingID
                LoadBookingDetailsFromDB();

                // Populate bank options
                PopulateBankOptions();
            }
            RegisterCountdownScript();
            // Always check if payment time has expired
            CheckPaymentTimeout();
        }

        private void LoadBookingDetailsFromDB()
        {
            // Get BookingID from query string
            string bookingIdStr = Request.QueryString["bookingID"];
            System.Diagnostics.Debug.WriteLine(bookingIdStr);
            if (string.IsNullOrEmpty(bookingIdStr))
            {
                Response.Redirect("MovieList.aspx");
                return;
            }

            if (!int.TryParse(bookingIdStr, out int bookingId))
            {
                Response.Redirect("MovieList.aspx");
                return;
            }

            // Get selected seats from session
            List<string> selectedSeats = Session["SelectedSeats"] as List<string>;
            if (selectedSeats == null || selectedSeats.Count == 0)
            {
                System.Diagnostics.Debug.WriteLine("No selected seats found in session");
                Response.Redirect("MovieList.aspx");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Corrected query with proper joins and added HallName
                    string query = @"
                        SELECT 
                            b.BookingID,
                            b.TotalPrice,
                            b.adultCount,
                            b.childCount,
                            b.BookingDate,
                            m.Title as MovieTitle,
                            m.PosterUrl,
                            c.Name as CinemaName,
                            h.HallName,
                            c.Location as CinemaLocation,
                            s.ShowtimeDate,
                            s.Price
                        FROM Bookings b
                        INNER JOIN Showtimes s ON b.ShowtimeID = s.ShowtimeID
                        INNER JOIN Movies m ON s.MovieID = m.MovieID
                        INNER JOIN Halls h ON s.HallID = h.HallID
                        INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                        WHERE b.BookingID = @BookingID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@BookingID", bookingId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                var bookingDetails = new BookingDetailsFromDB
                                {
                                    BookingID = Convert.ToInt32(reader["BookingID"]),
                                    TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                    AdultCount = Convert.ToInt32(reader["adultCount"]),
                                    ChildCount = Convert.ToInt32(reader["childCount"]),
                                    BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                    MovieTitle = reader["MovieTitle"].ToString(),
                                    PosterUrl = reader["PosterUrl"].ToString(),
                                    CinemaName = reader["CinemaName"].ToString(),
                                    HallName = reader["HallName"].ToString(),
                                    CinemaLocation = reader["CinemaLocation"].ToString(),
                                    ShowtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]),
                                    Price = Convert.ToDecimal(reader["Price"])
                                };

                                // Set booking ID display
                                lblBookingId.Text = $"BK{bookingDetails.BookingID:D6}";

                                // Set movie information
                                lblMovieTitle.Text = bookingDetails.MovieTitle;
                                lblCinemaName.Text = $"{bookingDetails.CinemaName} - {bookingDetails.HallName}";
                                lblShowDate.Text = bookingDetails.ShowtimeDate.ToString("dddd, dd MMMM yyyy");
                                lblShowTime.Text = bookingDetails.ShowtimeDate.ToString("h:mm tt");

                                // Display seats from session
                                var sortedSeats = selectedSeats.OrderBy(s => s[0]).ThenBy(s => int.Parse(s.Substring(1))).ToList();
                                lblSelectedSeats.Text = string.Join(", ", sortedSeats);

                                // Calculate pricing based on ticket price and discount
                                decimal adultPrice = bookingDetails.Price;
                                decimal childElderlyPrice = bookingDetails.Price * 0.8m; // 20% discount

                                // Show pricing breakdown
                                if (bookingDetails.AdultCount > 0)
                                {
                                    divAdultTickets.Visible = true;
                                    lblAdultQuantity.Text = bookingDetails.AdultCount.ToString();
                                    lblAdultPrice.Text = adultPrice.ToString("F2");
                                    lblAdultTotal.Text = (bookingDetails.AdultCount * adultPrice).ToString("F2");
                                }

                                if (bookingDetails.ChildCount > 0)
                                {
                                    divChildElderlyTickets.Visible = true;
                                    lblChildElderlyQuantity.Text = bookingDetails.ChildCount.ToString();
                                    lblChildElderlyPrice.Text = childElderlyPrice.ToString("F2");
                                    lblChildElderlyTotal.Text = (bookingDetails.ChildCount * childElderlyPrice).ToString("F2");
                                }

                                // Calculate totals
                                decimal calculatedSubtotal = (bookingDetails.AdultCount * adultPrice) + (bookingDetails.ChildCount * childElderlyPrice);
                                decimal finalTotal = bookingDetails.TotalPrice; // Use the stored total price which includes any discounts

                                lblSubtotal.Text = calculatedSubtotal.ToString("F2");
                                lblFinalTotal.Text = finalTotal.ToString("F2");

                                // Store values for processing
                                ViewState["FinalTotal"] = finalTotal;
                                ViewState["BookingID"] = bookingDetails.BookingID;
                                ViewState["BookingDetails"] = bookingDetails;
                                ViewState["SelectedSeats"] = selectedSeats; // Store seats in ViewState for later use

                                System.Diagnostics.Debug.WriteLine($"Loaded booking {bookingDetails.BookingID} for movie {bookingDetails.MovieTitle}");
                            }
                            else
                            {
                                // Booking not found
                                System.Diagnostics.Debug.WriteLine($"Booking {bookingId} not found in database");
                                Session["ErrorMessage"] = "Sorry, This booking is invalid. Please try again later.";

                                // Redirect to error page
                                Response.Redirect("~/error.aspx");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading booking details: {ex.Message}");
                Session["ErrorMessage"] = "Sorry, This booking is invalid. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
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

        protected void BtnCancelBooking_Click(object sender, EventArgs e)
        {
            string paymentDetails = "canceled";
            ShowPaymentResult("canceled", ViewState["BookingID"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
        }

        private void RegisterCountdownScript()
        {
            // Get payment time limit from session
            DateTime paymentTimeLimit = (DateTime)Session["PaymentTimeLimit"];

            // Calculate remaining time based on session payment time limit
            TimeSpan remaining = paymentTimeLimit - DateTime.Now;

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
            }}, Math.max(0, (timeLeft - 60) * 1000));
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
            string bookingId = ViewState["BookingID"].ToString();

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

            bool paymentSuccess = true;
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
                // Insert payment record and update booking status in database
                int paymentId = InsertPaymentRecord(paymentDetails);
                UpdateBookingPaymentStatus(true, paymentDetails);

                // Show success modal
                ShowPaymentResult("success", ViewState["BookingID"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
            }
            else
            {
                // Show failure modal
                ShowPaymentResult("failed", ViewState["BookingID"].ToString(), paymentDetails, ViewState["FinalTotal"].ToString());
            }
        }

        private int InsertPaymentRecord(string paymentMethod)
        {
            int paymentId = 0;
            try
            {
                int bookingId = (int)ViewState["BookingID"];
                decimal amount = (decimal)ViewState["FinalTotal"];

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"INSERT INTO Payment (BookingID, Amount, PaymentDate, PaymentMethod)
                                   OUTPUT INSERTED.PaymentID
                                   VALUES (@BookingID, @Amount, @PaymentDate, @PaymentMethod)";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@BookingID", bookingId);
                        cmd.Parameters.AddWithValue("@Amount", amount);
                        cmd.Parameters.AddWithValue("@PaymentDate", DateTime.Now);
                        cmd.Parameters.AddWithValue("@PaymentMethod", paymentMethod);

                        paymentId = (int)cmd.ExecuteScalar();

                        System.Diagnostics.Debug.WriteLine($"Inserted payment record {paymentId} for booking {bookingId} with amount {amount}");
                    }
                }
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Sorry, There is some error on the payment update. We will fix that as soon as possible.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
                System.Diagnostics.Debug.WriteLine($"Error inserting payment record: {ex.Message}");
            }
            return paymentId;
        }

        private void UpdateBookingPaymentStatus(bool paymentSuccess, string paymentMethod)
        {
            try
            {
                int bookingId = (int)ViewState["BookingID"];

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"UPDATE Bookings 
                                   SET Status = @Status
                                   WHERE BookingID = @BookingID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Status", paymentSuccess ? "Completed" : "Canceled");
                        cmd.Parameters.AddWithValue("@BookingID", bookingId);

                        cmd.ExecuteNonQuery();

                        System.Diagnostics.Debug.WriteLine($"Updated booking {bookingId} payment status to {(paymentSuccess ? "Paid" : "Failed")}");
                    }
                }

                if (paymentSuccess)
                {
                    // Update seat status from Locked to Booked
                    UpdateSeatStatusToBooked(bookingId);

                    CreateTickets(bookingId);
                    // Clear session data after successful payment
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error updating payment status: {ex.Message}");
                Session["ErrorMessage"] = "Sorry, some error occur while updating payment status. We will fix that as soon as possible.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
        }

        private void CreateTickets(int bookingId)
        {
            try
            {
                // Get selected seats and booking details from ViewState
                List<string> selectedSeats = ViewState["SelectedSeats"] as List<string>;
                BookingDetailsFromDB bookingDetails = ViewState["BookingDetails"] as BookingDetailsFromDB;

                if (selectedSeats == null || selectedSeats.Count == 0 || bookingDetails == null)
                {
                    System.Diagnostics.Debug.WriteLine("No seats or booking details found to create tickets");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get the ShowtimeID for this booking first
                    string getShowtimeQuery = "SELECT ShowtimeID FROM Bookings WHERE BookingID = @BookingID";
                    int showtimeId = 0;

                    using (SqlCommand cmd = new SqlCommand(getShowtimeQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@BookingID", bookingId);
                        var result = cmd.ExecuteScalar();
                        if (result != null)
                        {
                            showtimeId = Convert.ToInt32(result);
                        }
                    }

                    if (showtimeId > 0)
                    {
                        // Calculate prices
                        decimal adultPrice = bookingDetails.Price;
                        decimal childPrice = bookingDetails.Price * 0.8m; // 20% discount for children

                        int adultTicketsCreated = 0;
                        int childTicketsCreated = 0;
                        int totalTicketsCreated = 0;

                        // Create tickets for each seat
                        foreach (string seatNo in selectedSeats)
                        {
                            // Get the SeatID from SeatSchedule table
                            string getSeatIdQuery = @"SELECT seatID FROM SeatSchedule 
                                                     WHERE ShowtimeID = @ShowtimeID AND SeatNo = @SeatNo";

                            string seatId = null;
                            using (SqlCommand seatCmd = new SqlCommand(getSeatIdQuery, conn))
                            {
                                seatCmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);
                                seatCmd.Parameters.AddWithValue("@SeatNo", seatNo);
                                var seatResult = seatCmd.ExecuteScalar();
                                if (seatResult != null)
                                {
                                    seatId = seatResult.ToString();
                                }
                            }

                            if (!string.IsNullOrEmpty(seatId))
                            {
                                // Determine ticket type and price based on adult/child count
                                string ticketType;
                                decimal ticketPrice;

                                if (adultTicketsCreated < bookingDetails.AdultCount)
                                {
                                    ticketType = "Adult";
                                    ticketPrice = adultPrice;
                                    adultTicketsCreated++;
                                }
                                else if (childTicketsCreated < bookingDetails.ChildCount)
                                {
                                    ticketType = "Child";
                                    ticketPrice = childPrice;
                                    childTicketsCreated++;
                                }
                                else
                                {
                                    // Fallback - shouldn't happen if seat count matches ticket count
                                    ticketType = "Adult";
                                    ticketPrice = adultPrice;
                                }

                                // Insert ticket record
                                string insertTicketQuery = @"INSERT INTO Ticket (BookingID, SeatID, Price, Type)
                                                            VALUES (@BookingID, @SeatID, @Price, @Type)";

                                using (SqlCommand ticketCmd = new SqlCommand(insertTicketQuery, conn))
                                {
                                    ticketCmd.Parameters.AddWithValue("@BookingID", bookingId);
                                    ticketCmd.Parameters.AddWithValue("@SeatID", seatId);
                                    ticketCmd.Parameters.AddWithValue("@Price", ticketPrice);
                                    ticketCmd.Parameters.AddWithValue("@Type", ticketType);

                                    int rowsAffected = ticketCmd.ExecuteNonQuery();
                                    if (rowsAffected > 0)
                                    {
                                        totalTicketsCreated++;
                                        System.Diagnostics.Debug.WriteLine($"Created {ticketType} ticket for seat {seatNo} (SeatID: {seatId}) with price {ticketPrice:F2}");
                                    }
                                }
                            }
                            else
                            {
                                System.Diagnostics.Debug.WriteLine($"Could not find SeatID for seat {seatNo} in showtime {showtimeId}");
                            }
                        }

                        System.Diagnostics.Debug.WriteLine($"Successfully created {totalTicketsCreated} tickets for booking {bookingId} ({adultTicketsCreated} Adult, {childTicketsCreated} Child)");
                    }
                    else
                    {
                        System.Diagnostics.Debug.WriteLine($"Could not find ShowtimeID for booking {bookingId}");
                    }
                }
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Sorry, Error occur during ticket creation. We will fix it as soon as possible.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
                System.Diagnostics.Debug.WriteLine($"Error creating tickets: {ex.Message}");
            }
        }


        private void UpdateSeatStatusToBooked(int bookingId)
        {
            try
            {
                // Get selected seats from ViewState (stored during LoadBookingDetailsFromDB)
                List<string> selectedSeats = ViewState["SelectedSeats"] as List<string>;
                if (selectedSeats == null || selectedSeats.Count == 0)
                {
                    System.Diagnostics.Debug.WriteLine("No seats found in ViewState to update");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get the ShowtimeID for this booking first
                    string getShowtimeQuery = "SELECT ShowtimeID FROM Bookings WHERE BookingID = @BookingID";
                    int showtimeId = 0;

                    using (SqlCommand cmd = new SqlCommand(getShowtimeQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@BookingID", bookingId);
                        var result = cmd.ExecuteScalar();
                        if (result != null)
                        {
                            showtimeId = Convert.ToInt32(result);
                        }
                    }

                    if (showtimeId > 0)
                    {
                        // Update each seat from session to booked status
                        int updatedSeats = 0;
                        foreach (string seatNo in selectedSeats)
                        {
                            string updateSeatQuery = @"UPDATE SeatSchedule 
                                                     SET Status = 'Booked', 
                                                         lockedBy = NULL, 
                                                         lockedAt = NULL
                                                     WHERE ShowtimeID = @ShowtimeID 
                                                     AND SeatNo = @SeatNo";

                            using (SqlCommand updateCmd = new SqlCommand(updateSeatQuery, conn))
                            {
                                updateCmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);
                                updateCmd.Parameters.AddWithValue("@SeatNo", seatNo);
                                int rowsAffected = updateCmd.ExecuteNonQuery();
                                updatedSeats += rowsAffected;
                            }
                        }

                        System.Diagnostics.Debug.WriteLine($"Updated {updatedSeats} seats to booked status for booking {bookingId}");
                    }
                    else
                    {
                        System.Diagnostics.Debug.WriteLine($"Could not find ShowtimeID for booking {bookingId}");
                    }
                }
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Sorry, Error occur during update seat to booked. We will fix it as soon as possible.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
                System.Diagnostics.Debug.WriteLine($"Error updating seat status: {ex.Message}");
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
                    lblSuccessBookingId.Text = $"BK{bookingId.PadLeft(6, '0')}";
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
                    lblFailedBookingId.Text = $"BK{bookingId.PadLeft(6, '0')}";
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
                    lblTimeoutNote.Text = "For security reasons, payment sessions are limited to 10 minutes. Please start a new booking to continue.";
                    btnModalAction.Text = "Start Over";

                    // Show timeout modal, hide others
                    divSuccessModal.Visible = false;
                    divFailedModal.Visible = false;
                    divTimeoutModal.Visible = true;

                    // Set button command for postback
                    btnModalAction.CommandName = "Timeout";

                    // Clear session data on timeout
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
            // Check if session payment time limit exists
            if (Session["PaymentTimeLimit"] == null)
            {
                ShowPaymentResult("timeout", "", "", "");
                return;
            }

            DateTime paymentTimeLimit = (DateTime)Session["PaymentTimeLimit"];

            if (DateTime.Now >= paymentTimeLimit)
            {
                // Show timeout modal instead of redirect
                ShowPaymentResult("timeout", "", "", "");
            }
        }
    }

    // Database booking details class
    [Serializable]
    public class BookingDetailsFromDB
    {
        public int BookingID { get; set; }
        public decimal TotalPrice { get; set; }
        public int AdultCount { get; set; }
        public int ChildCount { get; set; }
        public DateTime BookingDate { get; set; }
        public string MovieTitle { get; set; }
        public string PosterUrl { get; set; }
        public string CinemaName { get; set; }
        public string HallName { get; set; }
        public string CinemaLocation { get; set; }
        public DateTime ShowtimeDate { get; set; }
        public decimal Price { get; set; }
    }

    // Keep these for backward compatibility if needed elsewhere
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

using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using static MovieTicketingSystem.MovieList;

namespace MovieTicketingSystem
{
    public partial class SeatSelection : System.Web.UI.Page
    {
        private List<string> SelectedSeats
        {
            get
            {
                if (ViewState["SelectedSeats"] == null)
                    ViewState["SelectedSeats"] = new List<string>();
                return (List<string>)ViewState["SelectedSeats"];
            }
            set
            {
                ViewState["SelectedSeats"] = value;
            }
        }

        private decimal AdultTicketPrice
        {
            get
            {
                if (ViewState["AdultTicketPrice"] == null)
                    ViewState["AdultTicketPrice"] = 0m;
                return (decimal)ViewState["AdultTicketPrice"];
            }
            set
            {
                ViewState["AdultTicketPrice"] = value;
            }
        }

        private decimal ChildElderlyTicketPrice
        {
            get
            {
                if (ViewState["ChildElderlyTicketPrice"] == null)
                    ViewState["ChildElderlyTicketPrice"] = 0m;
                return (decimal)ViewState["ChildElderlyTicketPrice"];
            }
            set
            {
                ViewState["ChildElderlyTicketPrice"] = value;
            }
        }

        private int AdultSeatCount
        {
            get
            {
                if (ViewState["AdultSeatCount"] == null)
                    ViewState["AdultSeatCount"] = 0;
                return (int)ViewState["AdultSeatCount"];
            }
            set
            {
                ViewState["AdultSeatCount"] = value;
            }
        }

        private int ChildElderlySeatCount
        {
            get
            {
                if (ViewState["ChildElderlySeatCount"] == null)
                    ViewState["ChildElderlySeatCount"] = 0;
                return (int)ViewState["ChildElderlySeatCount"];
            }
            set
            {
                ViewState["ChildElderlySeatCount"] = value;
            }
        }

        private string AppliedVoucherCode
        {
            get
            {
                return ViewState["AppliedVoucherCode"] as string ?? "";
            }
            set
            {
                ViewState["AppliedVoucherCode"] = value;
            }
        }

        private decimal VoucherDiscount
        {
            get
            {
                if (ViewState["VoucherDiscount"] == null)
                    ViewState["VoucherDiscount"] = 0m;
                return (decimal)ViewState["VoucherDiscount"];
            }
            set
            {
                ViewState["VoucherDiscount"] = value;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadBookingDetails();
                GenerateSeats();
                UpdatePricingDisplay();
            }
            else
            {
                // Handle postback from seat selection
                string eventTarget = Request.Form["__EVENTTARGET"];
                string eventArgument = Request.Form["__EVENTARGUMENT"];

                // Debug output (remove in production)
                System.Diagnostics.Debug.WriteLine($"EventTarget: {eventTarget}");

                if (!string.IsNullOrEmpty(eventTarget) && eventTarget.StartsWith("seat_"))
                {
                    // Extract seat number from the control ID
                    string seatNumber = eventTarget.Replace("seat_", "");
                    HandleSeatSelection(seatNumber);

                    // Regenerate seats after selection change
                    GenerateSeats();
                }
                else if (string.IsNullOrEmpty(eventTarget) ||
                        (!eventTarget.Contains("ddlAdultSeats") && !eventTarget.Contains("ddlChildElderlySeats") &&
                         !eventTarget.Contains("btnApplyVoucher") && !eventTarget.Contains("btnRemoveVoucher")))
                {
                    // Only regenerate seats if it's not a dropdown or button postback
                    GenerateSeats();
                }

                UpdatePricingDisplay(); // Always update pricing display
            }
        }

        private void LoadBookingDetails()
        {
            // Get parameters from query string
            string movieId = Request.QueryString["movieId"];
            string date = Request.QueryString["date"];
            string cinemaId = Request.QueryString["cinemaId"];
            string showtimeId = Request.QueryString["showtimeId"];

            if (string.IsNullOrEmpty(movieId) || string.IsNullOrEmpty(date) ||
                string.IsNullOrEmpty(cinemaId) || string.IsNullOrEmpty(showtimeId))
            {
                Response.Redirect("movieDetails.aspx");
                return;
            }

            // Load movie details (hardcoded for now)
            var movie = GetMovieById(int.Parse(movieId));
            var cinema = GetCinemaById(int.Parse(cinemaId));
            var showtime = GetShowtimeById(int.Parse(showtimeId));

            if (movie != null && cinema != null && showtime != null)
            {
                // Set movie information
                imgMoviePoster.ImageUrl = movie.PosterUrl;
                lblMovieTitle.Text = movie.Title;
                lblCinemaName.Text = cinema.TheaterName;
                lblShowDate.Text = DateTime.Parse(date).ToString("dddd, dd MMMM yyyy");
                lblShowTime.Text = showtime.ShowTime;
                lblTicketPrice.Text = showtime.Price;

                // Store ticket prices for calculations
                if (decimal.TryParse(showtime.Price, out decimal price))
                {
                    AdultTicketPrice = price;
                    ChildElderlyTicketPrice = price * 0.8m; // 20% discount for child/elderly/disabled

                    // Set pricing labels
                    lblAdultPrice.Text = AdultTicketPrice.ToString("F2");
                    lblChildElderlyPrice.Text = ChildElderlyTicketPrice.ToString("F2");

                    // Set pricing display labels
                    lblAdultPriceDisplay.Text = AdultTicketPrice.ToString("F2");
                    lblChildElderlyPriceDisplay.Text = ChildElderlyTicketPrice.ToString("F2");
                }
            }
        }

        private void GenerateSeats()
        {
            phSeatGrid.Controls.Clear();
            string[] rows = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J" };
            var occupiedSeats = GetOccupiedSeats();

            // JavaScript for seat interaction - FIXED VERSION
            ClientScript.RegisterClientScriptBlock(this.GetType(), "SeatScript", @"
function handleSeatClick(seatNumber) {
    __doPostBack('seat_' + seatNumber, '');
}", true);

            for (int rowIndex = 0; rowIndex < rows.Length; rowIndex++)
            {
                string rowLetter = rows[rowIndex];

                // Add row label
                phSeatGrid.Controls.Add(new Label
                {
                    Text = rowLetter,
                    CssClass = "row-label"
                });

                for (int seatNum = 1; seatNum <= 8; seatNum++)
                {
                    string seatNumber = $"{rowLetter}{seatNum}";
                    bool isOccupied = occupiedSeats.Contains(seatNumber);
                    bool isSelected = SelectedSeats.Contains(seatNumber);

                    if (isOccupied)
                    {
                        phSeatGrid.Controls.Add(new Label
                        {
                            Text = seatNum.ToString(),
                            CssClass = "seat occupied"
                        });
                    }
                    else
                    {
                        string seatClass = isSelected ? "seat selected" : "seat available";

                        // FIXED: Simplified the seat button creation
                        LinkButton seat = new LinkButton
                        {
                            Text = seatNum.ToString(),
                            ID = $"seat_{seatNumber}",
                            CssClass = seatClass,
                            OnClientClick = $"handleSeatClick('{seatNumber}'); return false;"
                        };

                        // ALTERNATIVE APPROACH: Use server-side click event instead
                        // seat.Click += (s, e) => HandleSeatSelection(seatNumber);

                        phSeatGrid.Controls.Add(seat);
                    }
                }

                phSeatGrid.Controls.Add(new Label { CssClass = "aisle" });
            }
            UpdateSummary();
        }

        private void UpdatePricingDisplay()
        {
            if (SelectedSeats.Count == 0)
            {
                // Show no seats message, hide pricing breakdown
                divNoSeatsMessage.Visible = true;
                divPricingBreakdown.Visible = false;
                divFinalTotal.Visible = false;
                divDiscountRow.Visible = false;
            }
            else
            {
                // Hide no seats message, show pricing breakdown
                divNoSeatsMessage.Visible = false;
                divPricingBreakdown.Visible = true;
                divFinalTotal.Visible = true;

                int regularSeatCount = SelectedSeats.Count;

                // Update regular seats section
                if (regularSeatCount > 0)
                {
                    divRegularSeats.Visible = true;

                    // Only populate dropdowns if they're empty or have wrong max value
                    if (ddlAdultSeats.Items.Count != regularSeatCount + 1)
                    {
                        PopulateDropdowns(regularSeatCount);
                    }

                    // Show validation message if needed
                    int totalSelected = AdultSeatCount + ChildElderlySeatCount;
                    divRegularSeatValidation.Visible = (totalSelected != regularSeatCount);
                }
                else
                {
                    divRegularSeats.Visible = false;
                }

                // Update totals
                UpdateTotals();
            }

            // Update voucher display
            UpdateVoucherDisplay();
        }

        private void PopulateDropdowns(int maxSeats)
        {
            ddlAdultSeats.Items.Clear();
            ddlChildElderlySeats.Items.Clear();

            for (int i = 0; i <= maxSeats; i++)
            {
                ddlAdultSeats.Items.Add(i.ToString());
                ddlChildElderlySeats.Items.Add(i.ToString());
            }

            // Use the current ViewState values (which were updated in HandleSeatSelection)
            // Make sure the values don't exceed maxSeats
            if (AdultSeatCount > maxSeats)
            {
                AdultSeatCount = maxSeats;
                ChildElderlySeatCount = 0;
            }
            else if (AdultSeatCount + ChildElderlySeatCount > maxSeats)
            {
                ChildElderlySeatCount = maxSeats - AdultSeatCount;
            }
            else if (AdultSeatCount + ChildElderlySeatCount < maxSeats)
            {
                // If we have fewer allocated seats than selected seats, add to adult
                AdultSeatCount = maxSeats - ChildElderlySeatCount;
            }

            // Set the dropdown values to match the ViewState
            ddlAdultSeats.SelectedValue = AdultSeatCount.ToString();
            ddlChildElderlySeats.SelectedValue = ChildElderlySeatCount.ToString();
        }

        private void UpdateTotals()
        {
            // Calculate individual totals
            decimal adultTotal = AdultSeatCount * AdultTicketPrice;
            decimal childElderlyTotal = ChildElderlySeatCount * ChildElderlyTicketPrice;

            // Update individual total labels
            lblAdultTotal.Text = adultTotal.ToString("F2");
            lblChildElderlyTotal.Text = childElderlyTotal.ToString("F2");

            // Calculate subtotal
            decimal subtotal = adultTotal + childElderlyTotal;
            lblSubtotal.Text = subtotal.ToString("F2");

            // Calculate final total after discount
            decimal finalTotal = subtotal - VoucherDiscount;
            lblFinalTotal.Text = finalTotal.ToString("F2");
        }

        private void UpdateVoucherDisplay()
        {
            if (VoucherDiscount > 0)
            {
                divDiscountRow.Visible = true;
                lblDiscountCode.Text = AppliedVoucherCode;
                lblDiscountAmount.Text = VoucherDiscount.ToString("F2");
                btnRemoveVoucher.Visible = true;
            }
            else
            {
                divDiscountRow.Visible = false;
                btnRemoveVoucher.Visible = false;
            }
        }

        protected void BtnApplyVoucher_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrWhiteSpace(txtVoucherCode.Text))
            {
                string voucherCode = txtVoucherCode.Text.Trim().ToUpper();
                var voucher = ValidateVoucher(voucherCode);

                if (voucher != null)
                {
                    AppliedVoucherCode = voucherCode;

                    // Calculate discount based on voucher type
                    decimal subtotal = (AdultSeatCount * AdultTicketPrice) + (ChildElderlySeatCount * ChildElderlyTicketPrice);

                    if (voucher.DiscountType == "PERCENTAGE")
                    {
                        VoucherDiscount = subtotal * (voucher.DiscountValue / 100);
                        if (voucher.MaxDiscount > 0 && VoucherDiscount > voucher.MaxDiscount)
                        {
                            VoucherDiscount = voucher.MaxDiscount;
                        }
                    }
                    else // FIXED_AMOUNT
                    {
                        VoucherDiscount = Math.Min(voucher.DiscountValue, subtotal);
                    }

                    // Update UI
                    lblVoucherMessage.Text = $"Voucher applied! Discount: RM {VoucherDiscount:F2}";
                    lblVoucherMessage.CssClass = "voucher-success";
                    lblVoucherMessage.Visible = true;
                }
                else
                {
                    // Invalid voucher
                    lblVoucherMessage.Text = "Invalid voucher code or voucher has expired.";
                    lblVoucherMessage.CssClass = "voucher-error";
                    lblVoucherMessage.Visible = true;
                }
            }

            GenerateSeats(); // Regenerate seats after voucher change
            UpdatePricingDisplay();
            UpdateSummary();
        }

        protected void BtnRemoveVoucher_Click(object sender, EventArgs e)
        {
            AppliedVoucherCode = "";
            VoucherDiscount = 0;
            txtVoucherCode.Text = "";
            lblVoucherMessage.Visible = false;

            GenerateSeats(); // Regenerate seats after voucher change
            UpdatePricingDisplay();
            UpdateSummary();
        }

        private VoucherInfo ValidateVoucher(string voucherCode)
        {
            // Hardcoded vouchers for demo - replace with database query
            var vouchers = new List<VoucherInfo>
            {
                new VoucherInfo { Code = "SAVE10", DiscountType = "PERCENTAGE", DiscountValue = 10, MaxDiscount = 20, ExpiryDate = DateTime.Now.AddMonths(1) },
                new VoucherInfo { Code = "WELCOME5", DiscountType = "FIXED_AMOUNT", DiscountValue = 5, MaxDiscount = 0, ExpiryDate = DateTime.Now.AddMonths(2) },
                new VoucherInfo { Code = "STUDENT15", DiscountType = "PERCENTAGE", DiscountValue = 15, MaxDiscount = 25, ExpiryDate = DateTime.Now.AddMonths(3) },
                new VoucherInfo { Code = "NEWUSER", DiscountType = "FIXED_AMOUNT", DiscountValue = 8, MaxDiscount = 0, ExpiryDate = DateTime.Now.AddMonths(1) }
            };

            return vouchers.FirstOrDefault(v => v.Code == voucherCode && v.ExpiryDate > DateTime.Now);
        }

        protected void DdlPricing_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Get current seat allocations
            int regularSeatsCount = SelectedSeats.Count;

            if (sender == ddlChildElderlySeats && ddlChildElderlySeats.SelectedValue != null)
            {
                // When changing child seats
                ChildElderlySeatCount = int.Parse(ddlChildElderlySeats.SelectedValue);

                // Calculate remaining seats for adults
                AdultSeatCount = regularSeatsCount - ChildElderlySeatCount;

                // Ensure adult count is not negative
                if (AdultSeatCount < 0)
                {
                    AdultSeatCount = 0;
                    ChildElderlySeatCount = regularSeatsCount;
                }

                ddlAdultSeats.SelectedValue = AdultSeatCount.ToString();
            }
            else if (sender == ddlAdultSeats && ddlAdultSeats.SelectedValue != null)
            {
                // When changing adult seats
                AdultSeatCount = int.Parse(ddlAdultSeats.SelectedValue);

                // Calculate remaining seats for children
                ChildElderlySeatCount = regularSeatsCount - AdultSeatCount;

                // Ensure child count is not negative
                if (ChildElderlySeatCount < 0)
                {
                    ChildElderlySeatCount = 0;
                    AdultSeatCount = regularSeatsCount;
                }

                ddlChildElderlySeats.SelectedValue = ChildElderlySeatCount.ToString();
            }

            // Regenerate seats to reflect the changes
            GenerateSeats();

            // Update pricing display
            UpdatePricingDisplay();
            UpdateTotals();
        }

        private void HandleSeatSelection(string seatNumber)
        {
            var currentSeats = SelectedSeats; // Get current state

            if (currentSeats.Contains(seatNumber))
            {
                currentSeats.Remove(seatNumber); // Deselect

                // Reset pricing counts when seats are deselected
                var newRegularCount = currentSeats.Count;
                if (AdultSeatCount + ChildElderlySeatCount > newRegularCount)
                {
                    // Proportionally reduce the counts
                    int totalCurrent = AdultSeatCount + ChildElderlySeatCount;
                    if (totalCurrent > 0)
                    {
                        AdultSeatCount = (int)Math.Round((double)AdultSeatCount / totalCurrent * newRegularCount);
                        ChildElderlySeatCount = newRegularCount - AdultSeatCount;
                    }
                    else
                    {
                        AdultSeatCount = 0;
                        ChildElderlySeatCount = 0;
                    }
                }
            }
            else
            {
                if (currentSeats.Count < 8) // Max 8 seats
                {
                    currentSeats.Add(seatNumber); // Select

                    // Auto-assign new seats to adult by default
                    AdultSeatCount++;
                }
            }

            // Update ViewState
            SelectedSeats = currentSeats;
        }

        private void UpdateSummary()
        {
            if (SelectedSeats.Count == 0)
            {
                lblSelectedSeats.Text = "No seats selected";
                lblTotalPrice.Text = "RM 0.00";
                btnContinue.Enabled = false;
            }
            else
            {
                // Sort seats for display
                var sortedSeats = SelectedSeats.OrderBy(s => s[0]).ThenBy(s => int.Parse(s.Substring(1))).ToList();

                lblSelectedSeats.Text = string.Join(", ", sortedSeats);

                // Calculate final total after discount
                decimal subtotal = (AdultSeatCount * AdultTicketPrice) + (ChildElderlySeatCount * ChildElderlyTicketPrice);
                decimal finalTotal = subtotal - VoucherDiscount;

                lblTotalPrice.Text = $"RM {finalTotal:F2}";

                // Enable continue only if pricing is properly allocated
                int regularSeatCount = SelectedSeats.Count;
                bool pricingValid = (AdultSeatCount + ChildElderlySeatCount) == regularSeatCount;
                btnContinue.Enabled = pricingValid;
            }
        }

        private List<string> GetOccupiedSeats()
        {
            // Simulate some occupied seats (replace with database query)
            return new List<string>
            {
                "A3", "A4", "B2", "B6", "C1", "C7", "C8", "D5", "D6",
                "E2", "E3", "F4", "F5", "G3", "G7", "H1", "H8", "I4", "I5", "J2", "J6", "J7"
            };
        }

        protected void btnContinue_Click(object sender, EventArgs e)
        {
            if (SelectedSeats.Count == 0)
            {
                return;
            }

            // Validate pricing allocation
            if ((AdultSeatCount + ChildElderlySeatCount) != SelectedSeats.Count)
            {
                // Could add error message here
                return;
            }

            // Get all parameters
            string movieId = Request.QueryString["movieId"];
            string date = Request.QueryString["date"];
            string cinemaId = Request.QueryString["cinemaId"];
            string showtimeId = Request.QueryString["showtimeId"];
            string selectedSeats = string.Join(",", SelectedSeats);

            // Add pricing and voucher information to the redirect
            string pricingInfo = $"adult={AdultSeatCount}&childElderly={ChildElderlySeatCount}";
            string voucherInfo = !string.IsNullOrEmpty(AppliedVoucherCode) ? $"&voucher={AppliedVoucherCode}&discount={VoucherDiscount}" : "";

            // Redirect to payment/booking confirmation page
            Response.Redirect($"payment.aspx?movieId={movieId}&date={date}&cinemaId={cinemaId}&showtimeId={showtimeId}&seats={selectedSeats}&{pricingInfo}{voucherInfo}");
        }

        #region Helper Methods (Hardcoded Data)
        private Movie GetMovieById(int movieId)
        {
            var movies = new List<Movie>
           {
            new Movie { MovieId = 1, Title = "Avengers", Category = "Action", Language = "English", Rating = "PG-13", PosterUrl = "Image/advPos.jpg", BanUrl = "Image/advPos.jpg" , Duration="1h30m"},
            new Movie { MovieId = 2, Title = "Show What I Have", Category = "Comedy", Language = "Korean", Rating = "PG-13", PosterUrl = "Image/ivePos.jpeg", BanUrl = "Image/iveban.jpg" , Duration="1h30m"},
            new Movie { MovieId = 3, Title = "Journey", Category = "Drama", Language = "Chinese", Rating = "PG-13", PosterUrl = "Image/tokPos.jpg", BanUrl = "Image/iveban.jpg", Duration="1h30m" }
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

    // Helper classes
    public class Cinema
    {
        public int TheaterId { get; set; }
        public string TheaterName { get; set; }
        public string Location { get; set; }
    }

    public class Showtime
    {
        public int ShowtimeId { get; set; }
        public string ShowTime { get; set; }
        public string Price { get; set; }
    }

    public class VoucherInfo
    {
        public string Code { get; set; }
        public string DiscountType { get; set; } // "PERCENTAGE" or "FIXED_AMOUNT"
        public decimal DiscountValue { get; set; }
        public decimal MaxDiscount { get; set; } // For percentage discounts
        public DateTime ExpiryDate { get; set; }
    }
}

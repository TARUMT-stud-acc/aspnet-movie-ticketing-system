using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Data;
using System.Configuration;
using static MovieTicketingSystem.MovieList;

namespace MovieTicketingSystem
{
    public partial class SeatSelection : System.Web.UI.Page
    {
        // Connection string from web.config
        private string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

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
                // Clean up expired seat locks before loading
                CleanupExpiredSeatLocks();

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

        private void CleanupExpiredSeatLocks()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"UPDATE SeatSchedule 
                                   SET Status = 'Available', 
                                       lockedBy = NULL, 
                                       lockedAt = NULL
                                   WHERE Status = 'Locked' 
                                   AND lockedAt < @ExpiryTime";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        // Set expiry time to 10 minutes ago
                        cmd.Parameters.AddWithValue("@ExpiryTime", DateTime.Now.AddMinutes(-10));

                        int rowsUpdated = cmd.ExecuteNonQuery();
                        System.Diagnostics.Debug.WriteLine($"Released {rowsUpdated} expired seat locks");
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, there is an error while cleaning up expired seat locks. Please try again later.";
                lblError.Visible = true;
                System.Diagnostics.Debug.WriteLine("Error cleaning up expired seat locks: " + ex.Message);
            }
        }

        private void LoadBookingDetails()
        {
            // Get showtimeId from the query string
            string showtimeIdStr = Request.QueryString["showtimeId"];

            if (string.IsNullOrEmpty(showtimeIdStr) || !int.TryParse(showtimeIdStr, out int showtimeId))
            {
                Session["ErrorMessage"] = "Sorry, This show time is invalid. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
                return;
            }

            // Load all booking details using the single showtimeId
            var bookingDetails = GetBookingDetailsByShowtimeId(showtimeId);

            if (bookingDetails != null)
            {
                // Set movie information
                imgMoviePoster.ImageUrl = bookingDetails.PosterUrl;
                lblMovieTitle.Text = bookingDetails.MovieTitle;
                lblCinemaName.Text = bookingDetails.CinemaName;
                lblShowDate.Text = bookingDetails.ShowtimeDate.ToString("dddd, dd MMMM yyyy");
                lblShowTime.Text = bookingDetails.ShowtimeDate.ToString("h:mm tt");
                lblTicketPrice.Text = bookingDetails.Price.ToString("F2");

                // Store ticket prices for calculations
                AdultTicketPrice = bookingDetails.Price;
                ChildElderlyTicketPrice = bookingDetails.Price * 0.8m; // 20% discount

                // Set pricing labels
                lblAdultPrice.Text = AdultTicketPrice.ToString("F2");
                lblChildElderlyPrice.Text = ChildElderlyTicketPrice.ToString("F2");

                // Set pricing display labels
                lblAdultPriceDisplay.Text = AdultTicketPrice.ToString("F2");
                lblChildElderlyPriceDisplay.Text = ChildElderlyTicketPrice.ToString("F2");
            }
            else
            {
                Session["ErrorMessage"] = "Sorry, This show time is invalid. Please try again later.";

                // Redirect to error page
                Response.Redirect("~/error.aspx");
            }
        }

        private void GenerateSeats()
        {
            phSeatGrid.Controls.Clear();
            var seatStatuses = GetSeatStatuses(); // Load from database
            System.Diagnostics.Debug.WriteLine($"[GenerateSeats] Just fetched seats. Count is: {seatStatuses.Count}");
            int currentUserId = GetCurrentUserId();
            System.Diagnostics.Debug.WriteLine($"Getting seat status");
            if (seatStatuses.Count == 0)
            {
                phSeatGrid.Controls.Add(new Label
                {
                    Text = "No seats available for this showtime.",
                    CssClass = "no-seats-message"
                });
                return;
            }

            // JavaScript for seat interaction
            ClientScript.RegisterClientScriptBlock(this.GetType(), "SeatScript", @"
function handleSeatClick(seatNumber) {
    __doPostBack('seat_' + seatNumber, '');
}", true);

            // Group seats by row (assuming seat numbers like A01, A02, B01, B02, etc.)
            var seatsByRow = seatStatuses
                .Where(s => !string.IsNullOrEmpty(s.SeatNo) && s.SeatNo.Length >= 2)
                .GroupBy(s => s.SeatNo[0]) // Group by first character (row letter)
                .OrderBy(g => g.Key) // Sort rows alphabetically
                .ToList();

            foreach (var rowGroup in seatsByRow)
            {
                string rowLetter = rowGroup.Key.ToString();

                // Add row label
                phSeatGrid.Controls.Add(new Label
                {
                    Text = rowLetter,
                    CssClass = "row-label"
                });

                // Sort seats within the row by seat number
                var seatsInRow = rowGroup.OrderBy(s => s.SeatNo).ToList();

                foreach (var seatInfo in seatsInRow)
                {
                    string seatNumber = seatInfo.SeatNo;
                    bool isSelected = SelectedSeats.Contains(seatNumber);

                    // Extract seat number for display (e.g., "01" from "A01")
                    string displayNumber = seatNumber.Length > 1 ? seatNumber.Substring(1) : seatNumber;

                    if (seatInfo.SeatStatus == "Booked")
                    {
                        // Permanently occupied
                        phSeatGrid.Controls.Add(new Label
                        {
                            Text = displayNumber,
                            CssClass = "seat occupied",
                            ToolTip = $"Seat {seatNumber} - Booked"
                        });
                    }
                    else if (seatInfo.SeatStatus == "Locked" && seatInfo.LockedBy != currentUserId)
                    {
                        // Locked by another user
                        phSeatGrid.Controls.Add(new Label
                        {
                            Text = displayNumber,
                            CssClass = "seat occupied",
                            ToolTip = $"Seat {seatNumber} - Temporarily unavailable"
                        });
                    }
                    else
                    {
                        // Available or locked by current user
                        string seatClass = isSelected ? "seat selected" : "seat available";

                        LinkButton seat = new LinkButton
                        {
                            Text = displayNumber,
                            ID = $"seat_{seatNumber}",
                            CssClass = seatClass,
                            OnClientClick = $"handleSeatClick('{seatNumber}'); return false;",
                            ToolTip = $"Seat {seatNumber}"
                        };

                        phSeatGrid.Controls.Add(seat);
                    }
                }

                // Add aisle separator after each row
                phSeatGrid.Controls.Add(new Label { CssClass = "aisle" });
            }

            UpdateSummary();
        }


        private List<SeatInformation> GetSeatStatuses()
        {
            var seatStatuses = new List<SeatInformation>();
            string showtimeId = Request.QueryString["showtimeId"];

            if (string.IsNullOrEmpty(showtimeId))
            {
                System.Diagnostics.Debug.WriteLine("ShowtimeId is null or empty");
                return seatStatuses;
            }

            if (!int.TryParse(showtimeId, out int parsedShowtimeId))
            {
                System.Diagnostics.Debug.WriteLine($"Invalid ShowtimeId format: {showtimeId}");
                return seatStatuses;
            }


            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    System.Diagnostics.Debug.WriteLine("Database connection opened successfully");

                    // Updated query to include SeatID
                    string query = @"SELECT SeatID, SeatNo, Status, lockedBy, lockedAt
                                   FROM SeatSchedule 
                                   WHERE ShowtimeID = @ShowtimeId
                                   ORDER BY SeatNo"; // Order by SeatNo for consistent display

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeId", int.Parse(showtimeId));
                        System.Diagnostics.Debug.WriteLine($"Querying for ShowtimeID: {showtimeId}");

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            int rowCount = 0;
                            while (reader.Read())
                            {
                                rowCount++;
                                var seatInfo = new SeatInformation
                                {
                                    SeatID = reader["SeatID"]?.ToString() ?? "", // Add SeatID
                                    SeatNo = reader["SeatNo"]?.ToString() ?? "",
                                    SeatStatus = reader["Status"]?.ToString() ?? "",
                                    LockedBy = reader["lockedBy"] != DBNull.Value ? Convert.ToInt32(reader["lockedBy"]) : 0,

                                    LockedAt = reader["lockedAt"] != DBNull.Value ?
                                              Convert.ToDateTime(reader["lockedAt"]) : (DateTime?)null
                                };

                                seatStatuses.Add(seatInfo);
                                System.Diagnostics.Debug.WriteLine($"Found seat: ID={seatInfo.SeatID}, No={seatInfo.SeatNo}, Status={seatInfo.SeatStatus}");
                            }
                            System.Diagnostics.Debug.WriteLine($"Total seats found: {rowCount}");

                        }
                    }
                    System.Diagnostics.Debug.WriteLine("Database operations completed");
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, we are unable to load seats right now. Please try again later.";
                lblError.Visible = true;
                System.Diagnostics.Debug.WriteLine("Error loading seat statuses: " + ex.Message);

            }

            System.Diagnostics.Debug.WriteLine($"Passing seat status - Count: {seatStatuses.Count}");
            System.Diagnostics.Debug.WriteLine("Method completed normally");
            return seatStatuses;
        }


        private void UpdatePricingDisplay()
        {
            if (SelectedSeats.Count == 0)
            {
                // Show no seats message, hide pricing breakdown
                divNoSeatsMessage.Visible = true;
                divPricingBreakdown.Visible = false;
                divFinalTotal.Visible = false;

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
            var currentSeats = SelectedSeats;
            int currentUserId = GetCurrentUserId();

            System.Diagnostics.Debug.WriteLine("You have selected " + seatNumber);

            if (currentSeats.Contains(seatNumber))
            {
                
                currentSeats.Remove(seatNumber);

                // Reset pricing counts proportionally
                var newRegularCount = currentSeats.Count;
                int totalCurrent = AdultSeatCount + ChildElderlySeatCount;

                if (totalCurrent > newRegularCount && totalCurrent > 0)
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
            else
            {
                if (currentSeats.Count < 8)
                {
                    // ✅ Check again in real-time if seat is already locked by another user
                    if (IsSeatAvailable(seatNumber))
                    {
                       
                       
                            currentSeats.Add(seatNumber);
                            AdultSeatCount++; // Default assignment
                        
                    }
                    else
                    {
                        // 🚨 Seat is taken by someone else
                        ShowSeatTakenAlert(seatNumber); // Implement this method to notify the user (e.g., JavaScript alert or UI update)
                        return;
                    }
                }
            }

            // Save updated seat selections
            SelectedSeats = currentSeats;
        }

        private bool IsSeatAvailable(string seatNumber)
        {
            string showtimeId = Request.QueryString["showtimeId"];
            int currentUserId = GetCurrentUserId();
            bool isAvailable = false;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = @"
            SELECT Status, LockedBy 
            FROM SeatSchedule 
            WHERE SeatNo = @SeatNo AND ShowTimeID = @ShowTimeID";

                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@SeatNo", seatNumber);
                cmd.Parameters.AddWithValue("@ShowTimeID", int.Parse(showtimeId));

                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        string status = reader["Status"].ToString();
                        int? lockedBy = reader["LockedBy"] != DBNull.Value
                                        ? Convert.ToInt32(reader["LockedBy"])
                                        : (int?)null;

                        // ✅ Available if seat is not locked OR locked by current user
                        if (status != "Locked" || (status == "Locked" && lockedBy == currentUserId))
                        {
                            isAvailable = true;
                        }
                    }
                }
            }

            return isAvailable;
        }


        private void ShowSeatTakenAlert(string seatNumber)
        {
            string message = $"Seat {seatNumber} has just been selected by another user. Please choose a different seat.";
            string script = $"alert('{message}');";
            Page.ClientScript.RegisterStartupScript(this.GetType(), "SeatTakenAlert", script, true);
        }


        private bool LockSeat(string seatNumber, int userId)
        {
            string showtimeId = Request.QueryString["showtimeId"];

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check current seat status
                    string getSeatQuery = @"
                SELECT Status, LockedBy 
                FROM SeatSchedule 
                WHERE ShowtimeID = @ShowtimeId 
                AND SeatNo = @SeatNo";

                    using (SqlCommand getSeatCmd = new SqlCommand(getSeatQuery, conn))
                    {
                        getSeatCmd.Parameters.AddWithValue("@ShowtimeId", int.Parse(showtimeId));
                        getSeatCmd.Parameters.AddWithValue("@SeatNo", seatNumber);

                        using (SqlDataReader reader = getSeatCmd.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                System.Diagnostics.Debug.WriteLine($"Seat {seatNumber} not found.");
                                return false;
                            }

                            string status = reader["Status"].ToString();
                            int? lockedBy = reader["LockedBy"] != DBNull.Value
                                            ? Convert.ToInt32(reader["LockedBy"])
                                            : (int?)null;

                            reader.Close();

                            // Case 1: Seat is available → lock it
                            if (status == "Available")
                            {
                                string lockQuery = @"
                            UPDATE SeatSchedule 
                            SET Status = 'Locked', 
                                LockedBy = @UserId, 
                                LockedAt = @LockTime
                            WHERE ShowtimeID = @ShowtimeId 
                              AND SeatNo = @SeatNo 
                              AND Status = 'Available'";

                                using (SqlCommand cmd = new SqlCommand(lockQuery, conn))
                                {
                                    cmd.Parameters.AddWithValue("@UserId", userId);
                                    cmd.Parameters.AddWithValue("@LockTime", DateTime.Now);
                                    cmd.Parameters.AddWithValue("@SeatNo", seatNumber);
                                    cmd.Parameters.AddWithValue("@ShowtimeId", int.Parse(showtimeId));

                                    int rowsAffected = cmd.ExecuteNonQuery();
                                    return rowsAffected > 0;
                                }
                            }
                            // Case 2: Seat is locked by the same user → just refresh lock time
                            else if (status == "Locked" && lockedBy == userId)
                            {
                                string refreshQuery = @"
                            UPDATE SeatSchedule 
                            SET LockedAt = @LockTime
                            WHERE ShowtimeID = @ShowtimeId 
                              AND SeatNo = @SeatNo 
                              AND LockedBy = @UserId 
                              AND Status = 'Locked'";

                                using (SqlCommand cmd = new SqlCommand(refreshQuery, conn))
                                {
                                    cmd.Parameters.AddWithValue("@UserId", userId);
                                    cmd.Parameters.AddWithValue("@LockTime", DateTime.Now);
                                    cmd.Parameters.AddWithValue("@SeatNo", seatNumber);
                                    cmd.Parameters.AddWithValue("@ShowtimeId", int.Parse(showtimeId));

                                    int rowsAffected = cmd.ExecuteNonQuery();
                                    return rowsAffected > 0;
                                }
                            }
                            else
                            {
                                // Seat is locked by another user
                                System.Diagnostics.Debug.WriteLine($"Seat {seatNumber} is locked by another user.");
                                return false;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error locking seat: " + ex.Message);
                return false;
            }
        }

        private void UnlockSeat(string seatNumber)
        {
            string showtimeId = Request.QueryString["showtimeId"];
            int currentUserId = GetCurrentUserId();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"UPDATE SeatSchedule 
                                   SET Status = 'Available', 
                                       lockedBy = NULL, 
                                       lockedAt = NULL
                                   WHERE ShowtimeID = @ShowtimeId 
                                   AND SeatNo = @SeatNo 
                                   AND lockedBy = @UserId";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeId", int.Parse(showtimeId));
                        cmd.Parameters.AddWithValue("@SeatNo", seatNumber);
                        cmd.Parameters.AddWithValue("@UserId", currentUserId);

                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Sorry, we are unable to unlock seats right now. Please try again later.";
                lblError.Visible = true;
                System.Diagnostics.Debug.WriteLine("Error unlocking seat: " + ex.Message);
            }
        }

        private int GetCurrentUserId()
        {
            // Check if session has user ID and try to parse it
            if (Session["UserID"] != null && int.TryParse(Session["UserID"].ToString(), out int userId))
            {
                return userId;
            }

            // Return default user ID if not logged in
            return 0;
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

            string showtimeId = Request.QueryString["showtimeId"];
            int CurrentUserID = GetCurrentUserId();

            List<string> lockedSeats = new List<string>();
            List<string> failedSeats = new List<string>();

            foreach (var seat in SelectedSeats.ToList())
            {
                if (LockSeat(seat, CurrentUserID))
                {
                    lockedSeats.Add(seat);
                }
                else
                {
                    failedSeats.Add(seat);
                }
            }

            if (failedSeats.Any())
            {
                // rollback
                foreach (var lockedSeat in lockedSeats)
                {
                    UnlockSeat(lockedSeat);
                }

                foreach (var seat in failedSeats)
                {
                    SelectedSeats.Remove(seat);
                    ShowSeatTakenAlert(seat);
                }
                UpdateSummary();
                return;
            }

            // ✅ all locked successfully → continue with booking


            decimal totalPrice = CalculateTotalPrice(AdultSeatCount, ChildElderlySeatCount, showtimeId);

            int bookingId;
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                string sql = @"
            INSERT INTO Bookings (UserID, ShowtimeID, TotalPrice, adultCount, childCount)
            OUTPUT INSERTED.BookingID
            VALUES (@UserID, @ShowtimeID, @TotalPrice, @AdultCount, @ChildCount)";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID", CurrentUserID);
                cmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);
                cmd.Parameters.AddWithValue("@TotalPrice", totalPrice);
                cmd.Parameters.AddWithValue("@AdultCount", AdultSeatCount);
                cmd.Parameters.AddWithValue("@ChildCount", ChildElderlySeatCount);

                bookingId = (int)cmd.ExecuteScalar();
                System.Diagnostics.Debug.WriteLine("added successful");
            }

            // Store booking info in Session
            Session["SelectedSeats"] = SelectedSeats;
            Session["PaymentTimeLimit"] = DateTime.Now.AddMinutes(10);
            System.Diagnostics.Debug.WriteLine("Passing booking id");
            // Redirect to payment page
            Response.Redirect($"payment.aspx?bookingID={bookingId}");
        }

        private decimal CalculateTotalPrice(int adultCount, int childCount, string showtimeId)
        {
            decimal total = 0;

            using (SqlConnection con = new SqlConnection(connectionString))
            {
                con.Open();

                // Assume Showtimes table has a Price column
                string sql = "SELECT Price FROM Showtimes WHERE ShowtimeID = @ShowtimeID";
                SqlCommand cmd = new SqlCommand(sql, con);
                cmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);

                decimal pricePerTicket = Convert.ToDecimal(cmd.ExecuteScalar());

                // Adult tickets full price
                total = (adultCount * pricePerTicket);

                // Child/Elderly tickets 20% discount
                total += (childCount * pricePerTicket * 0.8m);
            }
            return total;
        }

        #region Database Helper Methods

        private BookingDetailInfo GetBookingDetailsByShowtimeId(int showtimeId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                        SELECT m.PosterUrl, m.Title AS MovieTitle, c.Name AS CinemaName, s.ShowtimeDate, s.Price
                        FROM Showtimes s
                        JOIN Movies m ON s.MovieID = m.MovieID
                        JOIN Halls h ON s.HallID = h.HallID
                        JOIN Cinemas c ON h.CinemaID = c.CinemaID
                        WHERE s.ShowtimeID = @ShowtimeID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return new BookingDetailInfo
                                {
                                    PosterUrl = reader["PosterUrl"]?.ToString() ?? "",
                                    MovieTitle = reader["MovieTitle"]?.ToString() ?? "",
                                    CinemaName = reader["CinemaName"]?.ToString() ?? "",
                                    ShowtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]),
                                    Price = Convert.ToDecimal(reader["Price"])
                                };
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading booking details: " + ex.Message);
            }
            return null;
        }

        // --- The old helper methods are kept below in case they are used by other parts of the application ---
        // --- If they are not used elsewhere, they can be safely removed. ---

        private Movie GetMovieByIdFromDB(int movieId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"SELECT MovieID, Title, Genre, Duration, Rating, PosterUrl, BannerUrl, Synopsis
                                   FROM Movies 
                                   WHERE MovieID = @MovieID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@MovieID", movieId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return new Movie
                                {
                                    MovieId = Convert.ToInt32(reader["MovieID"]),
                                    Title = reader["Title"]?.ToString() ?? "",
                                    Category = reader["Genre"]?.ToString() ?? "",
                                    Rating = reader["Rating"]?.ToString() ?? "",
                                    PosterUrl = reader["PosterUrl"]?.ToString() ?? "",
                                    BanUrl = reader["BannerUrl"]?.ToString() ?? "",
                                    Duration = reader["Duration"]?.ToString() ?? ""
                                };
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading movie: " + ex.Message);
            }

            return null;
        }

        private Cinema GetCinemaByIdFromDB(int cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"SELECT CinemaID, Name, Location
                                   FROM Cinemas 
                                   WHERE CinemaID = @CinemaID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", cinemaId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return new Cinema
                                {
                                    TheaterId = Convert.ToInt32(reader["CinemaID"]),
                                    TheaterName = reader["Name"]?.ToString() ?? "",
                                    Location = reader["Location"]?.ToString() ?? ""
                                };
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading cinema: " + ex.Message);
            }

            return null;
        }

        private Showtime GetShowtimeByIdFromDB(int showtimeId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"SELECT ShowtimeID, ShowtimeDate, Price
                                   FROM Showtimes 
                                   WHERE ShowtimeID = @ShowtimeID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", showtimeId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                DateTime showtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]);
                                return new Showtime
                                {
                                    ShowtimeId = Convert.ToInt32(reader["ShowtimeID"]),
                                    ShowTime = showtimeDate.ToString("h:mm tt"),
                                    Price = Convert.ToDecimal(reader["Price"]).ToString("F2")
                                };
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading showtime: " + ex.Message);
            }

            return null;
        }
        #endregion
    }

    // Helper class for the consolidated booking details query
    public class BookingDetailInfo
    {
        public string PosterUrl { get; set; }
        public string MovieTitle { get; set; }
        public string CinemaName { get; set; }
        public DateTime ShowtimeDate { get; set; }
        public decimal Price { get; set; }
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


    public class SeatInformation
    {
        public string SeatID { get; set; }
        public string SeatNo { get; set; }
        public string SeatStatus { get; set; } // Available, Locked, Booked
        public int LockedBy { get; set; }
        public DateTime? LockedAt { get; set; }
    }
}
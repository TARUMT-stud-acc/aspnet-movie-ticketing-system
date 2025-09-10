using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;

namespace MovieTicketingSystem
{
    public partial class SeatManagement : System.Web.UI.Page
    {
        // Constants
        private const int DEFAULT_SEATS = 80;
        private const int MAX_SEATS = 100;
        private const int SEATS_PER_ROW = 8;
        private const int LOCK_TIMEOUT_MINUTES = 10;

        // Connection string
        private string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        // Properties for maintaining state
        private int SelectedCinemaId
        {
            get { return ViewState["SelectedCinemaId"] as int? ?? 0; }
            set { ViewState["SelectedCinemaId"] = value; }
        }

        private int SelectedShowtimeId
        {
            get { return ViewState["SelectedShowtimeId"] as int? ?? 0; }
            set { ViewState["SelectedShowtimeId"] = value; }
        }

        private DateTime SelectedDate
        {
            get { return ViewState["SelectedDate"] as DateTime? ?? DateTime.Today; }
            set { ViewState["SelectedDate"] = value; }
        }

        public bool IsToday
        {
            get { return SelectedDate.Date == DateTime.Today; }
        }

        public bool IsPastDate
        {
            get { return SelectedDate.Date < DateTime.Today; }
        }

        public bool IsFutureDate
        {
            get { return SelectedDate.Date > DateTime.Today; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    // Clean up expired seat locks before loading
                    CleanupExpiredSeatLocks();

                    // Initialize page
                    LoadCinemas();
                    txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                    SelectedDate = DateTime.Today;

                    ShowNoSelectionState();
                }
                else
                {
                    // Clean up expired locks on every postback
                    CleanupExpiredSeatLocks();

                    // FIXED: Restore state from ViewState first, then from controls
                    RestoreStateFromControls();

                    // FIXED: Reload seat management after any postback that might have changed seat data
                    if (SelectedShowtimeId > 0)
                    {
                        LoadSeatManagement();
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("Page_Load", ex);
                ShowNotification("Sorry, we are unable to load the seat management page right now. Please try again later.", "error");
                // Redirect to error page for critical errors
                Session["ErrorMessage"] = "Sorry, we are unable to load the seat management page right now. Please try again later.";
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

        // FIXED: New method to restore state from form controls after postback
        private void RestoreStateFromControls()
        {
            // Restore cinema selection
            if (int.TryParse(ddlCinema.SelectedValue, out int cinemaId) && cinemaId > 0)
            {
                SelectedCinemaId = cinemaId;
            }

            // Restore date selection
            if (DateTime.TryParse(txtDate.Text, out DateTime selectedDate))
            {
                SelectedDate = selectedDate;
            }

            // Restore showtime selection
            if (int.TryParse(ddlShowtime.SelectedValue, out int showtimeId) && showtimeId > 0)
            {
                SelectedShowtimeId = showtimeId;
                hdnCurrentShowtimeId.Value = showtimeId.ToString();
            }
            else if (!string.IsNullOrEmpty(hdnCurrentShowtimeId.Value) &&
                     int.TryParse(hdnCurrentShowtimeId.Value, out int hiddenShowtimeId))
            {
                // FIXED: Also check hidden field for showtime ID
                SelectedShowtimeId = hiddenShowtimeId;
                if (ddlShowtime.Items.FindByValue(hiddenShowtimeId.ToString()) != null)
                {
                    ddlShowtime.SelectedValue = hiddenShowtimeId.ToString();
                }
            }
        }

        #region Data Loading Methods

        private void LoadCinemas()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = "SELECT CinemaID, Name FROM Cinemas ORDER BY Name";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        ddlCinema.Items.Clear();
                        ddlCinema.Items.Add(new ListItem("Select Cinema", "0"));

                        while (reader.Read())
                        {
                            ddlCinema.Items.Add(new ListItem(
                                reader["Name"].ToString(),
                                reader["CinemaID"].ToString()
                            ));
                        }
                    }
                }

                // FIXED: Restore selected cinema after loading
                if (SelectedCinemaId > 0)
                {
                    ddlCinema.SelectedValue = SelectedCinemaId.ToString();
                }
            }
            catch (Exception ex)
            {
                LogError("LoadCinemas", ex);
                ShowNotification("Sorry, we are unable to load cinemas right now. Please try again later.", "error");
            }
        }

        private void LoadShowtimes()
        {
            try
            {
                if (SelectedCinemaId == 0 || SelectedDate == DateTime.MinValue)
                {
                    ddlShowtime.Items.Clear();
                    ddlShowtime.Items.Add(new ListItem("Select Cinema and Date first", "0"));
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                SELECT s.ShowtimeID, m.Title, s.ShowtimeDate, h.HallName
                FROM Showtimes s
                INNER JOIN Movies m ON s.MovieID = m.MovieID
                INNER JOIN Halls h ON s.HallID = h.HallID
                WHERE h.CinemaID = @CinemaID 
                AND CAST(s.ShowtimeDate AS DATE) = @Date
                ORDER BY s.ShowtimeDate";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CinemaID", SelectedCinemaId);
                        cmd.Parameters.AddWithValue("@Date", SelectedDate.Date);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            ddlShowtime.Items.Clear();
                            ddlShowtime.Items.Add(new ListItem("Select Showtime", "0"));

                            bool hasItems = false;
                            while (reader.Read())
                            {
                                hasItems = true;
                                DateTime showtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]);
                                string displayText = $"{reader["Title"]} - {showtimeDate:hh:mm tt} - {reader["HallName"]}";

                                ddlShowtime.Items.Add(new ListItem(
                                    displayText,
                                    reader["ShowtimeID"].ToString()
                                ));
                            }

                            // Show/hide no showtimes message
                            pnlNoShowtimes.Visible = !hasItems && IsFutureDate;
                        }
                    }
                }

                // FIXED: Restore selected showtime after loading
                if (SelectedShowtimeId > 0)
                {
                    ddlShowtime.SelectedValue = SelectedShowtimeId.ToString();
                }
            }
            catch (Exception ex)
            {
                LogError("LoadShowtimes", ex);
                ShowNotification("Sorry, we are unable to load show times right now. Please try again later.", "error");
            }
        }

        private ShowtimeInfo LoadShowtimeDetails()
        {
            if (SelectedShowtimeId == 0) return null;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                SELECT s.ShowtimeID, s.ShowtimeDate, s.Price,
                       m.MovieID, m.Title, m.Genre, m.Duration, m.Rating, m.Synopsis, m.PosterUrl,
                       h.HallID, h.HallName,
                       c.CinemaID, c.Name as CinemaName
                FROM Showtimes s
                INNER JOIN Movies m ON s.MovieID = m.MovieID
                INNER JOIN Halls h ON s.HallID = h.HallID
                INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE s.ShowtimeID = @ShowtimeID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return new ShowtimeInfo
                                {
                                    ShowtimeID = Convert.ToInt32(reader["ShowtimeID"]),
                                    ShowtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]),
                                    Price = Convert.ToDecimal(reader["Price"]),
                                    MovieID = Convert.ToInt32(reader["MovieID"]),
                                    MovieTitle = reader["Title"].ToString(),
                                    Genre = reader["Genre"].ToString(),
                                    Duration = Convert.ToInt32(reader["Duration"]),
                                    Rating = reader["Rating"].ToString(),
                                    Synopsis = reader["Synopsis"].ToString(),
                                    PosterUrl = reader["PosterUrl"].ToString(),
                                    HallID = Convert.ToInt32(reader["HallID"]),
                                    HallName = reader["HallName"].ToString(),
                                    CinemaID = Convert.ToInt32(reader["CinemaID"]),
                                    CinemaName = reader["CinemaName"].ToString()
                                };
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("LoadShowtimeDetails", ex);
                ShowNotification("Sorry, we are unable to load showtime details right now. Please try again later.", "error");
            }

            return null;
        }

        #endregion

        #region Event Handlers

        protected void ddlCinema_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlCinema.SelectedValue, out int cinemaId))
            {
                SelectedCinemaId = cinemaId;
                LoadShowtimes();
                ShowNoSelectionState();
            }
        }

        protected void txtDate_TextChanged(object sender, EventArgs e)
        {
            if (DateTime.TryParse(txtDate.Text, out DateTime selectedDate))
            {
                SelectedDate = selectedDate;
                LoadShowtimes();
                ShowNoSelectionState();
            }
        }

        protected void ddlShowtime_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlShowtime.SelectedValue, out int showtimeId) && showtimeId > 0)
            {
                SelectedShowtimeId = showtimeId;
                hdnCurrentShowtimeId.Value = showtimeId.ToString();
                LoadSeatManagement();
            }
            else
            {
                ShowNoSelectionState();
            }
        }

        #endregion

        #region Seat Management Loading

        private void LoadSeatManagement()
        {
            var showtimeInfo = LoadShowtimeDetails();
            if (showtimeInfo == null)
            {
                ShowNoSelectionState();
                return;
            }

            // Only clean up expired locks - trigger handles seat creation
            CleanupExpiredSeatLocks(showtimeInfo.ShowtimeID);

            pnlNoSelection.Visible = false;
            pnlContextBanner.Visible = true;
            pnlMovieShowcase.Visible = true;
            pnlSeatInterface.Visible = true;

            ConfigureContextBanner();
            ConfigureInterfaceControls();
            LoadMovieShowcase(showtimeInfo);
            GenerateSeatGrid();
            UpdateStatistics();
            UpdateModalData();
        }

        private void ConfigureContextBanner()
        {
            if (IsPastDate)
            {
                contextBanner.Attributes["class"] = "context-banner past";
                contextIcon.Attributes["class"] = "fas fa-history";
                lblContextTitle.Text = $"Historical View - {SelectedDate:MMMM dd, yyyy}";
                lblContextSubtitle.Text = "Read-only mode • Historical data viewing";
                pnlContextActions.Visible = false;
            }
            else if (IsToday)
            {
                contextBanner.Attributes["class"] = "context-banner today";
                contextIcon.Attributes["class"] = "fas fa-clock";
                lblContextTitle.Text = "Live Management - Today";
                lblContextSubtitle.Text = "Real-time tracking • Live user bookings";
                pnlContextActions.Visible = true;
                pnlQuickInProgress.Visible = true;
            }
            else // Future date
            {
                contextBanner.Attributes["class"] = "context-banner future";
                contextIcon.Attributes["class"] = "fas fa-calendar-plus";
                lblContextTitle.Text = $"Future Planning - {SelectedDate:MMMM dd, yyyy}";
                lblContextSubtitle.Text = "Full admin control • All operations available";
                pnlContextActions.Visible = true;
                pnlQuickInProgress.Visible = false;
            }
        }

        private void ConfigureInterfaceControls()
        {
            // Show/hide controls based on date
            pnlInterfaceControls.Visible = !IsPastDate;

            // Show/hide statistics based on date
            pnlInProgressStat.Visible = IsToday || IsFutureDate;
            pnlDisabledStat.Visible = !IsPastDate;

            // Show/hide legend items
            pnlLegendInProgress.Visible = IsToday || IsFutureDate;
            pnlLegendDisabled.Visible = !IsPastDate;
        }

        private void LoadMovieShowcase(ShowtimeInfo info)
        {
            // Set backdrop and poster
            imgBackdrop.ImageUrl = info.PosterUrl;
            imgMoviePoster.ImageUrl = info.PosterUrl;

            // Set movie details
            lblMovieTitle.Text = info.MovieTitle;
            lblShowTime.Text = $"{info.ShowtimeDate:hh:mm tt} - {info.ShowtimeDate.AddMinutes(info.Duration):hh:mm tt}";
            lblHallName.Text = info.HallName;
            lblShowDate.Text = info.ShowtimeDate.ToString("MMM dd, yyyy");
            lblGenre.Text = info.Genre;
            lblDuration.Text = $"{info.Duration} min";
            lblRating.Text = info.Rating;
            lblSynopsis.Text = info.Synopsis;

            // Update capacity bar
            UpdateCapacityDisplay();
        }

        private void UpdateCapacityDisplay()
        {
            var stats = GetSeatStatistics();
            decimal occupancyRate = stats.TotalSeats > 0 ?
                (decimal)stats.ReservedSeats / stats.TotalSeats * 100 : 0;

            capacityFill.Style["width"] = occupancyRate.ToString("F1") + "%";
            lblCapacityText.Text = $"{stats.ReservedSeats}/{stats.TotalSeats} seats reserved ({occupancyRate:F1}%)";
        }

        #endregion

        #region Seat Grid Generation

        private void GenerateSeatGrid()
        {
            phSeatGrid.Controls.Clear();

            var seatData = GetSeatData();
            if (seatData.Count == 0)
            {
                pnlSeatGrid.Visible = false;
                pnlEmptySeatGrid.Visible = true;
                return;
            }

            pnlSeatGrid.Visible = true;
            pnlEmptySeatGrid.Visible = false;

            // Group seats by row
            var seatsByRow = seatData
                .GroupBy(s => s.SeatNo[0])
                .OrderBy(g => g.Key)
                .ToList();

            foreach (var rowGroup in seatsByRow)
            {
                // Create row container
                var rowDiv = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                rowDiv.Attributes["class"] = "seat-row";

                // Add row label
                var rowLabel = new Label
                {
                    Text = rowGroup.Key.ToString(),
                    CssClass = "row-label"
                };
                rowDiv.Controls.Add(rowLabel);

                // Create seats container
                var seatsDiv = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                seatsDiv.Attributes["class"] = "row-seats";

                // Add seats in row
                var seatsInRow = rowGroup.OrderBy(s => s.SeatNo).ToList();
                for (int i = 0; i < seatsInRow.Count; i++)
                {
                    var seat = seatsInRow[i];
                    var seatElement = CreateSeatElement(seat);
                    seatsDiv.Controls.Add(seatElement);

                    // Add aisle space after 4th seat
                    if (i == 3)
                    {
                        var aisle = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                        aisle.Attributes["class"] = "aisle-space";
                        seatsDiv.Controls.Add(aisle);
                    }
                }

                rowDiv.Controls.Add(seatsDiv);
                phSeatGrid.Controls.Add(rowDiv);
            }
        }

        private Control CreateSeatElement(SeatData seat)
        {
            string seatClass = $"seat {seat.Status.ToLower()}";
            string displayNumber = seat.SeatNo.Substring(1);
            bool canSelect = false;

            // Determine if seat can be selected for editing (Available or Disabled can be edited)
            if (!IsPastDate)
            {
                canSelect = (seat.Status == "Available" || seat.Status == "Disabled");
            }

            var seatLabel = new Label
            {
                Text = displayNumber,
                CssClass = seatClass,
                ToolTip = $"Seat {seat.SeatNo} - {seat.Status}"
            };

            if (canSelect)
            {
                seatLabel.CssClass += " selectable";
                seatLabel.Attributes["onclick"] = $"selectSeatForEdit(this, '{seat.SeatIdentity}', '{seat.SeatNo}', '{seat.Status}');";
                seatLabel.Attributes["data-seat-identity"] = seat.SeatIdentity.ToString();
                seatLabel.Attributes["data-seat-no"] = seat.SeatNo;
                seatLabel.Attributes["data-status"] = seat.Status;
            }

            // Add lock indicator for locked seats
            if (seat.Status == "Locked" && IsToday)
            {
                var container = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                container.Attributes["class"] = seatClass;
                container.Attributes["title"] = seatLabel.ToolTip;

                container.Controls.Add(new LiteralControl(displayNumber));

                var lockDiv = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                lockDiv.Attributes["class"] = "lock-indicator";

                if (seat.LockedAt.HasValue)
                {
                    DateTime expiry = seat.LockedAt.Value.AddMinutes(LOCK_TIMEOUT_MINUTES);
                    lockDiv.Attributes["data-expires"] = expiry.ToString("yyyy-MM-ddTHH:mm:ss");
                }

                lockDiv.InnerHtml = "<i class='fas fa-lock'></i><div class='lock-timer'></div>";
                container.Controls.Add(lockDiv);

                return container;
            }

            return seatLabel;
        }


        private List<SeatData> GetSeatData()
        {
            var seatData = new List<SeatData>();

            if (SelectedShowtimeId == 0) return seatData;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                SELECT SeatIdentity, seatID, SeatNo, Status, lockedBy, lockedAt
                FROM SeatSchedule
                WHERE ShowTimeID = @ShowtimeID
                ORDER BY SeatNo";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                seatData.Add(new SeatData
                                {
                                    SeatIdentity = Convert.ToInt32(reader["SeatIdentity"]),
                                    SeatID = reader["seatID"].ToString(),
                                    SeatNo = reader["SeatNo"].ToString(),
                                    Status = reader["Status"].ToString(),
                                    LockedBy = reader["lockedBy"] != DBNull.Value ?
                                              Convert.ToInt32(reader["lockedBy"]) : (int?)null,
                                    LockedAt = reader["lockedAt"] != DBNull.Value ?
                                              Convert.ToDateTime(reader["lockedAt"]) : (DateTime?)null
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetSeatData", ex);
                ShowNotification("Sorry, we are unable to load seat data right now. Please try again later.", "error");
            }

            return seatData;
        }

        #endregion

        #region Statistics

        // Fix 2: Updated statistics to handle all 4 statuses
        private SeatStatistics GetSeatStatistics()
        {
            var stats = new SeatStatistics();

            if (SelectedShowtimeId == 0) return stats;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
        SELECT Status, COUNT(*) as Count
        FROM SeatSchedule
        WHERE ShowTimeID = @ShowtimeID
        GROUP BY Status";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                string status = reader["Status"].ToString();
                                int count = Convert.ToInt32(reader["Count"]);

                                switch (status)
                                {
                                    case "Available":
                                        stats.AvailableSeats = count;
                                        break;
                                    case "Booked":
                                        stats.ReservedSeats = count;
                                        break;
                                    case "Locked":
                                        stats.InProgressSeats = count;
                                        break;
                                    case "Disabled":
                                        stats.DisabledSeats = count;
                                        break;
                                }
                            }
                        }
                    }

                    stats.TotalSeats = stats.AvailableSeats + stats.ReservedSeats +
                                      stats.InProgressSeats + stats.DisabledSeats;
                }
            }
            catch (Exception ex)
            {
                LogError("GetSeatStatistics", ex);
                ShowNotification("Sorry, we are unable to load statistics right now. Please try again later.", "error");
            }

            return stats;
        }

        private void UpdateStatistics()
        {
            var stats = GetSeatStatistics();

            // Update main statistics
            lblTotalSeats.Text = stats.TotalSeats.ToString();
            lblAvailableSeats.Text = stats.AvailableSeats.ToString();
            lblReservedSeats.Text = stats.ReservedSeats.ToString();
            lblInProgressSeats.Text = stats.InProgressSeats.ToString();
            lblDisabledSeats.Text = stats.DisabledSeats.ToString();

            // Update quick stats in context banner
            lblQuickAvailable.Text = stats.AvailableSeats.ToString();
            lblQuickReserved.Text = stats.ReservedSeats.ToString();
            lblQuickInProgress.Text = stats.InProgressSeats.ToString();

            // Update capacity display
            UpdateCapacityDisplay();
        }

        private void UpdateModalData()
        {
            var stats = GetSeatStatistics();

            // Update Add Modal
            lblCurrentSeatCount.Text = stats.TotalSeats.ToString();
            lblAvailableSlots.Text = (MAX_SEATS - stats.TotalSeats).ToString();

            // Update Delete Modal  
            lblCurrentSeatCountDelete.Text = stats.TotalSeats.ToString();
        }

        #endregion

        #region CRUD Operations

        protected void btnConfirmAdd_Click(object sender, EventArgs e)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine($"Add button clicked. Current SelectedShowtimeId: {SelectedShowtimeId}");

                if (SelectedShowtimeId == 0)
                {
                    ShowNotification("No showtime selected. Please refresh and try again.", "error");
                    return;
                }

                if (!int.TryParse(txtSeatsToAdd.Text, out int seatsToAdd) || seatsToAdd <= 0)
                {
                    ShowNotification("Please enter a valid number of seats to add", "error");
                    return;
                }

                var stats = GetSeatStatistics();
                int availableSlots = MAX_SEATS - stats.TotalSeats;

                if (seatsToAdd > availableSlots)
                {
                    ShowNotification($"Cannot add {seatsToAdd} seats. Only {availableSlots} slots available", "error");
                    return;
                }

                System.Diagnostics.Debug.WriteLine($"Adding {seatsToAdd} seats to showtime {SelectedShowtimeId}");

                int currentCount = GetCurrentSeatCount();
                System.Diagnostics.Debug.WriteLine($"Current seat count before: {currentCount}");

                AddSeatsToShowtime(seatsToAdd);

                int newCount = GetCurrentSeatCount();
                System.Diagnostics.Debug.WriteLine($"Current seat count after: {newCount}");

                if (newCount > currentCount)
                {
                    txtSeatsToAdd.Text = "";
                    ShowNotification($"{newCount - currentCount} seats added successfully", "success");

                    // Refresh display
                    GenerateSeatGrid();
                    UpdateStatistics();
                    UpdateModalData();

                    ScriptManager.RegisterStartupScript(this, GetType(), "CloseAddModalDelay",
                        "setTimeout(function() { closeModal('addSeatsModal'); document.getElementById('addSeatsModal').style.pointerEvents = ''; }, 2000);", true);
                }
                else
                {
                    ShowNotification("No seats were added. Please try again.", "error");
                }
            }
            catch (Exception ex)
            {
                LogError("btnConfirmAdd_Click", ex);
                System.Diagnostics.Debug.WriteLine($"Error adding seats: {ex.Message}");
                ShowNotification("Sorry, we are unable to add seats right now. Please try again later.", "error");
            }
        }

        private int GetCurrentSeatCount()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = "SELECT COUNT(*) FROM SeatSchedule WHERE ShowTimeID = @ShowtimeID";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);
                        return Convert.ToInt32(cmd.ExecuteScalar());
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error getting seat count: {ex.Message}");
                return 0;
            }
        }

        private void AddSeatsToShowtime(int seatsToAdd)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                using (SqlTransaction transaction = conn.BeginTransaction())
                {
                    try
                    {
                        // Find the last seat to determine where to add new seats
                        string findLastSeatQuery = @"
                    SELECT TOP 1 SeatNo 
                    FROM SeatSchedule 
                    WHERE ShowTimeID = @ShowtimeID 
                    ORDER BY SeatNo DESC";

                        string lastSeatNo = "";
                        using (SqlCommand cmd = new SqlCommand(findLastSeatQuery, conn, transaction))
                        {
                            cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);
                            var result = cmd.ExecuteScalar();
                            lastSeatNo = result?.ToString() ?? "J08"; // Default if no seats exist
                        }

                        System.Diagnostics.Debug.WriteLine($"Last seat found: {lastSeatNo}");

                        // Parse last seat to determine next position
                        char lastRow = lastSeatNo[0];
                        int lastSeatNum = int.Parse(lastSeatNo.Substring(1));

                        string[] allRows = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M" };
                        int currentRowIndex = Array.IndexOf(allRows, lastRow.ToString());
                        int currentSeatNum = lastSeatNum;

                        System.Diagnostics.Debug.WriteLine($"Starting from row {currentRowIndex} ({allRows[currentRowIndex]}), seat {currentSeatNum}");

                        // Add seats
                        for (int i = 0; i < seatsToAdd; i++)
                        {
                            currentSeatNum++;

                            // Move to next row if current row is full
                            if (currentSeatNum > SEATS_PER_ROW)
                            {
                                currentRowIndex++;
                                currentSeatNum = 1;

                                if (currentRowIndex >= allRows.Length)
                                {
                                    throw new Exception("Maximum rows exceeded");
                                }
                            }

                            string newSeatNo = $"{allRows[currentRowIndex]}{currentSeatNum:D2}";
                            System.Diagnostics.Debug.WriteLine($"Adding seat: {newSeatNo}");

                            string insertQuery = @"
                        INSERT INTO SeatSchedule (ShowTimeID, SeatNo, Status)
                        VALUES (@ShowTimeID, @SeatNo, 'Available')";

                            using (SqlCommand cmd = new SqlCommand(insertQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@ShowTimeID", SelectedShowtimeId);
                                cmd.Parameters.AddWithValue("@SeatNo", newSeatNo);
                                int rowsAffected = cmd.ExecuteNonQuery();

                                if (rowsAffected == 0)
                                {
                                    throw new Exception($"Failed to insert seat {newSeatNo}");
                                }
                            }
                        }

                        transaction.Commit();
                        System.Diagnostics.Debug.WriteLine($"Successfully added {seatsToAdd} seats");
                    }
                    catch (Exception ex)
                    {
                        transaction.Rollback();
                        System.Diagnostics.Debug.WriteLine($"Transaction rolled back due to error: {ex.Message}");
                        throw;
                    }
                }
            }
        }

        protected void btnConfirmEdit_Click(object sender, EventArgs e)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine($"Edit button clicked. Current SelectedShowtimeId: {SelectedShowtimeId}");

                if (SelectedShowtimeId == 0)
                {
                    ShowNotification("No showtime selected. Please refresh and try again.", "error");
                    return;
                }

                if (string.IsNullOrEmpty(hdnSelectedSeatId.Value))
                {
                    ShowNotification("Please select a seat first", "error");
                    return;
                }

                int seatIdentity = int.Parse(hdnSelectedSeatId.Value);
                string seatNo = hdnSelectedSeatNo.Value;
                string newStatus = ddlEditStatus.SelectedValue;
                string reason = txtEditReason.Text.Trim();

                System.Diagnostics.Debug.WriteLine($"Updating seat {seatNo} (ID: {seatIdentity}) to status {newStatus}");

                UpdateSeatStatus(seatIdentity, newStatus, reason);

                // Clear form fields
                hdnSelectedSeatId.Value = "";
                hdnSelectedSeatNo.Value = "";
                ddlEditStatus.SelectedIndex = 0;
                txtEditReason.Text = "";

                System.Diagnostics.Debug.WriteLine("Seat updated successfully");

                ShowNotification($"Seat {seatNo} updated to {newStatus} successfully", "success");

                // Refresh display
                GenerateSeatGrid();
                UpdateStatistics();
                UpdateModalData();

                ScriptManager.RegisterStartupScript(this, GetType(), "CloseEditModalDelay",
                    "setTimeout(function() { closeModal('editSeatModal'); clearSeatSelection(); document.getElementById('editSeatModal').style.pointerEvents = ''; }, 2000);", true);
            }
            catch (Exception ex)
            {
                LogError("btnConfirmEdit_Click", ex);
                System.Diagnostics.Debug.WriteLine($"Error updating seat: {ex.Message}");
                ShowNotification("Sorry, we are unable to update the seat right now. Please try again later.", "error");
            }
        }

        private void UpdateSeatStatus(int seatIdentity, string newStatus, string reason)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // Check if seat can be updated
                string checkQuery = @"
            SELECT Status, lockedBy, SeatNo
            FROM SeatSchedule 
            WHERE SeatIdentity = @SeatIdentity";

                using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                {
                    checkCmd.Parameters.AddWithValue("@SeatIdentity", seatIdentity);
                    using (SqlDataReader reader = checkCmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            string currentStatus = reader["Status"].ToString();
                            string seatNo = reader["SeatNo"].ToString();

                            System.Diagnostics.Debug.WriteLine($"Seat {seatNo} current status: {currentStatus}, changing to: {newStatus}");

                            if (currentStatus == "Booked")
                            {
                                throw new Exception("Cannot modify booked seats");
                            }

                            if (currentStatus == "Locked")
                            {
                                var lockedBy = reader["lockedBy"];
                                if (lockedBy != DBNull.Value)
                                {
                                    throw new Exception("Seat is currently locked by a user");
                                }
                            }
                        }
                        else
                        {
                            throw new Exception("Seat not found");
                        }
                    }
                }

                // Update seat status with all 4 allowed values
                string updateQuery = @"
            UPDATE SeatSchedule 
            SET Status = @Status,
                lockedBy = NULL,
                lockedAt = NULL
            WHERE SeatIdentity = @SeatIdentity";

                using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@Status", newStatus);
                    cmd.Parameters.AddWithValue("@SeatIdentity", seatIdentity);

                    int rowsAffected = cmd.ExecuteNonQuery();
                    System.Diagnostics.Debug.WriteLine($"Seat update affected {rowsAffected} rows");

                    if (rowsAffected == 0)
                    {
                        throw new Exception("No rows were updated. Seat may not exist.");
                    }
                }

                // Log the change
                if (!string.IsNullOrEmpty(reason))
                {
                    System.Diagnostics.Debug.WriteLine($"Seat {seatIdentity} status changed to {newStatus}. Reason: {reason}");
                }
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            try
            {
                if (!int.TryParse(txtSeatsToDelete.Text, out int seatsToDelete) || seatsToDelete <= 0)
                {
                    ShowNotification("Please enter a valid number of seats to delete", "error");
                    return;
                }

                var stats = GetSeatStatistics();
                if (seatsToDelete > stats.TotalSeats)
                {
                    ShowNotification($"Cannot delete {seatsToDelete} seats. Only {stats.TotalSeats} seats available", "error");
                    return;
                }

                string reason = ddlDeleteReason.SelectedValue;
                DeleteSeatsFromShowtime(seatsToDelete, reason);

                // FIXED: Clear the form fields after successful operation
                txtSeatsToDelete.Text = "";
                ddlDeleteReason.SelectedIndex = 0;

                ShowNotification($"{seatsToDelete} seats deleted successfully", "success");

                // FIXED: Reload everything including dropdowns to maintain state
                LoadCinemas();
                LoadShowtimes();
                LoadSeatManagement();

                // Close modal
                ScriptManager.RegisterStartupScript(this, GetType(), "CloseDeleteModal",
                    "closeModal('deleteSeatsModal');", true);
            }
            catch (Exception ex)
            {
                LogError("btnConfirmDelete_Click", ex);
                ShowNotification("Sorry, we are unable to delete seats right now. Please try again later.", "error");
            }
        }

        private void DeleteSeatsFromShowtime(int seatsToDelete, string reason)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                using (SqlTransaction transaction = conn.BeginTransaction())
                {
                    try
                    {
                        // Get the last seats to delete (from the end)
                        string getSeatsQuery = @"
                    SELECT TOP (@SeatsToDelete) SeatIdentity, SeatNo, Status
                    FROM SeatSchedule 
                    WHERE ShowTimeID = @ShowtimeID 
                    ORDER BY SeatNo DESC";

                        var seatsToRemove = new List<int>();
                        using (SqlCommand cmd = new SqlCommand(getSeatsQuery, conn, transaction))
                        {
                            cmd.Parameters.AddWithValue("@SeatsToDelete", seatsToDelete);
                            cmd.Parameters.AddWithValue("@ShowtimeID", SelectedShowtimeId);

                            using (SqlDataReader reader = cmd.ExecuteReader())
                            {
                                while (reader.Read())
                                {
                                    string status = reader["Status"].ToString();
                                    // Can only delete Available or Disabled seats
                                    if (status == "Booked" || status == "Locked")
                                    {
                                        throw new Exception($"Cannot delete seat {reader["SeatNo"]} - it is {status.ToLower()}");
                                    }
                                    seatsToRemove.Add(Convert.ToInt32(reader["SeatIdentity"]));
                                }
                            }
                        }

                        if (seatsToRemove.Count != seatsToDelete)
                        {
                            throw new Exception("Some seats cannot be deleted due to their current status");
                        }

                        // Delete the seats
                        foreach (int seatIdentity in seatsToRemove)
                        {
                            string deleteQuery = "DELETE FROM SeatSchedule WHERE SeatIdentity = @SeatIdentity";
                            using (SqlCommand cmd = new SqlCommand(deleteQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@SeatIdentity", seatIdentity);
                                int rowsDeleted = cmd.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Deleted seat with identity {seatIdentity}, rows affected: {rowsDeleted}");
                            }
                        }

                        transaction.Commit();
                        System.Diagnostics.Debug.WriteLine($"Successfully deleted {seatsToDelete} seats. Reason: {reason}");
                    }
                    catch
                    {
                        transaction.Rollback();
                        throw;
                    }
                }
            }
        }

        #endregion

        #region Utility Methods

        public static void LogError(string method, Exception ex)
        {
            try
            {
                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var errorFile = Path.Combine(logPath, $"seatmanagement_errors_{DateTime.Now:yyyy-MM-dd}.log");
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
    
        private void CleanupExpiredSeatLocks(int? specificShowtimeId = null)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                UPDATE SeatSchedule 
                SET Status = 'Available', 
                    lockedBy = NULL, 
                    lockedAt = NULL
                WHERE Status = 'Locked' 
                AND lockedAt < @ExpiryTime";

                    if (specificShowtimeId.HasValue)
                    {
                        query += " AND ShowTimeID = @ShowtimeID";
                    }

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ExpiryTime", DateTime.Now.AddMinutes(-LOCK_TIMEOUT_MINUTES));

                        if (specificShowtimeId.HasValue)
                        {
                            cmd.Parameters.AddWithValue("@ShowtimeID", specificShowtimeId.Value);
                        }

                        int rowsUpdated = cmd.ExecuteNonQuery();
                        if (rowsUpdated > 0)
                        {
                            System.Diagnostics.Debug.WriteLine($"Released {rowsUpdated} expired seat locks");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("CleanupExpiredSeatLocks", ex);
                System.Diagnostics.Debug.WriteLine("Error cleaning up expired seat locks: " + ex.Message);
            }
        }

        private void ShowNoSelectionState()
        {
            pnlNoSelection.Visible = true;
            pnlContextBanner.Visible = false;
            pnlMovieShowcase.Visible = false;
            pnlSeatInterface.Visible = false;
        }

        private void ShowNotification(string message, string type)
        {
            string script = $"showNotification('{message.Replace("'", "\\'")}', '{type}');";
            ScriptManager.RegisterStartupScript(this, GetType(), "ShowNotification", script, true);
        }

        #endregion
    }

    #region Helper Classes

    public class ShowtimeInfo
    {
        public int ShowtimeID { get; set; }
        public DateTime ShowtimeDate { get; set; }
        public decimal Price { get; set; }
        public int MovieID { get; set; }
        public string MovieTitle { get; set; }
        public string Genre { get; set; }
        public int Duration { get; set; }
        public string Rating { get; set; }
        public string Synopsis { get; set; }
        public string PosterUrl { get; set; }
        public int HallID { get; set; }
        public string HallName { get; set; }
        public int CinemaID { get; set; }
        public string CinemaName { get; set; }
    }

    public class SeatData
    {
        public int SeatIdentity { get; set; }
        public string SeatID { get; set; }
        public string SeatNo { get; set; }
        public string Status { get; set; }
        public int? LockedBy { get; set; }
        public DateTime? LockedAt { get; set; }
    }

    public class SeatStatistics
    {
        public int TotalSeats { get; set; }
        public int AvailableSeats { get; set; }
        public int ReservedSeats { get; set; }
        public int InProgressSeats { get; set; }
        public int DisabledSeats { get; set; }
    }
        #endregion
}
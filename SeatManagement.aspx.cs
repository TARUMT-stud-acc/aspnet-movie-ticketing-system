using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MovieTicketingSystem
{
    public partial class SeatManagement : System.Web.UI.Page
    {
        // Constants
        private const int MAX_SEATS = 60; // Changed to 60 seats (7 rows x 8 seats + 4 seats)
        private const int SEATS_PER_ROW = 8; // 8 seats per row

        // Properties to maintain state
        public Dictionary<string, SeatInfo> SeatData
        {
            get
            {
                return ViewState["SeatData"] as Dictionary<string, SeatInfo> ?? InitializeSeatData();
            }
            set
            {
                ViewState["SeatData"] = value;
            }
        }

        public int TotalSeats
        {
            get
            {
                return ViewState["TotalSeats"] as int? ?? 40; // Start with 40 seats (5 rows x 8 seats)
            }
            set
            {
                ViewState["TotalSeats"] = value;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Initialize seat data and generate seats
                SeatData = InitializeSeatData();
                TotalSeats = 40;
                GenerateSeats();
                UpdateSummary();
                UpdatePriceDisplays();
            }
        }

        private Dictionary<string, SeatInfo> InitializeSeatData()
        {
            var seatData = new Dictionary<string, SeatInfo>();

            // Mock data for demonstration
            var mockOrders = new Dictionary<string, SeatInfo>
            {
                // Row A (Regular seats)
                {"A2", new SeatInfo { Status = SeatStatus.Reserved, OrderId = "ORD-1001", CustomerName = "Alice Johnson", CustomerPhone = "011-2233445", PaymentMethod = "Credit Card", Price = 15.00m }},
                {"A5", new SeatInfo { Status = SeatStatus.InProgress, OrderId = "ORD-1002", CustomerName = "Bob Smith", CustomerPhone = "012-5566778", PaymentMethod = "Online Banking", Price = 15.00m }},
                
                // Row B (Regular seats)
                {"B3", new SeatInfo { Status = SeatStatus.Reserved, OrderId = "ORD-1004", CustomerName = "Diana Prince", CustomerPhone = "014-1122334", PaymentMethod = "Cash", Price = 15.00m }},
                {"B7", new SeatInfo { Status = SeatStatus.InProgress, OrderId = "ORD-1005", CustomerName = "Edward Cullen", CustomerPhone = "015-4455667", PaymentMethod = "Credit Card", Price = 15.00m }},
                
                // Row C (Regular seats)
                {"C1", new SeatInfo { Status = SeatStatus.Reserved, OrderId = "ORD-1006", CustomerName = "Fiona Green", CustomerPhone = "016-7788990", PaymentMethod = "Online Banking", Price = 15.00m }},
                {"C6", new SeatInfo { Status = SeatStatus.Disabled, Reason = "Maintenance" }},
                
                // Row D (Regular seats)
                {"D2", new SeatInfo { Status = SeatStatus.Reserved, OrderId = "ORD-1008", CustomerName = "Helen Troy", CustomerPhone = "018-5566778", PaymentMethod = "Credit Card", Price = 15.00m }},
                {"D7", new SeatInfo { Status = SeatStatus.InProgress, OrderId = "ORD-1009", CustomerName = "Ian Watson", CustomerPhone = "019-8899001", PaymentMethod = "Online Banking", Price = 15.00m }},
                
                // Row E (Regular seats)
                {"E4", new SeatInfo { Status = SeatStatus.Disabled, Reason = "VIP Reserved" }}
            };

            // Initialize seats A1-E8 (40 seats total)
            string[] rows = { "A", "B", "C", "D", "E", "F", "G" };
            foreach (string row in rows)
            {
                for (int seatNum = 1; seatNum <= SEATS_PER_ROW; seatNum++)
                {
                    string seatId = $"{row}{seatNum}";
                    if (mockOrders.ContainsKey(seatId))
                    {
                        seatData[seatId] = mockOrders[seatId];
                    }
                    else
                    {
                        seatData[seatId] = new SeatInfo { Status = SeatStatus.Available };
                    }
                }
            }

            return seatData;
        }

        private void GenerateSeats()
        {
            phSeatGrid.Controls.Clear();
            string[] allRows = { "A", "B", "C", "D", "E", "F", "G" };
            var seatData = SeatData;

            // Calculate how many rows to show based on total seats
            int rowsToShow = (int)Math.Ceiling((double)TotalSeats / SEATS_PER_ROW);

            for (int rowIndex = 0; rowIndex < Math.Min(rowsToShow, allRows.Length); rowIndex++)
            {
                string rowLetter = allRows[rowIndex];

                // Create row container
                var rowDiv = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                rowDiv.Attributes["class"] = "seat-row";

                // Add row label
                var rowLabelControl = new Label
                {
                    Text = rowLetter,
                    CssClass = "row-label"
                };
                rowDiv.Controls.Add(rowLabelControl);

                // Add seats for this row
                for (int seatNum = 1; seatNum <= SEATS_PER_ROW; seatNum++)
                {
                    // Only show seats up to the total seats count
                    if ((rowIndex * SEATS_PER_ROW) + seatNum > TotalSeats)
                        break;

                    string seatNumber = $"{rowLetter}{seatNum}";
                    var seat = CreateSeatButton(seatNumber, seatData);
                    rowDiv.Controls.Add(seat);

                    // Add aisle space after seat 4
                    if (seatNum == 4)
                    {
                        var aisle = new Label { CssClass = "aisle" };
                        rowDiv.Controls.Add(aisle);
                    }
                }

                phSeatGrid.Controls.Add(rowDiv);
            }

            UpdateSummary();
        }

        private LinkButton CreateSeatButton(string seatNumber, Dictionary<string, SeatInfo> seatData)
        {
            string seatClass = "seat";
            bool isClickable = false;

            if (seatData.ContainsKey(seatNumber))
            {
                var seat = seatData[seatNumber];
                seatClass += " " + GetSeatCssClass(seat.Status);
            }
            else
            {
                // Available seat
                seatClass += " available";
            }

            // Extract seat number from seat ID (e.g., "A1" -> "1")
            string displayNumber = seatNumber.Substring(1);

            LinkButton seatButton = new LinkButton
            {
                Text = displayNumber,
                ID = $"seat_{seatNumber}",
                CssClass = seatClass,
                Enabled = false // Make all seats non-clickable
            };

            return seatButton;
        }

        private string GetSeatCssClass(SeatStatus status)
        {
            switch (status)
            {
                case SeatStatus.Available:
                    return "available";
                case SeatStatus.InProgress:
                    return "selected";
                case SeatStatus.Reserved:
                    return "reserved";
                case SeatStatus.Disabled:
                    return "disabled";
                default:
                    return "available";
            }
        }

        private void UpdateSummary()
        {
            var seatData = SeatData;
            int totalSeats = TotalSeats;
            int available = 0;
            int reserved = 0;
            int inProgress = 0;
            int disabled = 0;

            foreach (var seat in seatData.Values)
            {
                switch (seat.Status)
                {
                    case SeatStatus.Available:
                        available++;
                        break;
                    case SeatStatus.Reserved:
                        reserved++;
                        break;
                    case SeatStatus.InProgress:
                        inProgress++;
                        break;
                    case SeatStatus.Disabled:
                        disabled++;
                        break;
                }
            }

            // Count seats that don't exist in seatData as available
            int seatsInData = seatData.Count;
            if (totalSeats > seatsInData)
            {
                available += (totalSeats - seatsInData);
            }

            lblTotalSeats.Text = totalSeats.ToString();
            lblAvailableSeats.Text = available.ToString();
            lblReservedSeats.Text = reserved.ToString();
            lblInProgressSeats.Text = inProgress.ToString();
            lblDisabledSeats.Text = disabled.ToString();
        }

        private void UpdatePriceDisplays()
        {
            lblRegularPriceDisplay.Text = lblRegularPrice.Text;
        }

        // Price management events
        protected void btnSaveRegular_Click(object sender, EventArgs e)
        {
            decimal newPrice;
            if (decimal.TryParse(txtRegularPrice.Text, out newPrice) && newPrice >= 0)
            {
                lblRegularPrice.Text = newPrice.ToString("F2");
                lblRegularPriceDisplay.Text = newPrice.ToString("F2");

                // Regenerate seats to ensure they stay visible
                GenerateSeats();

                // Register script to maintain UI state
                ScriptManager.RegisterStartupScript(this, GetType(), "UpdatePrice",
                    "document.getElementById('regularPriceEdit').style.display = 'none'; " +
                    "document.getElementById('" + lblRegularPrice.ClientID + "').style.display = 'block'; " +
                    "document.getElementById('regularEditIcon').style.display = 'inline';", true);
            }
        }

        protected void btnCancelRegular_Click(object sender, EventArgs e)
        {
            ClientScript.RegisterStartupScript(this.GetType(), "HideRegularEdit",
                "document.getElementById('regularPriceEdit').style.display = 'none'; " +
                "document.getElementById('" + lblRegularPrice.ClientID + "').style.display = 'block'; " +
                "document.getElementById('regularEditIcon').style.display = 'inline';", true);
        }

        // Add seat functionality
        protected void btnAddSeat_Click(object sender, EventArgs e)
        {
            int availableSlots = MAX_SEATS - TotalSeats;
            lblCurrentSeats.Text = TotalSeats.ToString();
            lblAvailableSlots.Text = availableSlots.ToString();
            txtSeatsToAdd.Text = "";

            if (availableSlots > 0)
            {
                addSeatsModal.Style["display"] = "block";
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "MaxSeatsAlert",
                    "alert('Maximum number of seats (60) already reached.');", true);
            }
        }

        protected void btnConfirmAdd_Click(object sender, EventArgs e)
        {
            int seatsToAdd;
            if (int.TryParse(txtSeatsToAdd.Text, out seatsToAdd) && seatsToAdd > 0)
            {
                int availableSlots = MAX_SEATS - TotalSeats;
                if (seatsToAdd <= availableSlots)
                {
                    var seatData = SeatData;

                    // Calculate current position
                    int currentSeats = TotalSeats;
                    int newTotalSeats = currentSeats + seatsToAdd;

                    // Add seats to the next available positions
                    for (int i = currentSeats; i < newTotalSeats; i++)
                    {
                        int rowIndex = i / SEATS_PER_ROW;
                        int seatIndex = (i % SEATS_PER_ROW) + 1;

                        if (rowIndex < 7) // Only up to 7 rows (A-G)
                        {
                            string seatId = $"{(char)('A' + rowIndex)}{seatIndex}";
                            if (!seatData.ContainsKey(seatId))
                            {
                                seatData[seatId] = new SeatInfo { Status = SeatStatus.Available };
                            }
                        }
                    }

                    TotalSeats = newTotalSeats;
                    SeatData = seatData;
                    GenerateSeats();
                    UpdateSummary();

                    addSeatsModal.Style["display"] = "none";
                }
                else
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "TooManySeatsAlert",
                        $"alert('Cannot add {seatsToAdd} seats. Only {availableSlots} slots available.');", true);
                }
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "InvalidInputAlert",
                    "alert('Please enter a valid number of seats to add.');", true);
            }
        }

        protected void btnCancelAdd_Click(object sender, EventArgs e)
        {
            addSeatsModal.Style["display"] = "none";
        }

        // Edit seat functionality
        protected void btnEditSeat_Click(object sender, EventArgs e)
        {
            if (TotalSeats > 0)
            {
                ddlEditStatus.SelectedIndex = 0;
                txtEditReason.Text = "";
                hdnSelectedSeatToEdit.Value = "";

                // Generate the edit seat grid
                GenerateEditSeatGrid();

                editSeatModal.Style["display"] = "block";
            }
        }

        private void GenerateEditSeatGrid()
        {
            phEditSeatGrid.Controls.Clear();
            string[] allRows = { "A", "B", "C", "D", "E", "F", "G" };
            var seatData = SeatData;

            // Calculate how many rows to show based on total seats
            int rowsToShow = (int)Math.Ceiling((double)TotalSeats / SEATS_PER_ROW);

            for (int rowIndex = 0; rowIndex < Math.Min(rowsToShow, allRows.Length); rowIndex++)
            {
                string rowLetter = allRows[rowIndex];

                // Create row container
                var rowDiv = new System.Web.UI.HtmlControls.HtmlGenericControl("div");
                rowDiv.Attributes["class"] = "seat-row";

                // Add row label
                var rowLabelControl = new Label
                {
                    Text = rowLetter,
                    CssClass = "row-label"
                };
                rowDiv.Controls.Add(rowLabelControl);

                // Add seats for this row
                for (int seatNum = 1; seatNum <= SEATS_PER_ROW; seatNum++)
                {
                    // Only show seats up to the total seats count
                    if ((rowIndex * SEATS_PER_ROW) + seatNum > TotalSeats)
                        break;

                    string seatNumber = $"{rowLetter}{seatNum}";
                    var seat = CreateEditSeatButton(seatNumber, seatData);
                    rowDiv.Controls.Add(seat);

                    // Add aisle space after seat 4
                    if (seatNum == 4)
                    {
                        var aisle = new Label { CssClass = "aisle" };
                        rowDiv.Controls.Add(aisle);
                    }
                }

                phEditSeatGrid.Controls.Add(rowDiv);
            }
        }

        private LinkButton CreateEditSeatButton(string seatNumber, Dictionary<string, SeatInfo> seatData)
        {
            string seatClass = "edit-seat-btn";
            bool isClickable = true;

            if (seatData.ContainsKey(seatNumber))
            {
                var seat = seatData[seatNumber];
                switch (seat.Status)
                {
                    case SeatStatus.Reserved:
                        seatClass += " reserved";
                        isClickable = false;
                        break;
                    case SeatStatus.InProgress:
                        seatClass += " selected";
                        isClickable = false;
                        break;
                    case SeatStatus.Disabled:
                        seatClass += " disabled";
                        isClickable = true;
                        break;
                    default:
                        seatClass += " available";
                        isClickable = true;
                        break;
                }
            }

            LinkButton seatButton = new LinkButton
            {
                Text = seatNumber.Substring(1),
                ID = $"editSeat_{seatNumber}",
                CssClass = seatClass,
                Enabled = isClickable
            };

            if (isClickable)
            {
                seatButton.OnClientClick = $"selectSeatForEdit('{seatNumber}', this); return false;";
            }

            return seatButton;
        }

        protected void btnConfirmEdit_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(hdnSelectedSeatToEdit.Value))
            {
                var seatData = SeatData;
                if (!seatData.ContainsKey(hdnSelectedSeatToEdit.Value))
                {
                    seatData[hdnSelectedSeatToEdit.Value] = new SeatInfo();
                }

                string reason = txtEditReason.Text.Trim();
                SeatStatus newStatus = (SeatStatus)Enum.Parse(typeof(SeatStatus), ddlEditStatus.SelectedValue);

                seatData[hdnSelectedSeatToEdit.Value].Status = newStatus;

                if (!string.IsNullOrWhiteSpace(reason))
                {
                    seatData[hdnSelectedSeatToEdit.Value].Reason = reason;
                }
                else if (newStatus != SeatStatus.Disabled)
                {
                    seatData[hdnSelectedSeatToEdit.Value].Reason = null;
                }

                SeatData = seatData;
                GenerateSeats();
                UpdateSummary();

                ScriptManager.RegisterStartupScript(this, GetType(), "EditSuccessAlert",
                    $"alert('Seat {hdnSelectedSeatToEdit.Value} has been updated successfully.');", true);
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "NoSeatSelectedAlert",
                    "alert('Please select a seat to edit.');", true);
                return;
            }

            editSeatModal.Style["display"] = "none";
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            editSeatModal.Style["display"] = "none";
        }

        // Delete seat functionality
        protected void btnDeleteSeat_Click(object sender, EventArgs e)
        {
            if (TotalSeats > 0)
            {
                txtSeatsToDelete.Text = "";
                ddlDeleteReason.SelectedIndex = 0;
                txtOtherReason.Text = "";
                lblCurrentSeatsCount.Text = TotalSeats.ToString();

                deleteSeatsModal.Style["display"] = "block";
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "NoSeatsAlert",
                    "alert('No seats available to delete.');", true);
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            int seatsToDelete;
            if (int.TryParse(txtSeatsToDelete.Text, out seatsToDelete) && seatsToDelete > 0)
            {
                if (seatsToDelete <= TotalSeats)
                {
                    var seatData = SeatData;
                    string[] allRows = { "A", "B", "C", "D", "E", "F", "G" };

                    string reason = ddlDeleteReason.SelectedValue;
                    if (reason == "Other" && !string.IsNullOrWhiteSpace(txtOtherReason.Text))
                    {
                        reason = txtOtherReason.Text.Trim();
                    }

                    // Delete seats from the end (last seats first)
                    int seatsDeleted = 0;
                    for (int i = TotalSeats - 1; i >= 0 && seatsDeleted < seatsToDelete; i--)
                    {
                        int rowIndex = i / SEATS_PER_ROW;
                        int seatIndex = (i % SEATS_PER_ROW) + 1;

                        if (rowIndex < allRows.Length)
                        {
                            string seatId = $"{allRows[rowIndex]}{seatIndex}";

                            // Remove seat from data if it exists
                            if (seatData.ContainsKey(seatId))
                            {
                                seatData.Remove(seatId);
                            }
                            seatsDeleted++;
                        }
                    }

                    TotalSeats -= seatsDeleted;
                    SeatData = seatData;
                    GenerateSeats();
                    UpdateSummary();

                    deleteSeatsModal.Style["display"] = "none";

                    ScriptManager.RegisterStartupScript(this, GetType(), "DeleteSuccessAlert",
                        $"alert('{seatsDeleted} seats have been deleted successfully.');", true);
                }
                else
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "TooManyDeleteAlert",
                        $"alert('Cannot delete {seatsToDelete} seats. Only {TotalSeats} seats available.');", true);
                }
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "InvalidDeleteInputAlert",
                    "alert('Please enter a valid number of seats to delete.');", true);
            }
        }

        protected void btnCancelDelete_Click(object sender, EventArgs e)
        {
            deleteSeatsModal.Style["display"] = "none";
        }
    }

    // Helper classes
    [Serializable]
    public class SeatInfo
    {
        public SeatStatus Status { get; set; } = SeatStatus.Available;
        public string OrderId { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string PaymentMethod { get; set; }
        public decimal Price { get; set; }
        public string Reason { get; set; } // For disabled seats
    }

    [Serializable]
    public enum SeatStatus
    {
        Available,   // White - can be selected by customers
        InProgress,  // Red - customer selected but payment not completed
        Reserved,    // Grey - payment completed, seat reserved
        Disabled     // Black - disabled for maintenance
    }
}
<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="SeatManagement.aspx.cs" Inherits="MovieTicketingSystem.SeatManagement" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    Seat Management
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <div class="show-management-container">
    <div class="page-title-container">
        <h1 class="page-title">Seat Management</h1>
    </div>
    
    <!-- Location Header -->
    <div class="location-header">
        <h3><i class="fas fa-map-marker-alt"></i> Setapak Central Cinema</h3>
    </div>
    
    <!-- Show Details -->
    <div class="show-details-card">
        <div class="show-header">
        </div>
        
        <div class="show-content">
            <div class="show-poster">
                <img src="/Image/movie1.jpg" alt="Movie Poster">
            </div>
            
            <div class="show-info">
                <h3 class="movie-title">Avengers: Endgame</h3>
                <div class="show-meta">
                    <span>Hall 1</span>
                    <span>02:00 PM (18 Feb 2025)</span>
                </div>
                <div class="movie-tags">
                    <span class="tag">Action</span>
                    <span class="tag">English</span>
                    <span class="tag">PG-13</span>
                    <span class="tag">181 min</span>
                </div>
                <div class="movie-rating">
                    <div class="stars">
                        <i class="fas fa-star"></i>
                        <i class="fas fa-star"></i>
                        <i class="fas fa-star"></i>
                        <i class="fas fa-star"></i>
                        <i class="fas fa-star-half-alt"></i>
                    </div>
                    <span>4.5/5</span>
                </div>
                <div class="movie-description">After the devastating events of Avengers: Infinity War, the universe is in ruins. With the help of remaining allies, the Avengers assemble once more in order to reverse Thanos' actions and restore balance to the universe.</div>
            </div>
        </div>
    </div>
    
    <!-- Seat Management -->
    <div class="seat-management">
        <div class="seat-container">
            <!-- Screen -->
            <div class="screen">SCREEN</div>
            
            <!-- Seat Price Controls -->
            <div class="price-control-container">
                <div class="seat-price-controls">
                    <div class="price-control">
                        <label> Seat Price (RM):</label>
                        <div class="price-input">
                            <asp:Label ID="lblRegularPrice" runat="server" Text="15.00" CssClass="price-display"></asp:Label>
                            <i class="fas fa-edit edit-price-icon" id="regularEditIcon" onclick="editPrice('regular')"></i>
                        </div>
                        <div class="price-edit" id="regularPriceEdit" style="display:none;">
                            <asp:TextBox ID="txtRegularPrice" runat="server" Text="15.00" CssClass="price-input-box" TextMode="Number" step="0.01"></asp:TextBox>
                            <asp:Button ID="btnSaveRegular" runat="server" Text="Save" CssClass="save-price-btn" OnClientClick="saveRegularPrice(); return false;" OnClick="btnSaveRegular_Click" />
                            <asp:Button ID="btnCancelRegular" runat="server" Text="Cancel" CssClass="cancel-price-btn" OnClientClick="cancelRegularEdit(); return false;" />
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Seats Grid -->
            <div class="seats-grid">
                <asp:PlaceHolder ID="phSeatGrid" runat="server"></asp:PlaceHolder>
            </div>
            
            <!-- Seat Controls -->
            <div class="seat-controls">
                <asp:Button ID="btnAddSeat" runat="server" Text="Add Seats" CssClass="control-btn add-btn" OnClick="btnAddSeat_Click" />
                <asp:Button ID="btnEditSeat" runat="server" Text="Edit Seat" CssClass="control-btn edit-btn" OnClick="btnEditSeat_Click" />
                <asp:Button ID="btnDeleteSeat" runat="server" Text="Delete Seats" CssClass="control-btn delete-btn" OnClick="btnDeleteSeat_Click" />
            </div>
            
            <!-- Seat Statistics -->
            <div class="seat-statistics-container">
                <div class="seat-statistics">
                    <div class="stat-item">
                        <span class="stat-label">Total Seats:</span>
                        <asp:Label ID="lblTotalSeats" runat="server" CssClass="stat-value" Text="40"></asp:Label>
                    </div>
                    <div class="stat-item">
                        <span class="stat-label">Available:</span>
                        <asp:Label ID="lblAvailableSeats" runat="server" CssClass="stat-value" Text="0"></asp:Label>
                    </div>
                    <div class="stat-item">
                        <span class="stat-label">Reserved:</span>
                        <asp:Label ID="lblReservedSeats" runat="server" CssClass="stat-value" Text="0"></asp:Label>
                    </div>
                    <div class="stat-item">
                        <span class="stat-label">In Progress:</span>
                        <asp:Label ID="lblInProgressSeats" runat="server" CssClass="stat-value" Text="0"></asp:Label>
                    </div>
                    <div class="stat-item">
                        <span class="stat-label">Disabled:</span>
                        <asp:Label ID="lblDisabledSeats" runat="server" CssClass="stat-value" Text="0"></asp:Label>
                    </div>
                </div>
            </div>
            <br />

            
            <!-- Legend -->
            <div class="seat-legend">
                <div class="legend-section">
                    <h4>Seat Status</h4>
                    <div class="legend-items-horizontal">
                        <div class="legend-item">
                            <div class="seat-sample available-regular"></div>
                            <span>Available - RM <asp:Label ID="lblRegularPriceDisplay" runat="server" Text="15.00"></asp:Label></span>
                        </div>
                        <div class="legend-item">
                            <div class="seat-sample reserved"></div>
                            <span>Reserved</span>
                        </div>
                        <div class="legend-item">
                            <div class="seat-sample selected"></div>
                            <span>In Progress</span>
                        </div>
                        <div class="legend-item">
                            <div class="seat-sample disabled"></div>
                            <span>Disabled</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Back Button -->
            <div class="back-button-container">
                <asp:Button ID="btnBack" runat="server" Text="Back" CssClass="back-button" PostBackUrl="~/MovieManagement.aspx" />
            </div>

        </div>
    </div>
</div>

<!-- Add Seats Modal -->
<div id="addSeatsModal" class="modal" runat="server">
    <div class="modal-content">
        <div class="modal-header">
            <h4>Add New Seats</h4>
            <span class="close-modal" onclick="closeAddModal()">&times;</span>
        </div>
        <div class="modal-body">
            <p>Maximum 40 seats allowed. Current seats: <asp:Label ID="lblCurrentSeats" runat="server"></asp:Label></p>
            <p>Available slots: <asp:Label ID="lblAvailableSlots" runat="server"></asp:Label></p>
            <div class="form-group">
                <label for="txtSeatsToAdd">Number of seats to add:</label>
                <asp:TextBox ID="txtSeatsToAdd" runat="server" CssClass="form-control" TextMode="Number" min="1"></asp:TextBox>
            </div>
        </div>
        <div class="modal-footer">
            <asp:Button ID="btnConfirmAdd" runat="server" Text="Add Seats" CssClass="modal-btn confirm-add-btn" OnClick="btnConfirmAdd_Click" />
            <asp:Button ID="btnCancelAdd" runat="server" Text="Cancel" CssClass="modal-btn close-btn" OnClientClick="closeAddModal(); return false;" />
        </div>
    </div>
</div>

<!-- Edit Seat Modal -->
<div id="editSeatModal" class="modal" runat="server">
    <div class="modal-content large">
        <div class="modal-header">
            <h4>Edit Seat Status</h4>
            <span class="close-modal" onclick="closeEditModal()">&times;</span>
        </div>
        <div class="modal-body">
            <div class="edit-seat-selection">
                <h5>Select Seat to Edit:</h5>
                <div class="edit-seats-grid">
                    <asp:PlaceHolder ID="phEditSeatGrid" runat="server"></asp:PlaceHolder>
                </div>
            </div>
            
            <div id="editSeatControls" style="display:none;">
                <div class="form-group">
                    <label for="ddlEditStatus">Change Status To:</label>
                    <asp:DropDownList ID="ddlEditStatus" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Available">Available</asp:ListItem>
                        <asp:ListItem Value="Disabled">Disabled</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <label for="txtEditReason">Reason (optional):</label>
                    <asp:TextBox ID="txtEditReason" runat="server" CssClass="form-control" placeholder="Enter reason"></asp:TextBox>
                </div>
            </div>
            <asp:HiddenField ID="hdnSelectedSeatToEdit" runat="server" />
        </div>
        <div class="modal-footer">
            <asp:Button ID="btnConfirmEdit" runat="server" Text="Save Changes" CssClass="modal-btn confirm-edit-btn" OnClick="btnConfirmEdit_Click" style="display:none;" />
            <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CssClass="modal-btn close-btn" OnClientClick="closeEditModal(); return false;" />
        </div>
    </div>
</div>

<!-- Delete Seats Modal -->
<div id="deleteSeatsModal" class="modal" runat="server">
    <div class="modal-content">
        <div class="modal-header">
            <h4>Delete Seats</h4>
            <span class="close-modal" onclick="closeDeleteModal()">&times;</span>
        </div>
        <div class="modal-body">
            <p>Current seats: <asp:Label ID="lblCurrentSeatsCount" runat="server"></asp:Label></p>
            <div class="form-group">
                <label for="txtSeatsToDelete">Number of seats to delete:</label>
                <asp:TextBox ID="txtSeatsToDelete" runat="server" CssClass="form-control" TextMode="Number" min="1"></asp:TextBox>
            </div>
            <div class="form-group">
                <label for="ddlDeleteReason">Reason for deletion:</label>
                <asp:DropDownList ID="ddlDeleteReason" runat="server" CssClass="form-control">
                    <asp:ListItem Value="Maintenance">Maintenance</asp:ListItem>
                    <asp:ListItem Value="Damaged">Damaged</asp:ListItem>
                    <asp:ListItem Value="Renovation">Renovation</asp:ListItem>
                    <asp:ListItem Value="Other">Other</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="form-group">
                <label for="txtOtherReason">Other reason (if selected above):</label>
                <asp:TextBox ID="txtOtherReason" runat="server" CssClass="form-control" placeholder="Enter other reason"></asp:TextBox>
            </div>
        </div>
        <div class="modal-footer">
            <asp:Button ID="btnConfirmDelete" runat="server" Text="Delete Seats" CssClass="modal-btn confirm-delete-btn" OnClick="btnConfirmDelete_Click" />
            <asp:Button ID="btnCancelDelete" runat="server" Text="Cancel" CssClass="modal-btn close-btn" OnClientClick="closeDeleteModal(); return false;" />
        </div>
    </div>
</div>

<script>
    function editPrice(type) {
        if (type === 'regular') {
            document.getElementById('regularEditIcon').style.display = 'none';
            document.getElementById('regularPriceEdit').style.display = 'flex';
            document.getElementById('<%= lblRegularPrice.ClientID %>').style.display = 'none';
        }
    }

    function saveRegularPrice() {
        var newPrice = document.getElementById('<%= txtRegularPrice.ClientID %>').value;
    if (newPrice && parseFloat(newPrice) >= 0) {
        // Update displays immediately
        document.getElementById('<%= lblRegularPrice.ClientID %>').innerText = parseFloat(newPrice).toFixed(2);
        document.getElementById('<%= lblRegularPriceDisplay.ClientID %>').innerText = parseFloat(newPrice).toFixed(2);

        // Show original display and hide edit
        document.getElementById('<%= lblRegularPrice.ClientID %>').style.display = 'block';
        document.getElementById('regularPriceEdit').style.display = 'none';
        document.getElementById('regularEditIcon').style.display = 'inline';

        // Trigger server-side update via AJAX
        __doPostBack('<%= btnSaveRegular.UniqueID %>', '');
        return false; // Prevent full postback
    }
    return false;
}        

    function cancelRegularEdit() {
        document.getElementById('<%= lblRegularPrice.ClientID %>').style.display = 'block';
        document.getElementById('regularPriceEdit').style.display = 'none';
        document.getElementById('regularEditIcon').style.display = 'inline';
        return false;
    }

    function closeAddModal() {
        document.getElementById('<%= addSeatsModal.ClientID %>').style.display = 'none';
    }

    function closeEditModal() {
        document.getElementById('<%= editSeatModal.ClientID %>').style.display = 'none';
        // Reset edit controls
        document.getElementById('editSeatControls').style.display = 'none';
        document.getElementById('<%= btnConfirmEdit.ClientID %>').style.display = 'none';
        document.getElementById('<%= hdnSelectedSeatToEdit.ClientID %>').value = '';
        // Remove selection highlight
        var buttons = document.querySelectorAll('.edit-seat-btn');
        buttons.forEach(function (btn) {
            btn.style.backgroundColor = '';
            btn.style.color = '';
        });
    }

    function closeDeleteModal() {
        document.getElementById('<%= deleteSeatsModal.ClientID %>').style.display = 'none';
    }

    function selectSeatForEdit(seatId, button) {
        document.getElementById('<%= hdnSelectedSeatToEdit.ClientID %>').value = seatId;
        // Highlight selected seat
        var buttons = document.querySelectorAll('.edit-seat-btn');
        buttons.forEach(function (btn) {
            btn.style.backgroundColor = '';
            btn.style.color = '';
        });
        button.style.backgroundColor = '#e53e3e';
        button.style.color = 'white';

        // Show edit controls
        document.getElementById('editSeatControls').style.display = 'block';
        document.getElementById('<%= btnConfirmEdit.ClientID %>').style.display = 'inline-block';
    }

    // Close modal when clicking outside
    window.onclick = function (event) {
        var addModal = document.getElementById('<%= addSeatsModal.ClientID %>');
        var editModal = document.getElementById('<%= editSeatModal.ClientID %>');
        var deleteModal = document.getElementById('<%= deleteSeatsModal.ClientID %>');

        if (event.target == addModal) {
            closeAddModal();
        } else if (event.target == editModal) {
            closeEditModal();
        } else if (event.target == deleteModal) {
            closeDeleteModal();
        }
    }
</script>

<style>
    /* Show Management Styles */
    .show-management-container {
        padding: 20px;
        height: calc(100vh - 100px);
        overflow-y: auto;
    }

    .show-management-container::-webkit-scrollbar {
        width: 8px;
    }

    .show-management-container::-webkit-scrollbar-track {
        background: rgba(255, 255, 255, 0.05);
        border-radius: 10px;
    }

    .show-management-container::-webkit-scrollbar-thumb {
        background: var(--primary-gradient);
        border-radius: 10px;
    }
    
    /* Page Title */
    .page-title-container {
        margin-bottom: 20px;
    }
    
    .page-title {
        margin: 0;
    }
    
    /* Location Header */
    .location-header {
        background-color: var(--card-bg, #2d3748);
        border-radius: var(--border-radius);
        padding: 15px 20px;
        margin-bottom: 20px;
        border: 1px solid var(--border-color, #4a5568);
        color: white;
    }
    
    .location-header h3 {
        margin: 0;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    
    .location-header i {
        color: var(--primary-red, #e53e3e);
    }
    
    /* Show Details Card */
    .show-details-card {
        background-color: var(--card-bg, #2d3748);
        border-radius: var(--border-radius);
        padding: 20px;
        margin-bottom: 20px;
        border: 1px solid var(--border-color, #4a5568);
        color: white;
    }
    
    .show-header {
        margin-bottom: 20px;
    }
    
    .show-header h2 {
        margin: 0 0 5px 0;
        color: white;
        font-size: 24px;
    }
    
    .show-meta {
        display: flex;
        gap: 15px;
        color: #a0aec0;
        font-size: 14px;
        margin-bottom: 15px;
    }
    
    .show-content {
        display: flex;
        gap: 20px;
    }
    
    .show-poster {
        flex: 0 0 200px;
    }
    
    .show-poster img {
        width: 100%;
        border-radius: var(--border-radius);
    }
    
    .show-info {
        flex: 1;
    }
    
    .movie-title {
        margin: 0 0 6px 0;
        color: white;
        font-size: 22px;
    }
    
    .movie-tags {
        display: flex;
        gap: 10px;
        margin-bottom: 15px;
        flex-wrap: wrap;
    }
    
    .movie-tags .tag {
        padding: 5px 10px;
        border-radius: var(--border-radius);
        font-size: 14px;
        background-color: rgba(255, 255, 255, 0.1);
    }
    
    .movie-description {
        color: #a0aec0;
        line-height: 1.6;
        margin-bottom: 15px;
    }
    
    .movie-rating {
        display: flex;
        align-items: center;
        gap: 10px;
    }
    
    .movie-rating .stars {
        color: #ffc107;
    }
    
    /* Seat Management */
    .seat-management {
        display: flex;
        gap: 30px;
    }
    
    .seat-container {
        flex: 1;
        background-color: var(--card-bg, #2d3748);
        border-radius: var(--border-radius);
        padding: 20px;
        border: 1px solid var(--border-color, #4a5568);
        color: white;
    }
    
    .screen {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        text-align: center;
        padding: 10px;
        margin-bottom: 30px;
        border-radius: var(--border-radius);
        font-weight: bold;
        letter-spacing: 2px;
    }
    
    /* Price Control Container */
    .price-control-container {
        display: flex;
        justify-content: center;
        margin-bottom: 30px;
    }
    
    .seat-price-controls {
        background-color: rgba(255, 255, 255, 0.05);
        border-radius: var(--border-radius);
        padding: 20px;
        display: inline-block;
    }
    
    /* Enhanced Seats Grid */
    .seats-grid {
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 4px;
        margin-bottom: 30px;
        padding: 20px;
        background-color: var(--card-bg, #2d3748);
        border-radius: var(--border-radius);
    }
    
    .seat-row {
        display: flex;
        align-items: center;
        gap: 2px;
        margin-bottom: 4px;
    }
    
    .row-label {
        font-weight: bold;
        color: white;
        font-size: 16px;
        width: 40px;
        text-align: center;
        margin-right: 10px;
    }
    
    .seat {
        width: 70px;
        height: 60px;
        border-radius: var(--border-radius);
        transition: all 0.2s ease;
        border: 2px solid transparent;
        font-size: 16px;
        font-weight: bold;
        text-decoration: none;
        display: flex;
        align-items: center;
        justify-content: center;
        margin: 1px;
        position: relative;
        cursor: default !important;
        pointer-events: none;
    }
    
    /* Regular Seats */
    .seat.available {
        background-color: #ffffff;
        color: #000000;
        border-color: #e2e8f0;
    }
    
    .seat.selected {
        background-color: #e53e3e;
        color: white;
        border-color: #c53030;
    }
    
    .seat.reserved {
        background-color: #718096;
        color: white;
        border-color: #4a5568;
    }
    
    .seat.disabled {
        background-color: #1a202c;
        color: #4a5568;
        border-color: #2d3748;
    }
    
    .aisle {
        width: 40px;
    }
    
    /* Enhanced Price Controls */
    .price-control {
        display: flex;
        flex-direction: column;
        min-width: 200px;
    }
    
    .price-control label {
        font-size: 14px;
        color: #a0aec0;
        margin-bottom: 10px;
        font-weight: 500;
    }
    
    .price-input {
        display: flex;
        align-items: center;
        gap: 15px;
    }
    
    .price-display {
        font-weight: bold;
        font-size: 18px;
        min-width: 60px;
        color: white;
    }
    
    .edit-price-icon {
        color: #4299e1;
        cursor: pointer;
        font-size: 16px;
        transition: all 0.2s ease;
    }
    
    .edit-price-icon:hover {
        color: #3182ce;
        transform: scale(1.1);
    }
    
    .price-edit {
        display: none;
        align-items: center;
        gap: 10px;
        margin-top: 10px;
    }
    
    .price-input-box {
        width: 100px;
        padding: 8px 12px;
        background-color: #1a202c;
        border: 1px solid #4a5568;
        border-radius: var(--border-radius);
        color: white;
        font-size: 14px;
    }
    
    .save-price-btn, .cancel-price-btn {
        padding: 8px 15px;
        border: 1px solid #4a5568;
        border-radius: var(--border-radius);
        cursor: pointer;
        font-size: 12px;
        font-weight: 500;
        transition: all 0.2s ease;
    }
    
    .save-price-btn {
        background-color: #48bb78;
        color: white;
        border-color: #38a169;
    }
    
    .save-price-btn:hover {
        background-color: #38a169;
    }
    
    .cancel-price-btn {
        background-color: #e53e3e;
        color: white;
        border-color: #c53030;
    }
    
    .cancel-price-btn:hover {
        background-color: #c53030;
    }
    
    /* Seat Controls */
    .seat-controls {
        display: flex;
        gap: 15px;
        justify-content: center;
        margin-bottom: 30px;
    }
    
    .control-btn {
        padding: 12px 25px;
        border-radius: var(--border-radius);
        border: none;
        cursor: pointer;
        font-weight: bold;
        font-size: 14px;
        transition: all 0.2s ease;
    }
    
    .add-btn {
        background-color: #48bb78;
        color: white;
    }
    
    .add-btn:hover {
        background-color: #38a169;
        transform: translateY(-1px);
    }
    
    .edit-btn {
        background-color: #4299e1;
        color: white;
    }
    
    .edit-btn:hover {
        background-color: #3182ce;
        transform: translateY(-1px);
    }
    
    .delete-btn {
        background-color: #e53e3e;
        color: white;
    }
    
    .delete-btn:hover {
        background-color: #c53030;
        transform: translateY(-1px);
    }
    
    /* Enhanced Seat Statistics */
    .seat-statistics-container {
        display: flex;
        justify-content: center;
        margin-bottom: 1px;
    }
    
    .seat-statistics {
        display: inline-flex;
        flex-wrap: wrap;
        gap: 15px;
        justify-content: center;
    }
    
    .stat-item {
        display: flex;
        flex-direction: column;
        align-items: center;
        padding: 15px 20px;
        background-color: rgba(255, 255, 255, 0.05);
        border-radius: var(--border-radius);
        min-width: 120px;
        border: 1px solid rgba(255, 255, 255, 0.1);
    }
    
    .stat-label {
        font-size: 12px;
        color: #a0aec0;
        margin-bottom: 8px;
        text-align: center;
    }
    
    .stat-value {
        font-weight: bold;
        font-size: 20px;
        color: white;
    }
    
    /* Back Button Container */
    .back-button-container {
        display: flex;
        justify-content: center;
        margin-bottom: 20px;
        padding-top:30px;
    }
    
    .back-button {
        background-color: #e53e3e;
        color: white;
        border: none;
        padding: 12px 25px;
        border-radius: var(--border-radius);
        cursor: pointer;
        font-weight: bold;
        font-size: 14px;
        transition: all 0.2s ease;
    }
    
    .back-button:hover {
        background-color: #c53030;
        transform: translateY(-1px);
    }

    .seat-legend {
        display: flex;
        gap: 30px;
        justify-content: center;
        flex-wrap: wrap;
    }
    
    /* Seat status section    */
    .legend-section {
        background-color: rgba(255, 255, 255, 0.05);
        padding: 20px;
        border-radius: var(--border-radius);
        border: 1px solid rgba(255, 255, 255, 0.1);
    }
    
    .legend-section h4 {
        margin: 0 0 15px 0;
        color: white;
        font-size: 16px;
        text-align: center;
    }
    
    .legend-items-horizontal {
        display: flex;
        flex-wrap: wrap;
        gap: 20px;
        justify-content: center;
    }
    
    .legend-item {
        display: flex;
        align-items: center;
        gap: 10px;
        font-size: 14px;
        color: #a0aec0;
    }
    
    .seat-sample {
        width: 50px;
        height: 45px;
        border-radius: var(--border-radius);
        border: 2px solid transparent;
    }
    
    /* Regular seat samples */
    .seat-sample.available-regular {
        background-color: #ffffff;
        border-color: #e2e8f0;
    }
    
    .seat-sample.reserved {
        background-color: #718096;
        border-color: #4a5568;
    }
    
    .seat-sample.selected {
        background-color: #e53e3e;
        border-color: #c53030;
    }
    
    .seat-sample.disabled {
        background-color: #1a202c;
        border-color: #2d3748;
    }
    
    /* Modal Styles */
    .modal {
        display: none;
        position: fixed;
        z-index: 1000;
        left: 0;
        top: 0;
        width: 100%;
        height: 100%;
        background-color: rgba(0, 0, 0, 0.7);
    }
    
    .modal-content {
        background-color: var(--card-bg, #2d3748);
        margin: 5% auto;
        border-radius: var(--border-radius);
        width: 50%;
        max-width: 600px;
        border: 1px solid var(--border-color, #4a5568);
        overflow: hidden;
        max-height: 90vh;
        overflow-y: auto;
        color: white;
    }
    
    .modal-content.large {
        width: 70%;
        max-width: 800px;
    }
    
    .modal-header {
        padding: 15px 20px;
        background-color: rgba(255, 255, 255, 0.05);
        border-bottom: 1px solid #4a5568;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }
    
    .modal-header h4 {
        margin: 0;
        color: white;
    }
    
    .close-modal {
        color: #a0aec0;
        font-size: 24px;
        font-weight: bold;
        cursor: pointer;
        transition: all 0.3s ease;
    }
    
    .close-modal:hover {
        color: white;
    }
    
    .modal-body {
        padding: 20px;
    }
    
    .modal-body p {
        color: #a0aec0;
        margin-bottom: 15px;
    }
    
    .form-group {
        margin-bottom: 15px;
    }
    
    .form-group label {
        display: block;
        margin-bottom: 5px;
        color: #a0aec0;
    }
    
    .form-control {
        width: 100%;
        padding: 8px 12px;
        background-color: #1a202c;
        border: 1px solid #4a5568;
        border-radius: var(--border-radius);
        color: white;
        box-sizing: border-box;
    }
    
    .modal-footer {
        padding: 15px 20px;
        background-color: rgba(255, 255, 255, 0.05);
        border-top: 1px solid #4a5568;
        display: flex;
        justify-content: flex-end;
        gap: 10px;
    }
    
    .modal-btn {
        padding: 8px 20px;
        border-radius: var(--border-radius);
        border: none;
        cursor: pointer;
        font-weight: 500;
    }
    
    .modal-btn.confirm-add-btn {
        background: #48bb78;
        color: white;
    }
    
    .modal-btn.confirm-edit-btn {
        background: #4299e1;
        color: white;
    }
    
    .modal-btn.confirm-delete-btn {
        background: #e53e3e;
        color: white;
    }
    
    .modal-btn.close-btn {
        background: #4a5568;
        color: white;
        border: 1px solid #4a5568;
    }
    
    /* Edit seats grid */
    .edit-seat-selection {
        margin: 20px 0;
    }
    
    .edit-seats-grid {
        margin-top: 15px;
    }
    
    .edit-seat-btn {
        width: 70px;
        height: 60px;
        border-radius: var(--border-radius);
        border: 2px solid #e2e8f0;
        font-size: 16px;
        font-weight: bold;
        display: flex;
        align-items: center;
        justify-content: center;
        margin: 2px;
        cursor: pointer;
        transition: all 0.2s ease;
        background-color: #ffffff;
        color: #000000;
        text-decoration: none !important;
    }

        .edit-seat-btn:hover {
            background-color: #f7fafc;
            transform: scale(1.05);
            border-color: #4299e1;
        }

        /* Edit seats grid styles */
        .edit-seat-btn.disabled {
            background-color: #4a5568; /* Dark grey for disabled seats */
            color: white;
            border-color: #4a5568;
            cursor: pointer;
        }

        .edit-seat-btn.reserved {
            background-color: #a0aec0; /* Light grey for reserved */
            color: white;
            border-color: #a0aec0;
            cursor: not-allowed;
        }

        .edit-seat-btn.selected {
            background-color:  #a0aec0; /* in-progress */
            color: white;
            border-color: #4a5568;
            cursor: not-allowed;
        }

        .edit-seat-btn:hover {
            transform: scale(1.05);
        }

        .edit-seat-btn.disabled:hover {
            background-color: #5a6474;
            border-color: #5a6474;
        }
    
    @media (max-width: 1200px) {
        .seat-management {
            flex-direction: column;
        }
        
        .seat-legend {
            flex-direction: column;
            align-items: center;
        }
    }
    
    @media (max-width: 768px) {
        .show-content {
            flex-direction: column;
        }
        
        .show-poster {
            margin-bottom: 20px;
        }
        
        .seat {
            width: 60px;
            height: 50px;
            font-size: 14px;
        }
        
        .seat-price-controls {
            flex-direction: column;
            gap: 15px;
        }
        
        .modal-content {
            width: 90%;
        }
        
        .modal-content.large {
            width: 95%;
        }
        
        .seat-controls {
            flex-wrap: wrap;
        }
        
        .control-btn {
            flex: 1;
            min-width: 120px;
        }
    }
</style>
</asp:Content>

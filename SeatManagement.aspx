<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="SeatManagement.aspx.cs" Inherits="MovieTicketingSystem.SeatManagement" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    Seat Management
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">

    <div class="seat-management-container">
        <!-- Page Header -->
        <div class="page-header">
            <div class="header-left">
                <h1 class="page-title">Seat Management</h1>
            </div>
        </div>

        <!-- Smart Filter Panel -->
        <div class="smart-filter-panel">
            <div class="filter-header">
                <i class="fas fa-filter"></i>
                <span>Apply Filters</span>
            </div>
            
            <div class="filter-grid">
                <div class="filter-item">
                    <label for="ddlCinema">
                        <i class="fas fa-building"></i>
                        Cinema Location
                    </label>
                    <asp:DropDownList ID="ddlCinema" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlCinema_SelectedIndexChanged">
                    </asp:DropDownList>
                </div>

                <div class="filter-item">
                    <label for="txtDate">
                        <i class="fas fa-calendar-alt"></i>
                        Select Date
                    </label>
                    <asp:TextBox ID="txtDate" runat="server" CssClass="form-control date-input" TextMode="Date" AutoPostBack="true" OnTextChanged="txtDate_TextChanged"></asp:TextBox>
                </div>

                <div class="filter-item">
                    <label for="ddlShowtime">
                        <i class="fas fa-film"></i>
                        Movie Showtime
                    </label>
                    <asp:DropDownList ID="ddlShowtime" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlShowtime_SelectedIndexChanged">
                    </asp:DropDownList>
                </div>
            </div>

            <!-- No Showtimes Message -->
            <asp:Panel ID="pnlNoShowtimes" runat="server" Visible="false" CssClass="no-showtimes-message">
                <div class="no-showtimes-content">
                    <i class="fas fa-calendar-times"></i>
                    <h4>No Movies Assigned</h4>
                    <p>There are currently no movies scheduled for this date. Please assign movies first or select a different date.</p>
                </div>
            </asp:Panel>
        </div>

        <!-- Context Banner -->
        <asp:Panel ID="pnlContextBanner" runat="server" Visible="false">
            <div id="contextBanner" class="context-banner" runat="server">
                <div class="context-icon">
                    <i id="contextIcon" runat="server" class="fas fa-clock"></i>
                </div>
                <div class="context-info">
                    <div class="context-title">
                        <asp:Label ID="lblContextTitle" runat="server" Text=""></asp:Label>
                    </div>
                    <div class="context-subtitle">
                        <asp:Label ID="lblContextSubtitle" runat="server" Text=""></asp:Label>
                    </div>
                </div>
                <asp:Panel ID="pnlContextActions" runat="server" CssClass="context-actions">
                    <div class="quick-stats">
                        <span class="stat"><asp:Label ID="lblQuickAvailable" runat="server" Text="0"></asp:Label> Available</span>
                        <span class="stat"><asp:Label ID="lblQuickReserved" runat="server" Text="0"></asp:Label> Booked</span>
                        <asp:Panel ID="pnlQuickInProgress" runat="server" Visible="false">
                            <span class="stat locked"><asp:Label ID="lblQuickInProgress" runat="server" Text="0"></asp:Label> In Progress</span>
                        </asp:Panel>
                    </div>
                </asp:Panel>
            </div>
        </asp:Panel>

        <!-- Movie Showcase Card -->
        <asp:Panel ID="pnlMovieShowcase" runat="server" Visible="false" CssClass="movie-showcase-card">
            <div class="showcase-backdrop">
                <asp:Image ID="imgBackdrop" runat="server" CssClass="backdrop-image" />
                <div class="backdrop-overlay"></div>
            </div>
            
            <div class="showcase-content">
                <div class="movie-poster-section">
                    <div class="poster-frame">
                        <asp:Image ID="imgMoviePoster" runat="server" CssClass="poster-image" />
                        <div class="poster-shine"></div>
                    </div>
                </div>
                
                <div class="movie-details-section">
                    <div class="movie-header">
                        <h2 class="movie-title"><asp:Label ID="lblMovieTitle" runat="server"></asp:Label></h2>
                        <div class="movie-metadata">
                            <span class="showtime-badge">
                                <i class="fas fa-clock"></i>
                                <asp:Label ID="lblShowTime" runat="server"></asp:Label>
                            </span>
                            <span class="hall-badge">
                                <i class="fas fa-door-open"></i>
                                <asp:Label ID="lblHallName" runat="server"></asp:Label>
                            </span>
                            <span class="date-badge">
                                <i class="fas fa-calendar"></i>
                                <asp:Label ID="lblShowDate" runat="server"></asp:Label>
                            </span>
                        </div>
                    </div>
                    
                    <div class="movie-tags">
                        <span class="tag genre"><asp:Label ID="lblGenre" runat="server"></asp:Label></span>
                        <span class="tag duration"><asp:Label ID="lblDuration" runat="server"></asp:Label></span>
                        <span class="tag rating"><asp:Label ID="lblRating" runat="server"></asp:Label></span>
                    </div>
                    
                    <div class="movie-description">
                        <p><asp:Label ID="lblSynopsis" runat="server"></asp:Label></p>
                    </div>
                    
                    <div class="capacity-info">
                        <div class="capacity-bar">
                            <div class="capacity-fill" id="capacityFill" runat="server"></div>
                        </div>
                        <div class="capacity-text">
                            <asp:Label ID="lblCapacityText" runat="server"></asp:Label>
                        </div>
                    </div>
                </div>
            </div>
        </asp:Panel>

        <!-- Main Seat Management Interface -->
        <asp:Panel ID="pnlSeatInterface" runat="server" Visible="false" CssClass="seat-management-interface">
            <div class="interface-header">
                <h3 class="interface-title">
                    <i class="fas fa-th"></i>
                    Seat Layout Management
                </h3>
                
                <asp:Panel ID="pnlInterfaceControls" runat="server" CssClass="interface-controls">
                    <div class="action-controls">
                        <button type="button" class="control-btn add-seats" onclick="openAddSeatsModal()">
                            <i class="fas fa-plus"></i>
                            Add Seats
                        </button>
                        <button type="button" class="control-btn edit-seat" onclick="openEditSeatModal()">
                            <i class="fas fa-edit"></i>
                            Edit Seat
                        </button>
                        <button type="button" class="control-btn delete-seats" onclick="openDeleteSeatsModal()">
                            <i class="fas fa-trash"></i>
                            Delete Seats
                        </button>
                    </div>
                </asp:Panel>
            </div>

            <!-- Cinema Screen -->
            <div class="cinema-screen">
                <div class="screen-text">SCREEN</div>
                <div class="screen-glow"></div>
            </div>

            <!-- Seat Grid -->
            <div class="seat-grid-container">
                <asp:Panel ID="pnlSeatGrid" runat="server" CssClass="seat-grid">
                    <asp:PlaceHolder ID="phSeatGrid" runat="server"></asp:PlaceHolder>
                </asp:Panel>

                <!-- Empty Seat Grid Message -->
                <asp:Panel ID="pnlEmptySeatGrid" runat="server" Visible="false" CssClass="empty-seat-grid">
                    <div class="empty-icon">
                        <i class="fas fa-chair"></i>
                    </div>
                    <h4>No Seats Available</h4>
                    <p>No seats found for this showtime configuration.</p>
                    <button type="button" class="control-btn add-seats" onclick="openAddSeatsModal()">
                        <i class="fas fa-plus"></i>
                        Add First Seats
                    </button>
                </asp:Panel>
            </div>

            <!-- Statistics Panel -->
            <div class="statistics-panel">
                <div class="stats-grid">
                    <div class="stat-card total">
                        <div class="stat-icon">
                            <i class="fas fa-chair"></i>
                        </div>
                        <div class="stat-content">
                            <div class="stat-number"><asp:Label ID="lblTotalSeats" runat="server" Text="0"></asp:Label></div>
                            <div class="stat-label">Total Seats</div>
                        </div>
                    </div>
                    
                    <div class="stat-card available">
                        <div class="stat-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-content">
                            <div class="stat-number"><asp:Label ID="lblAvailableSeats" runat="server" Text="0"></asp:Label></div>
                            <div class="stat-label">Available</div>
                        </div>
                    </div>
                    
                    <div class="stat-card reserved">
                        <div class="stat-icon">
                            <i class="fas fa-user-check"></i>
                        </div>
                        <div class="stat-content">
                            <div class="stat-number"><asp:Label ID="lblReservedSeats" runat="server" Text="0"></asp:Label></div>
                            <div class="stat-label">Booked</div>
                        </div>
                    </div>
                    
                    <asp:Panel ID="pnlInProgressStat" runat="server" CssClass="stat-card in-progress">
                        <div class="stat-icon">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-content">
                            <div class="stat-number"><asp:Label ID="lblInProgressSeats" runat="server" Text="0"></asp:Label></div>
                            <div class="stat-label">In Progress</div>
                        </div>
                    </asp:Panel>
                    
                    <asp:Panel ID="pnlDisabledStat" runat="server" CssClass="stat-card disabled">
                        <div class="stat-icon">
                            <i class="fas fa-ban"></i>
                        </div>
                        <div class="stat-content">
                            <div class="stat-number"><asp:Label ID="lblDisabledSeats" runat="server" Text="0"></asp:Label></div>
                            <div class="stat-label">Disabled</div>
                        </div>
                    </asp:Panel>
                </div>
            </div>

            <!-- Legend Section -->
            <div class="legend-section">
                <h4 class="legend-title">
                    <i class="fas fa-info-circle"></i>
                    Seat Status Legend
                </h4>
                <div class="legend-grid">
                    <div class="legend-item">
                        <div class="legend-seat available"></div>
                        <span class="legend-text">Available</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-seat reserved"></div>
                        <span class="legend-text">Booked</span>
                    </div>
                    <asp:Panel ID="pnlLegendInProgress" runat="server" CssClass="legend-item">
                        <div class="legend-seat locked">
                            <div class="legend-lock">
                            </div>
                        </div>
                        <span class="legend-text">In Progress (Locked)</span>
                    </asp:Panel>
                    <asp:Panel ID="pnlLegendDisabled" runat="server" CssClass="legend-item">
                        <div class="legend-seat disabled"></div>
                        <span class="legend-text">Disabled</span>
                    </asp:Panel>
                    <div class="legend-item">
                        <div class="legend-seat selected"></div>
                        <span class="legend-text">Selected</span>
                    </div>
                </div>
            </div>
        </asp:Panel>

        <!-- No Selection State -->
        <asp:Panel ID="pnlNoSelection" runat="server" Visible="true" CssClass="no-selection-state">
            <div class="no-selection-content">
                <div class="no-selection-icon">
                    <i class="fas fa-theater-masks"></i>
                </div>
                <h3>Select Showtime for Seat Management</h3>
                <p>Choose a cinema, date, and showtime from the filters above to begin managing seats.</p>
                <div class="selection-guide">
                    <div class="guide-step">
                        <div class="step-number">1</div>
                        <div class="step-text">Select Cinema Location</div>
                    </div>
                    <div class="guide-step">
                        <div class="step-number">2</div>
                        <div class="step-text">Choose Date</div>
                    </div>
                    <div class="guide-step">
                        <div class="step-number">3</div>
                        <div class="step-text">Pick Movie Showtime</div>
                    </div>
                </div>
            </div>
        </asp:Panel>
    </div>

    <!-- Hidden Fields -->
    <asp:HiddenField ID="hdnSelectedSeatId" runat="server" />
    <asp:HiddenField ID="hdnSelectedSeatNo" runat="server" />
    <asp:HiddenField ID="hdnCurrentShowtimeId" runat="server" />

    <!-- Add Seats Modal -->
    <div id="addSeatsModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4>
                    <i class="fas fa-plus"></i>
                    Add New Seats
                </h4>
                <button type="button" class="close-modal" onclick="closeModal('addSeatsModal')">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <div class="modal-info">
                    <div class="info-grid">
                        <div class="info-item">
                            <span class="info-label">Current Seats:</span>
                            <span class="info-value"><asp:Label ID="lblCurrentSeatCount" runat="server" Text="0"></asp:Label></span>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Available Slots:</span>
                            <span class="info-value"><asp:Label ID="lblAvailableSlots" runat="server" Text="0"></asp:Label></span>
                        </div>
                    </div>
                </div>
            
                <div class="form-group">
                    <label for="txtSeatsToAdd">
                        <i class="fas fa-plus-circle"></i>
                        Number of seats to add
                    </label>
                    <asp:TextBox ID="txtSeatsToAdd" runat="server" CssClass="form-control" TextMode="Number"></asp:TextBox>
                </div>
            
                <div class="modal-note">
                    <i class="fas fa-info-circle"></i>
                    New seats will be added following the standard layout pattern (8 seats per row).
                </div>
            </div>
            <div class="modal-footer">
                <asp:Button ID="btnConfirmAdd" runat="server" Text="Add Seats" CssClass="modal-btn primary" 
                    OnClick="btnConfirmAdd_Click" OnClientClick="return validateAddForm();" UseSubmitBehavior="true" />
                <button type="button" class="modal-btn secondary" onclick="closeModal('addSeatsModal')">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Edit Seat Modal -->
    <div id="editSeatModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4>
                    <i class="fas fa-edit"></i>
                    Edit Seat Status
                </h4>
                <button type="button" class="close-modal" onclick="closeModal('editSeatModal')">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <div class="selected-seat-info">
                    <div class="seat-preview">
                        <div class="seat-visual" id="seatVisualPreview" runat="server"></div>
                        <div class="seat-details">
                            <div class="seat-number-display"><asp:Label ID="lblSelectedSeatDisplay" runat="server"></asp:Label></div>
                            <div class="seat-current-status"><asp:Label ID="lblCurrentSeatStatus" runat="server"></asp:Label></div>
                        </div>
                    </div>
                </div>
            
                <div class="form-group">
                    <label for="ddlEditStatus">
                        <i class="fas fa-toggle-on"></i>
                        Change Status To
                    </label>
                    <asp:DropDownList ID="ddlEditStatus" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Available">Available</asp:ListItem>
                        <asp:ListItem Value="Disabled">Disabled</asp:ListItem>
                    </asp:DropDownList>
                </div>
            
                <div class="form-group">
                    <label for="txtEditReason">
                        <i class="fas fa-comment"></i>
                        Reason (Optional)
                    </label>
                    <asp:TextBox ID="txtEditReason" runat="server" CssClass="form-control" placeholder="Enter reason for status change"></asp:TextBox>
                </div>
            
                <div class="modal-note">
                    <i class="fas fa-exclamation-triangle"></i>
                    Booked status is managed automatically by user bookings and cannot be set manually.
                </div>
            </div>
            <div class="modal-footer">
                <asp:Button ID="btnConfirmEdit" runat="server" Text="Save Changes" CssClass="modal-btn primary" 
                    OnClick="btnConfirmEdit_Click" OnClientClick="return validateEditForm();" UseSubmitBehavior="true" />
                <button type="button" class="modal-btn secondary" onclick="closeModal('editSeatModal')">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Delete Seats Modal -->
    <div id="deleteSeatsModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4>
                    <i class="fas fa-trash"></i>
                    Delete Seats
                </h4>
                <button type="button" class="close-modal" onclick="closeModal('deleteSeatsModal')">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <div class="modal-info">
                    <div class="info-grid">
                        <div class="info-item">
                            <span class="info-label">Current Seats:</span>
                            <span class="info-value"><asp:Label ID="lblCurrentSeatCountDelete" runat="server" Text="0"></asp:Label></span>
                        </div>
                    </div>
                </div>
            
                <div class="form-group">
                    <label for="txtSeatsToDelete">
                        <i class="fas fa-minus-circle"></i>
                        Number of seats to delete
                    </label>
                    <asp:TextBox ID="txtSeatsToDelete" runat="server" CssClass="form-control" TextMode="Number"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <label for="ddlDeleteReason">
                        <i class="fas fa-clipboard-list"></i>
                        Reason for deletion
                    </label>
                    <asp:DropDownList ID="ddlDeleteReason" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Maintenance">Maintenance</asp:ListItem>
                        <asp:ListItem Value="Damaged">Damaged</asp:ListItem>
                        <asp:ListItem Value="Renovation">Renovation</asp:ListItem>
                        <asp:ListItem Value="Safety">Safety Concerns</asp:ListItem>
                        <asp:ListItem Value="Other">Other</asp:ListItem>
                    </asp:DropDownList>
                </div>
            
                <div class="modal-warning">
                    <i class="fas fa-exclamation-triangle"></i>
                    <strong>Warning:</strong> This action cannot be undone. Seats will be permanently removed from the layout.
                </div>
            </div>
            <div class="modal-footer">
                <asp:Button ID="btnConfirmDelete" runat="server" Text="Delete Seats" CssClass="modal-btn danger" OnClick="btnConfirmDelete_Click" />
                <button type="button" class="modal-btn secondary" onclick="closeModal('deleteSeatsModal')">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Notification System -->
    <div id="notificationContainer"></div>

    <script>
        // Global variables
        let selectedSeatElement = null;
        let currentShowtimeId = '<%= hdnCurrentShowtimeId.ClientID %>';
        let isToday = <%= IsToday.ToString().ToLower() %>;
        let isPastDate = <%= IsPastDate.ToString().ToLower() %>;

        // Seat selection for edit mode - NO POSTBACK
        function selectSeatForEdit(seatElement, seatIdentity, seatNo, status) {
            if (status === 'Reserved' || status === 'Locked') {
                return false;
            }

            if (selectedSeatElement) {
                selectedSeatElement.classList.remove('selected-for-edit');
            }

            selectedSeatElement = seatElement;
            seatElement.classList.add('selected-for-edit');

            document.getElementById('<%= hdnSelectedSeatId.ClientID %>').value = seatIdentity;
            document.getElementById('<%= hdnSelectedSeatNo.ClientID %>').value = seatNo;

            updateSeatPreview(seatNo, status);
            return false;
        }

        function updateSeatPreview(seatNo, status) {
            const preview = document.getElementById('<%= seatVisualPreview.ClientID %>');
            const display = document.getElementById('<%= lblSelectedSeatDisplay.ClientID %>');
            const statusLabel = document.getElementById('<%= lblCurrentSeatStatus.ClientID %>');

            if (preview) {
                preview.className = 'seat-visual ' + status.toLowerCase();
            }
            if (display) {
                display.innerText = 'Seat ' + seatNo;
            }
            if (statusLabel) {
                statusLabel.innerText = 'Current Status: ' + status;
            }
        }

        // Modal functions
        function openAddSeatsModal() {
            if (isPastDate) {
                showNotification('Cannot add seats for past dates', 'error');
                return;
            }

            // Update modal data before showing
            updateAddModalData();
            openModal('addSeatsModal');
        }

        function openEditSeatModal() {
            if (!selectedSeatElement) {
                showNotification('Please select a seat first by clicking on it', 'warning');
                return;
            }
            openModal('editSeatModal');
        }

        function openDeleteSeatsModal() {
            if (isPastDate) {
                showNotification('Cannot delete seats for past dates', 'error');
                return;
            }

            // Update modal data before showing
            updateDeleteModalData();
            openModal('deleteSeatsModal');
        }

        function updateAddModalData() {
            // This will be populated by server-side code when the page loads
            console.log('Add modal opened');
        }

        function updateDeleteModalData() {
            // This will be populated by server-side code when the page loads
            console.log('Delete modal opened');
        }

        function openModal(modalId) {
            const modal = document.getElementById(modalId);
            if (modal) {
                modal.style.display = 'flex';
                document.body.style.overflow = 'hidden';
            }
        }

        function closeModal(modalId) {
            const modal = document.getElementById(modalId);
            if (modal) {
                modal.style.display = 'none';
                document.body.style.overflow = '';
            }
        
            if (modalId === 'editSeatModal') {
                clearSeatSelection();
            }
        }

        function clearSeatSelection() {
            if (selectedSeatElement) {
                selectedSeatElement.classList.remove('selected-for-edit');
                selectedSeatElement = null;
            }
            document.getElementById('<%= hdnSelectedSeatId.ClientID %>').value = '';
            document.getElementById('<%= hdnSelectedSeatNo.ClientID %>').value = '';
    
            // Reset edit modal form
            const editStatus = document.getElementById('<%= ddlEditStatus.ClientID %>');
            const editReason = document.getElementById('<%= txtEditReason.ClientID %>');
            if (editStatus) editStatus.selectedIndex = 0;
            if (editReason) editReason.value = '';
        }

        window.addEventListener('click', function (event) {
            const modals = document.querySelectorAll('.modal');
            modals.forEach(modal => {
                // Only allow closing if not disabled by postback
                if (event.target === modal && modal.style.pointerEvents !== 'none') {
                    modal.style.display = 'none';
                    document.body.style.overflow = '';
                    if (modal.id === 'editSeatModal') {
                        clearSeatSelection();
                    }
                }
            });
        });

        function showNotification(message, type) {
            const container = document.getElementById('notificationContainer');
            const notification = document.createElement('div');
            notification.className = `notification ${type} show`;
        
            const iconClass = type === 'success' ? 'fa-check-circle' : 
                             type === 'error' ? 'fa-exclamation-circle' : 'fa-info-circle';
        
            notification.innerHTML = `
                <div class="notification-content">
                    <i class="fas ${iconClass}"></i>
                    <span>${message}</span>
                    <button onclick="this.parentElement.parentElement.remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
            `;
        
            container.appendChild(notification);
        
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.remove();
                }
            }, 5000);
        }

        document.addEventListener('DOMContentLoaded', function() {
            const dateInput = document.getElementById('<%= txtDate.ClientID %>');
            if (dateInput && !dateInput.value) {
                dateInput.value = new Date().toISOString().split('T')[0];
            }
        });


        function validateAddForm() {
            const seatsToAdd = document.getElementById('<%= txtSeatsToAdd.ClientID %>').value;
            if (!seatsToAdd || seatsToAdd <= 0) {
                showNotification('Please enter a valid number of seats to add', 'error');
                return false;
            }
    
            // Prevent modal from closing during postback
            const modal = document.getElementById('addSeatsModal');
            if (modal) {
                modal.style.pointerEvents = 'none';
            }
    
            return true;
        }

        function validateEditForm() {
            const selectedSeat = document.getElementById('<%= hdnSelectedSeatId.ClientID %>').value;
            if (!selectedSeat) {
                showNotification('Please select a seat first', 'error');
                return false;
            }

            // Prevent modal from closing during postback
            const modal = document.getElementById('editSeatModal');
            if (modal) {
                modal.style.pointerEvents = 'none';
            }

            return true;
        }
    </script>

    <style>
        /* Responsive Design */
        @media (max-width: 1200px) {
            .showcase-content {
                flex-direction: column;
                text-align: center;
            }
            
            .interface-header {
                flex-direction: column;
                align-items: stretch;
                gap: 20px;
            }
        }

        @media (max-width: 768px) {
            .seat-management-container {
                padding: 15px;
            }
            
            .page-header {
                flex-direction: column;
                gap: 15px;
            }
            
            .filter-grid {
                grid-template-columns: 1fr;
            }
            
            .seat {
                width: 40px;
                height: 40px;
                font-size: 13px;
            }
            
            .stats-grid {
                grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            }
            
            .modal-content {
                width: calc(100vw - 20px);
            }
            
            .modal-footer {
                flex-direction: column;
            }
        }

        /* Empty seat grid */
        .empty-seat-grid {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }

        .empty-icon {
            font-size: 64px;
            margin-bottom: 20px;
            opacity: 0.6;
        }

        .empty-seat-grid h4 {
            font-size: 24px;
            color: var(--text-white);
            margin-bottom: 12px;
        }

        .empty-seat-grid p {
            font-size: 16px;
            margin-bottom: 30px;
        }

        /* No showtimes message */
        .no-showtimes-message {
            grid-column: 1 / -1;
            background: linear-gradient(135deg, rgba(255, 91, 102, 0.1), rgba(231, 76, 60, 0.05));
            border: 1px solid rgba(255, 91, 102, 0.3);
            border-radius: var(--border-radius);
            padding: 20px;
            text-align: center;
            margin: 30px auto;
            width: 60%;
        }

        .no-showtimes-content i {
            font-size: 48px;
            color: var(--primary-red);
            margin-bottom: 15px;
        }

        .no-showtimes-content h4 {
            color: var(--text-white);
            margin-bottom: 10px;
            font-size: 20px;
        }

        .no-showtimes-content p {
            color: var(--text-muted);
            margin: 0;
            line-height: 1.5;
        }

        :root {
            --primary-red: #FF5B66;
            --secondary-red: #e74c3c;
            --dark-red: #c0392b;
            --primary-black: #1a1a1a;
            --secondary-black: #2d2d2d;
            --light-black: #3a3a3a;
            --text-white: #ffffff;
            --text-gray: #b0b0b0;
            --text-muted: #808080;
            --border-color: rgba(255, 255, 255, 0.1);
            --card-bg: rgba(26, 26, 26, 0.9);
            --darker-bg: #1a1a1a;
            --border-radius: 12px;
            --red-gradient: linear-gradient(135deg, var(--primary-red), var(--secondary-red));
            --primary-blue: #3a86ff;
            --primary-purple: #8338ec;
            --primary-mint: #06d6a0;
        }

        /* Base Styles */
        .seat-management-container {
            padding: 20px;
            background: var(--primary-black);
            min-height: 100vh;
            color: var(--text-white);
        }

        /* Page Header */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 30px;
        }

        .page-title {
            font-size: 32px;
            font-weight: 800;
            margin: 0;
            color: var(--text-white);
        }

        .back-btn {
            padding: 14px 24px;
            background: var(--red-gradient);
            border: none;
            border-radius: var(--border-radius);
            color: var(--text-white);
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .back-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 91, 102, 0.3);
        }

        /* Smart Filter Panel */
        .smart-filter-panel {
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
            border-radius: 16px;
            padding: 25px;
            margin-bottom: 25px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--border-color);
            backdrop-filter: blur(10px);
        }

        .filter-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 20px;
            color: var(--text-white);
            font-weight: 600;
            font-size: 16px;
        }

        .filter-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }

        .filter-item {
            display: flex;
            flex-direction: column;
        }

        .filter-item label {
            margin-bottom: 8px;
            font-weight: 600;
            color: var(--text-white);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .form-control {
            padding: 12px 16px;
            background: var(--secondary-black);
            border: 2px solid var(--border-color);
            border-radius: 10px;
            color: #ffffff !important;
            font-size: 14px;
            transition: all 0.3s ease;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary-blue);
            box-shadow: 0 0 0 4px rgba(58, 134, 255, 0.1);
            background: #2d3748 !important;
        }

        /* Context Banner */
        .context-banner {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 20px 25px;
            border-radius: 16px;
            margin-bottom: 25px;
            backdrop-filter: blur(10px);
            border: 1px solid;
        }

        .context-banner.past {
            background: linear-gradient(135deg, rgba(255, 167, 38, 0.1), rgba(255, 193, 7, 0.05));
            border-color: rgba(255, 167, 38, 0.3);
            color: #ffa726;
        }

        .context-banner.today {
            background: linear-gradient(135deg, rgba(76, 175, 80, 0.1), rgba(129, 199, 132, 0.05));
            border-color: rgba(76, 175, 80, 0.3);
            color: #4caf50;
        }

        .context-banner.future {
            background: linear-gradient(135deg, rgba(33, 150, 243, 0.1), rgba(100, 181, 246, 0.05));
            border-color: rgba(33, 150, 243, 0.3);
            color: #2196f3;
        }

        .context-icon {
            font-size: 24px;
            flex-shrink: 0;
        }

        .context-info {
            flex: 1;
        }

        .context-title {
            font-size: 18px;
            font-weight: 700;
            margin-bottom: 4px;
        }

        .context-subtitle {
            font-size: 14px;
            opacity: 0.8;
        }

        .context-actions .quick-stats {
            display: flex;
            gap: 15px;
        }

        .quick-stats .stat {
            padding: 6px 12px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        /* Movie Showcase Card */
        .movie-showcase-card {
            position: relative;
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
            border-radius: 20px;
            overflow: hidden;
            margin-bottom: 30px;
            box-shadow: 0 15px 50px rgba(0, 0, 0, 0.2);
            border: 1px solid var(--border-color);
        }

        .showcase-backdrop {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: 1;
        }

        .backdrop-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            filter: blur(20px) brightness(0.3);
        }

        .backdrop-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(0, 0, 0, 0.8), rgba(0, 0, 0, 0.6));
        }

        .showcase-content {
            position: relative;
            z-index: 2;
            display: flex;
            gap: 30px;
            padding: 40px;
            align-items: flex-start;
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
        }

        .poster-frame {
            position: relative;
            width: 240px;
            height: 360px;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.4);
        }

        .poster-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .movie-details-section {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .movie-title {
            margin: 0 0 15px 0;
            color: var(--text-white);
            font-size: 28px;
            font-weight: 800;
            line-height: 1.2;
        }

        .movie-metadata {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
        }

        .showtime-badge, .hall-badge, .date-badge {
            padding: 8px 16px;
            border-radius: 25px;
            font-size: 13px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .showtime-badge {
            background: rgba(58, 134, 255, 0.2);
            color: var(--primary-blue);
            border: 1px solid rgba(58, 134, 255, 0.3);
        }

        .hall-badge {
            background: rgba(131, 56, 236, 0.2);
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.3);
        }

        .date-badge {
            background: rgba(6, 214, 160, 0.2);
            color: var(--primary-mint);
            border: 1px solid rgba(6, 214, 160, 0.3);
        }

        .movie-tags {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .tag {
            padding: 6px 12px;
            border-radius: 15px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .tag.genre {
            background: rgba(131, 56, 236, 0.2);
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.3);
        }

        .tag.duration, .tag.rating {
            background: rgba(255, 91, 102, 0.2);
            color: var(--primary-red);
            border: 1px solid rgba(255, 91, 102, 0.3);
        }

        .movie-description p {
            color: var(--text-muted);
            line-height: 1.6;
            font-size: 14px;
            margin: 0;
        }

        .capacity-bar {
            height: 8px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 4px;
            overflow: hidden;
            margin-bottom: 8px;
        }

        .capacity-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--primary-mint), var(--primary-blue));
            border-radius: 4px;
            transition: width 0.3s ease;
        }

        .capacity-text {
            font-size: 13px;
            color: var(--text-muted);
            font-weight: 500;
        }

        /* Seat Management Interface */
        .seat-management-interface {
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 15px 50px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--border-color);
        }

        .interface-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            flex-wrap: wrap;
            gap: 20px;
        }

        .interface-title {
            margin: 0;
            color: var(--text-white);
            font-size: 22px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .action-controls {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .control-btn {
            padding: 12px 20px;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .control-btn.add-seats {
            background: var(--primary-mint);
            color: white;
        }

        .control-btn.edit-seat {
            background: var(--primary-blue);
            color: white;
        }

        .control-btn.delete-seats {
            background: var(--primary-red);
            color: white;
        }

        .control-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
        }

        /* Cinema Screen */
        .cinema-screen {
            position: relative;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
            padding: 15px;
            margin: 0 auto 40px;
            border-radius: 25px;
            font-weight: bold;
            font-size: 18px;
            letter-spacing: 3px;
            width: 80%;
            box-shadow: 0 10px 30px rgba(102, 126, 234, 0.3);
        }

        /* Seat Grid */
        .seat-grid-container {
            margin: 40px 0;
        }

        .seat-grid {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            padding: 30px;
            background: linear-gradient(135deg, rgba(0, 0, 0, 0.2), rgba(0, 0, 0, 0.1));
            border-radius: 20px;
        }

        .seat-row {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .row-label {
            font-weight: 800;
            color: var(--primary-blue);
            font-size: 18px;
            width: 30px;
            text-align: center;
        }

        .row-seats {
            display: flex;
            gap: 4px;
            align-items: center;
        }

        .seat {
            width: 45px;
            height: 45px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            font-weight: 700;
            position: relative;
            transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            border: 2px solid;
            cursor: pointer;
            text-decoration: none;
        }

        .seat.available {
            background: linear-gradient(135deg, #ffffff, #f7fafc);
            color: #2d3748;
            border-color: #e2e8f0;
            box-shadow: 0 4px 15px rgba(255, 255, 255, 0.1);
        }

        .seat.reserved {
            background: linear-gradient(135deg, #4a5568, #2d3748);
            color: white;
            border-color: #1a202c;
            cursor: not-allowed;
        }

        /* Update locked seat colors */
        .seat.locked {
            background: linear-gradient(135deg, var(--primary-red), rgba(255, 91, 102, 0.8));
            color: white;
            border-color: rgba(255, 107, 53, 0.5);
            animation: pulse-lock 2s infinite;
            cursor: not-allowed;
        }

        .legend-seat.locked {
            background: linear-gradient(135deg, #ff6b35, rgba(255, 107, 53, 0.8));
            color: white;
            border-color: rgba(255, 107, 53, 0.5);
        }

        .stat-card.in-progress .stat-icon {
            background: linear-gradient(135deg, #ff6b35, rgba(255, 107, 53, 0.8));
            color: white;
        }

        input[type="date"]::-webkit-calendar-picker-indicator {
            filter: invert(1);
            opacity: 0.8;
        }

        input[type="date"]::-webkit-calendar-picker-indicator:hover {
            opacity: 1;
        }
        .form-group {
            margin-bottom: 25px;
        }

        .form-group .form-control {
            width: 100% !important;
            background: rgba(0, 0, 0, 0.4) !important;
            border: 2px solid rgba(255, 255, 255, 0.2) !important;
            color: #ffffff !important;
            padding: 12px 16px;
            border-radius: 8px;
        }

        .selected-seat-info {
            background: rgba(0, 0, 0, 0.3) !important;
            border: 1px solid rgba(255, 255, 255, 0.1) !important;
        }

        .seat.disabled {
            background: linear-gradient(135deg, #1a202c, #2d3748);
            color: #4a5568;
            border-color: #2d3748;
            opacity: 0.6;
        }

        .seat.selected-for-edit {
            background: linear-gradient(135deg, var(--primary-blue), rgba(58, 134, 255, 0.8)) !important;
            color: white !important;
            border-color: var(--primary-blue) !important;
            box-shadow: 0 0 0 4px rgba(58, 134, 255, 0.3) !important;
            transform: translateY(-3px) scale(1.1) !important;
        }

        .seat:hover:not(.reserved):not(.locked) {
            transform: translateY(-3px) scale(1.05);
        }

        @keyframes pulse-lock {
            0%, 100% { opacity: 1; transform: scale(1); }
            50% { opacity: 0.8; transform: scale(0.98); }
        }

        .aisle-space {
            width: 20px;
        }

        /* Statistics Panel */
        .statistics-panel {
            margin: 30px 0;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }

        .stat-card {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.02));
            border-radius: 16px;
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 15px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }

        .stat-card.total .stat-icon {
            background: var(--red-gradient);
            color: white;
        }

        .stat-card.available .stat-icon {
            background: linear-gradient(135deg, #48bb78, rgba(72, 187, 120, 0.8));
            color: white;
        }

        .stat-card.reserved .stat-icon {
            background: var(--red-gradient);
            color: white;
        }

        .stat-card.in-progress .stat-icon {
            background: linear-gradient(135deg, var(--secondary-red), var(--dark-red));
            color: white;
        }

        .stat-card.disabled .stat-icon {
            background: linear-gradient(135deg, var(--secondary-black), var(--light-black));
            color: var(--text-muted);
        }

        .stat-number {
            font-size: 24px;
            font-weight: 800;
            color: var(--text-white);
            margin-bottom: 4px;
        }

        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        /* Legend Section */
        .legend-section {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.02));
            border-radius: 16px;
            padding: 25px;
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .legend-title {
            margin: 0 0 20px 0;
            color: var(--text-white);
            font-size: 18px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .legend-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.02);
            transition: all 0.2s ease;
        }

        .legend-seat {
            width: 35px;
            height: 35px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 700;
            position: relative;
            border: 2px solid;
        }

        .legend-seat.available {
            background: linear-gradient(135deg, #ffffff, #f7fafc);
            color: #2d3748;
            border-color: #e2e8f0;
        }

        .legend-seat.reserved {
            color: white;
            border: 1px solid;
        }

        .legend-seat.locked {
            background: linear-gradient(135deg, var(--primary-red), rgba(255, 91, 102, 0.8));
            color: white;
            border-color: rgba(255, 91, 102, 0.5);
        }

        .legend-seat.disabled {
            background: linear-gradient(135deg, #1a202c, #2d3748);
            color: #4a5568;
            border-color: #2d3748;
            opacity: 0.6;
        }

        .legend-seat.selected {
            background: linear-gradient(135deg, var(--primary-blue), rgba(58, 134, 255, 0.8));
            color: white;
            border-color: var(--primary-blue);
        }

        .legend-text {
            color: var(--text-white);
            font-weight: 500;
            font-size: 14px;
        }

        /* No Selection State */
        .no-selection-state {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 500px;
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
            border-radius: 20px;
            border: 1px solid var(--border-color);
        }

        .no-selection-content {
            text-align: center;
            max-width: 500px;
        }

        .no-selection-icon {
            font-size: 80px;
            margin-bottom: 30px;
            opacity: 0.8;
            color: var(--primary-red);
        }

        .no-selection-content h3 {
            font-size: 28px;
            color: var(--text-white);
            margin-bottom: 16px;
            font-weight: 700;
        }

        .no-selection-content p {
            font-size: 16px;
            color: var(--text-muted);
            margin-bottom: 40px;
            line-height: 1.6;
        }

        .selection-guide {
            display: flex;
            justify-content: center;
            gap: 30px;
            flex-wrap: wrap;
        }

        .guide-step {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
        }

        .step-number {
            width: 40px;
            height: 40px;
            background: var(--red-gradient);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 18px;
        }

        .step-text {
            color: var(--text-muted);
            font-size: 14px;
            font-weight: 500;
            text-align: center;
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
            background-color: rgba(0, 0, 0, 0.85) !important;
            backdrop-filter: blur(8px);
            align-items: center;
            justify-content: center;
        }

        .modal-content {
            background: linear-gradient(135deg, #1a1a1a, #2d2d2d) !important;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.5) !important;
            border-radius: 20px;
            width: calc(100vw - 40px);
            max-width: 600px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
            animation: modalSlideIn 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .modal-info {
            background: rgba(0, 0, 0, 0.3) !important;
            border: 1px solid rgba(255, 255, 255, 0.1) !important;
        }

        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-50px) scale(0.9);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        .modal-header {
            padding: 25px 30px;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.02));
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h4 {
            margin: 0;
            color: var(--text-white);
            font-size: 20px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .close-modal {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            color: var(--text-muted);
            width: 36px;
            height: 36px;
            border-radius: 8px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .close-modal:hover {
            color: var(--text-white);
            background: rgba(255, 255, 255, 0.1);
        }

        .modal-body {
            padding: 30px;
        }

        .modal-info {
            background: rgba(255, 255, 255, 0.02);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            border: 1px solid rgba(255, 255, 255, 0.05);
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
        }

        .info-label {
            color: var(--text-muted);
            font-size: 14px;
            font-weight: 500;
        }

        .info-value {
            color: var(--text-white);
            font-weight: 700;
            font-size: 16px;
        }

        .form-group {
            margin-bottom: 25px;
        }

        .form-group .form-control {
            width: 100% !important;
            background: rgba(0, 0, 0, 0.4) !important;
            border: 2px solid rgba(255, 255, 255, 0.2) !important;
            color: #ffffff !important;
            padding: 12px 16px;
            border-radius: 8px;
        }

        .form-group label {
            display: block;
            margin-bottom: 10px;
            font-weight: 600;
            color: var(--text-white);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .selected-seat-info {
            background: rgba(0, 0, 0, 0.3) !important;
            border: 1px solid rgba(255, 255, 255, 0.1) !important;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
        }

        .seat-preview {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .seat-visual {
            width: 45px;
            height: 45px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            font-weight: 700;
            border: 2px solid;
        }

        .seat-number-display {
            font-size: 18px;
            font-weight: 700;
            color: var(--text-white);
            margin-bottom: 4px;
        }

        .seat-current-status {
            font-size: 14px;
            color: var(--text-muted);
        }

        .modal-note, .modal-warning {
            padding: 15px;
            border-radius: 10px;
            display: flex;
            align-items: flex-start;
            gap: 10px;
            font-size: 14px;
            line-height: 1.5;
            background: rgba(255, 167, 38, 0.1);
            border: 1px solid rgba(255, 167, 38, 0.2);
            color: #ffa726;
        }

        .modal-footer {
            padding: 25px 30px;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.02));
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            gap: 15px;
            justify-content: flex-end;
        }

        .modal-btn {
            padding: 14px 24px;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .modal-btn.primary {
            background: var(--primary-mint);
            color: black;
        }

        .modal-btn.danger {
            background: var(--primary-red);
            color: white;
        }

        .modal-btn.secondary {
            background: var(--darker-bg);
            color: var(--text-white);
            border: 1px solid var(--border-color);
        }

        .modal-btn:hover {
            transform: translateY(-2px);
        }

        /* Notification System */
        #notificationContainer {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1001;
        }

        .notification {
            background: linear-gradient(135deg, var(--primary-black), rgba(0, 0, 0, 0.9));
            border-radius: 12px;
            margin-bottom: 10px;
            opacity: 0;
            transform: translateX(100%);
            transition: all 0.3s ease;
        }

        .notification.show {
            opacity: 1;
            transform: translateX(0);
        }

        .notification-content {
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 15px;
            border: 1px solid rgba(255, 255, 255, 0.15);
            border-radius: 12px;
        }

        .notification.success .notification-content {
            border-color: var(--primary-mint);
            color: var(--primary-mint);
        }

        .notification.error .notification-content {
            border-color: var(--primary-red);
            color: var(--primary-red);
        }

        .notification-content span {
            flex: 1;
            color: var(--text-white);
            font-weight: 500;
        }

        .notification-content button {
            background: none;
            border: none;
            color: var(--text-gray);
            cursor: pointer;
            padding: 4px;
            border-radius: 4px;
        }

    </style>
</asp:Content>
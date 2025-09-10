<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="TicketHistory.aspx.cs" Inherits="MovieTicketingSystem.TicketHistory" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    Ticket History
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <div class="ticket-history-container">
    
    <!-- Dashboard title -->
    <div class="page-title-container">
        <h1 class="page-title">Ticket History</h1>
    </div>

    <!-- Filter Section -->
    <div class="filter-section">
        <div class="filter-header">
            <h3><i class="fas fa-filter"></i> Filter Tickets</h3>
        </div>
        <div class="filter-controls">
            <div class="filter-group">
                <label for="dateFrom">From Date</label>
                <input type="date" id="dateFrom" class="filter-input">
            </div>
            <div class="filter-group">
                <label for="dateTo">To Date</label>
                <input type="date" id="dateTo" class="filter-input">
            </div>
            <div class="filter-group">
                <label for="cinemaFilter">Cinema</label>
                <select id="cinemaFilter" class="filter-input">
                    <option value="all">All Cinemas</option>
                </select>
            </div>
            <div class="filter-group">
                <label for="hallFilter">Hall</label>
                <select id="hallFilter" class="filter-input">
                    <option value="all">All Halls</option>
                </select>
            </div>
            <div class="filter-group">
                <label for="statusFilter">Status</label>
                <select id="statusFilter" class="filter-input">
                    <option value="all">All Status</option>
                    <option value="Confirmed">Confirmed</option>
                    <option value="Completed">Completed</option>
                    <option value="Cancelled">Cancelled</option>
                    <option value="Pending">Pending</option>
                </select>
            </div>
            <button type="button" id="applyFilter" class="filter-button">
                <i class="fas fa-search"></i> Apply Filters
            </button>
            <button type="button" id="resetFilter" class="filter-button secondary">
                <i class="fas fa-redo"></i> Reset
            </button>
        </div>
    </div>

    <!-- Ticket History Table -->
    <div class="ticket-table-container">
        <div class="table-header">
            <h3><i class="fas fa-history"></i> Ticket History</h3>
        </div>
        <div class="table-responsive">
            <table id="ticketHistoryTable" class="ticket-table">
                <thead>
                    <tr>
                        <th>Ticket ID</th>
                        <th>Movie Title</th>
                        <th>Cinema</th>
                        <th>Hall</th>
                        <th>Seats </th>
                        <th>Showtime</th>
                        <th>Total Payment</th>
                        <th>Ticket Type</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="ticketTableBody">
                    <!-- Data will be populated by JavaScript -->
                </tbody>
            </table>
        </div>
        
        <!-- Pagination -->
        <div class="pagination-container">
            <div class="pagination-info" id="paginationInfo">
                Showing 1 to 5 of 25 entries
            </div>
            <div class="pagination-controls">
                <button type="button" class="pagination-btn prev-btn" disabled><i class="fas fa-chevron-left"></i></button>
                <button type="button" class="pagination-btn page-btn active">1</button>
                <button type="button" class="pagination-btn page-btn">2</button>
                <button type="button" class="pagination-btn page-btn">3</button>
                <button type="button" class="pagination-btn page-btn">4</button>
                <button type="button" class="pagination-btn page-btn">5</button>
                <button type="button" class="pagination-btn next-btn"><i class="fas fa-chevron-right"></i></button>
            </div>
        </div>
    </div>
</div>

<!-- View Ticket Modal -->
<div id="viewTicketModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h4>Ticket Details - <span id="viewOrderId"></span></h4>
            <span class="close-modal">&times;</span>
        </div>
        <div class="modal-body">
            <div class="ticket-details">
                <div class="detail-row">
                    <span class="detail-label">Movie Title:</span>
                    <span class="detail-value" id="viewMovie"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Hall:</span>
                    <span class="detail-value" id="viewHall"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Seats:</span>
                    <span class="detail-value" id="viewSeats"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Date & Time:</span>
                    <span class="detail-value" id="viewDateTime"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Total Payment:</span>
                    <span class="detail-value" id="viewPayment"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Booking Date:</span>
                    <span class="detail-value" id="viewBookingDate"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Status:</span>
                    <span class="detail-value" id="viewStatus"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Ticket Type:</span>
                    <span class="detail-value" id="viewTicketType"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Payment Method:</span>
                    <span class="detail-value" id="viewPaymentMode"></span>
                </div>
            </div>
        </div>
        <div class="modal-footer">
            <button class="modal-btn close-btn">Close</button>
        </div>
    </div>
</div>

<script>
    let currentPage = 1;
    let filteredData = [];
    let currentTicketId = null;

    // Helper function to parse .NET JSON dates
    function parseDotNetDate(dotNetDate) {
        if (!dotNetDate) return new Date();

        // Handle both regular dates and .NET JSON date format
        if (typeof dotNetDate === 'string' && dotNetDate.indexOf('/Date(') === 0) {
            // Extract timestamp from /Date(1234567890000)/
            const timestamp = parseInt(dotNetDate.replace('/Date(', '').replace(')/', ''));
            return new Date(timestamp);
        } else {
            return new Date(dotNetDate);
        }
    }

    // Initialize the page
    document.addEventListener('DOMContentLoaded', function () {
        loadCinemaOptions();
        loadTicketHistory(currentPage);
        setupEventListeners();
    });

    // Load cinema options from database
    function loadCinemaOptions() {
        fetch('TicketHistory.aspx/GetCinemaOptions', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=utf-8'
            },
            body: JSON.stringify({})
        })
            .then(response => response.json())
            .then(data => {
                try {
                    console.log('Raw cinema data:', data.d);
                    const result = JSON.parse(data.d);

                    const cinemaFilter = document.getElementById('cinemaFilter');
                    cinemaFilter.innerHTML = '<option value="all">All Cinemas</option>';

                    if (Array.isArray(result)) {
                        result.forEach(function (cinema) {
                            const option = document.createElement('option');
                            option.value = cinema.CinemaID;
                            option.textContent = cinema.CinemaName;
                            cinemaFilter.appendChild(option);
                        });
                    } else if (result.error) {
                        console.error('Error loading cinemas:', result.error);
                        alert('Error loading cinemas: ' + result.error);
                    }
                } catch (e) {
                    console.error('Error parsing cinema data:', e);
                    console.log('Raw response:', data.d);
                    alert('Error parsing cinema data. Check console for details.');
                }
            })
            .catch(error => {
                console.error('Fetch Error loading cinemas:', error);
                alert('Failed to load cinema options. Check console for details.');
            });
    }

    // Load halls by cinema
    function loadHallsByCinema(cinemaId) {
        const hallFilter = document.getElementById('hallFilter');
        hallFilter.innerHTML = '<option value="all">All Halls</option>';

        if (cinemaId === 'all') {
            return;
        }

        fetch('TicketHistory.aspx/GetHallsByCinema', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=utf-8'
            },
            body: JSON.stringify({ cinemaId: cinemaId })
        })
            .then(response => response.json())
            .then(data => {
                try {
                    const result = JSON.parse(data.d);

                    if (Array.isArray(result)) {
                        result.forEach(function (hall) {
                            const option = document.createElement('option');
                            option.value = hall.HallID;
                            option.textContent = hall.HallName;
                            hallFilter.appendChild(option);
                        });
                    } else if (result.error) {
                        console.error('Error loading halls:', result.error);
                    }
                } catch (e) {
                    console.error('Error parsing hall data:', e);
                    console.log('Raw response:', data.d);
                }
            })
            .catch(error => {
                console.error('Fetch Error loading halls:', error);
            });
    }

    // Load ticket history from database
    function loadTicketHistory(page) {
        const dateFrom = document.getElementById('dateFrom').value;
        const dateTo = document.getElementById('dateTo').value;
        const cinema = document.getElementById('cinemaFilter').value;
        const hall = document.getElementById('hallFilter').value;
        const status = document.getElementById('statusFilter').value;

        const requestData = {
            page: page,
            pageSize: 5,
            dateFrom: dateFrom,
            dateTo: dateTo,
            cinema: cinema,
            hall: hall,
            status: status
        };

        fetch('TicketHistory.aspx/GetTicketHistory', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=utf-8'
            },
            body: JSON.stringify(requestData)
        })
            .then(response => response.json())
            .then(data => {
                try {
                    const result = JSON.parse(data.d);
                    if (!result.error) {
                        filteredData = result.tickets;
                        renderTable(result.tickets, result.totalCount, result.totalPages);
                    } else {
                        console.error('Error loading ticket history:', result.error);
                        alert('Error loading ticket history: ' + result.error);
                    }
                } catch (e) {
                    console.error('Error parsing ticket history data:', e);
                    alert('Error loading ticket history. Check console for details.');
                }
            })
            .catch(error => {
                console.error('Fetch Error:', error);
                alert('Error loading ticket history');
            });
    }

    // Render table with data from database
    function renderTable(tickets, totalCount, totalPages) {
        const tableBody = document.getElementById('ticketTableBody');
        tableBody.innerHTML = '';

        tickets.forEach(ticket => {
            const row = document.createElement('tr');

            // Parse and format show time using helper function
            const showDate = parseDotNetDate(ticket.ShowtimeDate);
            const showTimeStr = showDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
                ', ' + showDate.toLocaleDateString('en-US', { day: 'numeric', month: 'short' });

            // Status badge
            const statusClass = ticket.Status.toLowerCase() === 'confirmed' || ticket.Status.toLowerCase() === 'completed' ? 'completed' : 'cancelled';
            const statusText = ticket.Status;

            row.innerHTML = `
            <td>${ticket.TicketID}</td>
            <td>${ticket.MovieTitle}</td>
            <td>${ticket.CinemaName}</td>
            <td>${ticket.Hall}</td>
            <td>${ticket.Seats}</td>
            <td>${showTimeStr}</td>
            <td>RM ${ticket.TotalPrice.toFixed(2)}</td>
            <td>${ticket.TicketType}</td>
            <td><span class="status-badge ${statusClass}">${statusText}</span></td>
            <td>
                <button type="button" class="action-btn view-btn" data-id="${ticket.TicketID}">
                    <i class="fas fa-eye"></i>
                </button>
            </td>
        `;

            tableBody.appendChild(row);
        });

        // Update pagination info
        updatePaginationInfo(totalCount, totalPages);
    }

    // Update pagination information
    function updatePaginationInfo(totalCount, totalPages) {
        const itemsPerPage = 5;
        const startItem = totalCount === 0 ? 0 : ((currentPage - 1) * itemsPerPage) + 1;
        const endItem = Math.min(currentPage * itemsPerPage, totalCount);

        document.getElementById('paginationInfo').textContent =
            `Showing ${startItem} to ${endItem} of ${totalCount} entries`;

        // Update pagination buttons
        const pageButtons = document.querySelectorAll('.page-btn');

        // Show/hide page buttons as needed
        pageButtons.forEach((btn, index) => {
            if (index < totalPages) {
                btn.style.display = 'flex';
                btn.textContent = index + 1;
                btn.classList.toggle('active', (index + 1) === currentPage);
            } else {
                btn.style.display = 'none';
            }
        });

        // Enable/disable prev/next buttons
        document.querySelector('.prev-btn').disabled = currentPage === 1;
        document.querySelector('.next-btn').disabled = currentPage === totalPages || totalPages === 0;
    }

    // Show view modal with ticket details from database
    function showViewModal(ticketId) {
        fetch('TicketHistory.aspx/GetTicketDetails', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=utf-8'
            },
            body: JSON.stringify({ ticketId: ticketId })
        })
            .then(response => response.json())
            .then(data => {
                try {
                    const ticket = JSON.parse(data.d);
                    if (!ticket.error) {
                        // Parse dates properly using helper function
                        const showDateTime = parseDotNetDate(ticket.ShowtimeDate);
                        const bookingDateTime = parseDotNetDate(ticket.BookingDate);

                        const showTimeStr = showDateTime.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
                            ', ' + showDateTime.toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' });

                        const bookingTimeStr = bookingDateTime.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
                            ', ' + bookingDateTime.toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' });

                        // Status badge
                        const statusClass = ticket.Status.toLowerCase() === 'confirmed' || ticket.Status.toLowerCase() === 'completed' ? 'completed' : 'cancelled';

                        // Update modal content
                        document.getElementById('viewOrderId').textContent = ticket.TicketID;
                        document.getElementById('viewMovie').textContent = ticket.MovieTitle;
                        document.getElementById('viewHall').textContent = ticket.Hall;
                        document.getElementById('viewSeats').textContent = ticket.Seats;
                        document.getElementById('viewDateTime').textContent = showTimeStr;
                        document.getElementById('viewPayment').textContent = `RM ${ticket.TotalPrice.toFixed(2)}`;
                        document.getElementById('viewBookingDate').textContent = bookingTimeStr;
                        document.getElementById('viewStatus').innerHTML = `<span class="status-badge ${statusClass}">${ticket.Status}</span>`;
                        document.getElementById('viewTicketType').textContent = ticket.TicketType;
                        document.getElementById('viewPaymentMode').textContent = ticket.PaymentMethod;

                        // Show modal
                        document.getElementById('viewTicketModal').style.display = 'block';
                    } else {
                        alert('Error loading ticket details: ' + ticket.error);
                    }
                } catch (e) {
                    console.error('Error parsing ticket details:', e);
                    alert('Error parsing ticket details. Check console for details.');
                }
            })
            .catch(error => {
                console.error('Fetch Error:', error);
                alert('Error loading ticket details');
            });
    }

    // Setup event listeners
    function setupEventListeners() {
        // Prevent default behavior for all buttons
        document.querySelectorAll('button').forEach(button => {
            button.addEventListener('click', function (e) {
                e.preventDefault();
            });
        });

        // Modal elements
        const viewModal = document.getElementById('viewTicketModal');
        const closeButtons = document.querySelectorAll('.close-modal, .close-btn');

        // View buttons (using event delegation)
        document.getElementById('ticketTableBody').addEventListener('click', function (e) {
            const viewBtn = e.target.closest('.view-btn');
            if (viewBtn) {
                const ticketId = viewBtn.dataset.id;
                showViewModal(ticketId);
            }
        });

        // Close modals
        closeButtons.forEach(button => {
            button.addEventListener('click', function (e) {
                e.preventDefault();
                viewModal.style.display = 'none';
            });
        });

        // Close when clicking outside modal
        window.addEventListener('click', function (event) {
            if (event.target === viewModal) viewModal.style.display = 'none';
        });

        // Cinema filter change event
        document.getElementById('cinemaFilter').addEventListener('change', function (e) {
            const cinemaId = e.target.value;
            loadHallsByCinema(cinemaId);
        });

        // Apply filter button
        document.getElementById('applyFilter').addEventListener('click', function (e) {
            e.preventDefault();
            currentPage = 1; // Reset to first page when filtering
            loadTicketHistory(currentPage);
        });

        // Reset filter button
        document.getElementById('resetFilter').addEventListener('click', function (e) {
            e.preventDefault();
            resetFilters();
        });

        // Pagination buttons
        document.querySelector('.prev-btn').addEventListener('click', function (e) {
            e.preventDefault();
            goToPrevPage();
        });

        document.querySelector('.next-btn').addEventListener('click', function (e) {
            e.preventDefault();
            goToNextPage();
        });

        // Page number buttons
        document.querySelectorAll('.page-btn').forEach(button => {
            button.addEventListener('click', function (e) {
                e.preventDefault();
                currentPage = parseInt(this.textContent);
                loadTicketHistory(currentPage);
            });
        });
    }

    // Reset filters
    function resetFilters() {
        document.getElementById('dateFrom').value = '';
        document.getElementById('dateTo').value = '';
        document.getElementById('cinemaFilter').value = 'all';
        document.getElementById('hallFilter').value = 'all';
        document.getElementById('statusFilter').value = 'all';

        currentPage = 1;
        loadTicketHistory(currentPage);
    }

    // Pagination functions
    function goToPrevPage() {
        if (currentPage > 1) {
            currentPage--;
            loadTicketHistory(currentPage);
        }
    }

    function goToNextPage() {
        currentPage++;
        loadTicketHistory(currentPage);
    }

</script>

<style>
    /* Ticket History Styles */
    .ticket-history-container {
        padding: 20px;
        height: calc(100vh - 100px);
        overflow-y: auto;
    }

        .ticket-history-container::-webkit-scrollbar {
            width: 8px;
        }

        .ticket-history-container::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
        }

        .ticket-history-container::-webkit-scrollbar-thumb {
            background: var(--primary-gradient);
            border-radius: 10px;
        }



    /* Filter Section */
    .filter-section {
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        padding: 20px;
        margin-bottom: 20px;
        border: 1px solid var(--border-color);
    }
    
    .filter-header {
        display: flex;
        align-items: center;
        margin-bottom: 20px;
    }
    
    .filter-header h3 {
        margin: 0;
        color: var(--text-color);
        font-size: 18px;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    
    
    .filter-controls {
        display: flex;
        flex-wrap: wrap;
        gap: 15px;
        align-items: flex-end;
    }
    
    .filter-group {
        flex: 1;
        min-width: 180px;
    }
    
    .filter-group label {
        display: block;
        margin-bottom: 8px;
        font-size: 14px;
        color: var(--text-muted);
    }


    .filter-input {
        width: 100%;
        padding: 10px;
        background-color: var(--darker-bg);
        border: 1px solid var(--border-color);
        border-radius: var(--border-radius);
        color: var(--text-color);
        font-size: 14px;
    }
    
    .filter-input:focus {
        outline: none;
        border-color: var(--primary-red);
    }

    /* Add this to your CSS */
    #editTicketModal .modal-content {
        max-height: 80vh;
        overflow-y: auto;
    }

        #editTicketModal .modal-content::-webkit-scrollbar {
            width: 8px;
        }

        #editTicketModal .modal-content::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
        }

        #editTicketModal .modal-content::-webkit-scrollbar-thumb {
            background: var(--primary-red);
            border-radius: 10px;
        }

    #editTicketModal .modal-body {
        padding-right: 15px; /* Prevents content from being hidden behind scrollbar */
    }

    
    .filter-button {
        padding: 10px 20px;
        background: var(--primary-gradient);
        color: white;
        border: 2px solid var(--border-color);
        border-radius: var(--border-radius);
        cursor: pointer;
        font-weight: 500;
        display: flex;
        align-items: center;
        gap: 8px;
        transition: all 0.3s ease;
    }
    
    .filter-button:hover {
        opacity: 0.9;
        transform: translateY(-2px);
    }
    
    .filter-button.secondary {
        background: var(--darker-bg);
        border: 1px solid var(--border-color);
        color: var(--text-color);
    }
    
    /* Table Section */
    .ticket-table-container {
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        padding: 20px;
        border: 1px solid var(--border-color);
    }
    
    .table-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
    }
    
    .table-header h3 {
        margin: 0;
        color: var(--text-color);
        font-size: 18px;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    
    .table-actions {
        display: flex;
        gap: 10px;
    }
    
    .action-button {
        padding: 8px 15px;
        background: var(--darker-bg);
        border: 1px solid var(--border-color);
        color: var(--text-color);
        border-radius: var(--border-radius);
        cursor: pointer;
        font-size: 14px;
        display: flex;
        align-items: center;
        gap: 8px;
        transition: all 0.3s ease;
    }
    
    .action-button:hover {
        background: rgba(255, 255, 255, 0.1);
    }
    
    .table-responsive {
        overflow-x: auto;
    }
    
    .ticket-table {
        width: 100%;
        border-collapse: collapse;
    }
    
    .ticket-table th, .ticket-table td {
        padding: 12px 15px;
        text-align: left;
        border-bottom: 1px solid var(--border-color);
    }
    
    .ticket-table th {
        background-color: rgba(255, 255, 255, 0.05);
        color: var(--text-muted);
        font-weight: 500;
        font-size: 14px;
    }
    
    .ticket-table tr:hover {
        background-color: rgba(255, 255, 255, 0.03);
    }
    
    .status-badge {
        padding: 5px 10px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 500;
    }
    
    .status-badge.completed {
        background-color: rgba(6, 214, 160, 0.2);
        color: var(--primary-mint);
    }
    
    .status-badge.cancelled {
        background-color: rgba(255, 77, 77, 0.2);
        color: var(--primary-red);
    }
    
    .action-btn {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        border: none;
        background: transparent;
        color: var(--text-muted);
        cursor: pointer;
        transition: all 0.3s ease;
        display: inline-flex;
        align-items: center;
        justify-content: center;
    }
    
    .action-btn:hover {
        background: rgba(255, 255, 255, 0.1);
        color: var(--text-color);
    }
    
    .action-btn.view-btn:hover {
        color: var(--primary-blue);
    }
    
    .action-btn.edit-btn:hover {
        color: var(--primary-mint);
    }
    
    .action-btn.delete-btn:hover {
        color: var(--primary-red);
    }

    button, button[type="button"] {
        cursor: pointer;
    }

    /* Ensure all action buttons have pointer cursor */
    .action-btn, .filter-button, .pagination-btn, .modal-btn {
        cursor: pointer;
    }
    
    /* Pagination */
    .pagination-container {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 20px;
    }
    
    .pagination-info {
        color: var(--text-muted);
        font-size: 14px;
    }
    
    .pagination-controls {
        display: flex;
        gap: 5px;
    }
    
    .pagination-btn {
        width: 35px;
        height: 35px;
        border-radius: 50%;
        border: 1px solid var(--border-color);
        background: var(--darker-bg);
        color: var(--text-color);
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    
    .pagination-btn:hover:not(:disabled) {
        border-color: var(--primary-red);
    }
    
    .pagination-btn.active {
        background: var(--primary-gradient);
        border-color: transparent;
        color: white;
    }
    
    .pagination-btn:disabled {
        opacity: 0.5;
        cursor: not-allowed;
    }

    /* Fix calendar icon color for date inputs */
    input[type="date"]::-webkit-calendar-picker-indicator {
        filter: invert(1);
        opacity: 0.8;
    }
    
    input[type="date"]::-webkit-calendar-picker-indicator:hover {
        opacity: 1;
    }
    
    input[type="datetime-local"]::-webkit-calendar-picker-indicator {
        filter: invert(1);
        opacity: 0.8;
    }
    
    input[type="datetime-local"]::-webkit-calendar-picker-indicator:hover {
        opacity: 1;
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
        background-color: var(--card-bg);
        margin: 5% auto;
        border-radius: var(--border-radius);
        width: 60%;
        max-width: 700px;
        border: 1px solid var(--border-color);
        overflow: hidden;
    }
    
    .modal-content.small {
        width: 40%;
        max-width: 500px;
    }
    
    .modal-header {
        padding: 15px 20px;
        background-color: rgba(255, 255, 255, 0.05);
        border-bottom: 1px solid var(--border-color);
        display: flex;
        justify-content: space-between;
        align-items: center;
    }
    
    .modal-header h4 {
        margin: 0;
        color: var(--text-color);
    }
    
    .close-modal {
        color: var(--text-muted);
        font-size: 24px;
        font-weight: bold;
        cursor: pointer;
        transition: all 0.3s ease;
    }
    
    .close-modal:hover {
        color: var(--text-color);
    }
    
    .modal-body {
        padding: 20px;
    }
    
    .ticket-details {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 15px;
    }
    
    .detail-row {
        margin-bottom: 10px;
    }
    
    .detail-label {
        display: block;
        font-size: 14px;
        color: var(--text-muted);
        margin-bottom: 3px;
    }
    
    .detail-value {
        font-weight: 500;
    }
    
    .text-warning {
        color: var(--primary-red);
        font-size: 14px;
        margin-top: 10px;
    }
    
    .modal-footer {
        padding: 15px 20px;
        background-color: rgba(255, 255, 255, 0.05);
        border-top: 1px solid var(--border-color);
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
        display: flex;
        align-items: center;
        gap: 8px;
        transition: all 0.3s ease;
    }
    
    .modal-btn.add-btn {
        background: var(--primary-mint);
        color: white;
    }
    
    .modal-btn.save-btn {
        background: var(--primary-mint);
        color: black;
    }
    
    .modal-btn.delete-btn {
        background: var(--primary-red);
        color: white;
    }
    
    .modal-btn.close-btn {
        background: var(--darker-bg);
        border: 1px solid var(--border-color);
        color: var(--text-color);
    }
    
    .form-group {
        margin-bottom: 15px;
    }
    
    .form-group label {
        display: block;
        margin-bottom: 8px;
        font-size: 14px;
        color: var(--text-muted);
    }
    
    .form-control {
        width: 100%;
        padding: 10px;
        background-color: var(--darker-bg);
        border: 1px solid var(--border-color);
        border-radius: var(--border-radius);
        color: var(--text-color);
    }
    
    .form-control:focus {
        outline: none;
        border-color: var(--primary-red);
    }
    
    @media (max-width: 1200px) {
        .modal-content {
            width: 80%;
        }
        
        .modal-content.small {
            width: 60%;
        }
    }
    
    @media (max-width: 768px) {
        .modal-content {
            width: 95%;
            margin: 10% auto;
        }
        
        .modal-content.small {
            width: 90%;
        }
        
        .ticket-details {
            grid-template-columns: 1fr;
        }
        
        .filter-controls {
            flex-direction: column;
        }
        
        .filter-group {
            min-width: 100%;
        }
        
        .pagination-container {
            flex-direction: column;
            gap: 15px;
        }

        /* Ensure modal buttons are properly targeted */
        #editTicketModal .save-btn,
        #deleteModal .delete-btn,
        #addTicketModal .add-btn {
            padding: 8px 20px;
            border-radius: var(--border-radius);
            border: none;
            cursor: pointer;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
        }

        #editTicketModal .save-btn,
        #addTicketModal .add-btn {
            background: var(--primary-mint);
            color: white;
        }

        #deleteModal .delete-btn {
            background: var(--primary-red);
            color: white;
        }

    }
</style>
</asp:Content>

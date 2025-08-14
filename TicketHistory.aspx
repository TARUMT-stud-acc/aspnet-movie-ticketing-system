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
                <label for="hallFilter">Hall</label>
                <select id="hallFilter" class="filter-input">
                    <option value="all">All Halls</option>
                    <option value="1">Hall 1</option>
                    <option value="2">Hall 2</option>
                    <option value="3">Hall 3</option>
                    <option value="4">Hall 4</option>
                    <option value="5">Hall 5</option>
                    <option value="6">Hall 6</option>
                </select>
            </div>
            <div class="filter-group">
                <label for="statusFilter">Status</label>
                <select id="statusFilter" class="filter-input">
                    <option value="all">All Status</option>
                    <option value="completed">Completed</option>
                    <option value="cancelled">Cancelled</option>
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
            <div class="table-actions">
                <button id="addTicketBtn" class="action-button">
                    <i class="fas fa-plus"></i> Add New Ticket
                </button>
            </div>
        </div>
        <div class="table-responsive">
            <table id="ticketHistoryTable" class="ticket-table">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Movie</th>
                        <th>Hall</th>
                        <th>Seats</th>
                        <th>Show Time</th>
                        <th>Payment</th>
                        <th>Payment Mode</th>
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
                    <span class="detail-label">Movie:</span>
                    <span class="detail-value" id="viewMovie"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Hall:</span>
                    <span class="detail-value" id="viewHall"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Date & Time:</span>
                    <span class="detail-value" id="viewDateTime"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Seats:</span>
                    <span class="detail-value" id="viewSeats"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Total Payment:</span>
                    <span class="detail-value" id="viewPayment"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Payment Method:</span>
                    <span class="detail-value" id="viewPaymentMode"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Booking Date:</span>
                    <span class="detail-value" id="viewBookingDate"></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Status:</span>
                    <span class="detail-value" id="viewStatus"></span>
                </div>
            </div>
        </div>
        <div class="modal-footer">
            <button class="modal-btn close-btn">Close</button>
        </div>
    </div>
</div>

<!-- Edit Ticket Modal -->
<div id="editTicketModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h4>Edit Ticket - <span id="editOrderId"></span></h4>
            <span class="close-modal">&times;</span>
        </div>
        <div class="modal-body">
            <div class="form-group">
                <label for="editMovie">Movie</label>
                <select id="editMovie" class="form-control">
                    <option value="Avengers: Endgame">Avengers: Endgame</option>
                    <option value="Spider-Man: No Way Home">Spider-Man: No Way Home</option>
                    <option value="Top Gun: Maverick">Top Gun: Maverick</option>
                    <option value="Barbie">Barbie</option>
                    <option value="Dune: Part Two">Dune: Part Two</option>
                </select>
            </div>
            <div class="form-group">
                <label for="editHall">Hall</label>
                <select id="editHall" class="form-control">
                    <option value="Hall 1">Hall 1</option>
                    <option value="Hall 2">Hall 2</option>
                    <option value="Hall 3">Hall 3</option>
                    <option value="Hall 4">Hall 4</option>
                    <option value="Hall 5">Hall 5</option>
                    <option value="Hall 6">Hall 6</option>
                </select>
            </div>
            <div class="form-group">
                <label for="editShowtime">Show Time</label>
                <input type="datetime-local" id="editShowtime" class="form-control">
            </div>
            <div class="form-group">
                <label for="editSeats">Seats</label>
                <input type="text" id="editSeats" class="form-control">
            </div>
            <div class="form-group">
                <label for="editPayment">Payment (RM)</label>
                <input type="number" id="editPayment" class="form-control" step="0.01">
            </div>
            <div class="form-group">
                <label for="editPaymentMode">Payment Mode</label>
                <select id="editPaymentMode" class="form-control">
                    <option value="Credit Card">Credit Card</option>
                    <option value="Online Banking">Online Banking</option>
                    <option value="Cash">Cash</option>
                    <option value="E-Wallet">E-Wallet</option>
                </select>
            </div>
            <div class="form-group">
                <label for="editStatus">Status</label>
                <select id="editStatus" class="form-control">
                    <option value="completed">Completed</option>
                    <option value="cancelled">Cancelled</option>
                </select>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="modal-btn save-btn"><i class="fas fa-save"></i> Save Changes</button>
            <button type="button" class="modal-btn close-btn">Cancel</button>
        </div>
    </div>
</div>

<!-- Add New Ticket Modal -->
<div id="addTicketModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h4>Add New Ticket</h4>
            <span class="close-modal">&times;</span>
        </div>
        <div class="modal-body">
            <div class="form-group">
                <label for="newMovie">Movie</label>
                <select id="newMovie" class="form-control">
                    <option value="Avengers: Endgame">Avengers: Endgame</option>
                    <option value="Spider-Man: No Way Home">Spider-Man: No Way Home</option>
                    <option value="Top Gun: Maverick">Top Gun: Maverick</option>
                    <option value="Barbie">Barbie</option>
                    <option value="Dune: Part Two">Dune: Part Two</option>
                </select>
            </div>
            <div class="form-group">
                <label for="newHall">Hall</label>
                <select id="newHall" class="form-control">
                    <option value="Hall 1">Hall 1</option>
                    <option value="Hall 2">Hall 2</option>
                    <option value="Hall 3">Hall 3</option>
                    <option value="Hall 4">Hall 4</option>
                    <option value="Hall 5">Hall 5</option>
                    <option value="Hall 6">Hall 6</option>
                </select>
            </div>
            <div class="form-group">
                <label for="newShowtime">Show Time</label>
                <input type="datetime-local" id="newShowtime" class="form-control">
            </div>
            <div class="form-group">
                <label for="newSeats">Seats</label>
                <input type="text" id="newSeats" class="form-control" placeholder="e.g., A1, A2, B3">
            </div>
            <div class="form-group">
                <label for="newPayment">Payment (RM)</label>
                <input type="number" id="newPayment" class="form-control" step="0.01">
            </div>
            <div class="form-group">
                <label for="newPaymentMode">Payment Mode</label>
                <select id="newPaymentMode" class="form-control">
                    <option value="Credit Card">Credit Card</option>
                    <option value="Online Banking">Online Banking</option>
                    <option value="Cash">Cash</option>
                    <option value="E-Wallet">E-Wallet</option>
                </select>
            </div>
            <div class="form-group">
                <label for="newStatus">Status</label>
                <select id="newStatus" class="form-control">
                    <option value="completed">Completed</option>
                    <option value="cancelled">Cancelled</option>
                </select>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="modal-btn add-btn"><i class="fas fa-plus"></i> Add Ticket</button>
            <button type="button" class="modal-btn delete-btn"><i class="fas fa-trash"></i> Delete</button>
        </div>
    </div>
</div>

<!-- Delete Confirmation Modal -->
<div id="deleteModal" class="modal">
    <div class="modal-content small">
        <div class="modal-header">
            <h4>Confirm Deletion</h4>
            <span class="close-modal">&times;</span>
        </div>
        <div class="modal-body">
            <p>Are you sure you want to delete this ticket?</p>
            <p class="text-warning">This action cannot be undone.</p>
        </div>
        <div class="modal-footer">
            <button class="modal-btn delete-btn"><i class="fas fa-trash"></i> Delete</button>
            <button class="modal-btn close-btn">Cancel</button>
        </div>
    </div>
</div>

<script>
    // Ticket Data (hardcoded for 5 pages)
    const ticketData = [
        // Page 1
        [
            {
                id: "ORD-1001", movie: "Avengers: Endgame", hall: "Hall 1", seats: "D5, D6, D7",
                showtime: "2023-06-15T15:00", payment: 45.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-06-14T14:15"
            },
            {
                id: "ORD-1002", movie: "Spider-Man: No Way Home", hall: "Hall 3", seats: "F12, F13",
                showtime: "2023-06-15T18:30", payment: 30.00, paymentMode: "Online Banking",
                status: "completed", bookingDate: "2023-06-14T10:45"
            },
            {
                id: "ORD-1003", movie: "Top Gun: Maverick", hall: "Hall 4", seats: "G8, G9",
                showtime: "2023-06-16T21:00", payment: 30.00, paymentMode: "Credit Card",
                status: "cancelled", bookingDate: "2023-06-15T09:30"
            },
            {
                id: "ORD-1004", movie: "Barbie", hall: "Hall 6", seats: "A3, A4",
                showtime: "2023-06-17T14:15", payment: 25.00, paymentMode: "Cash",
                status: "completed", bookingDate: "2023-06-16T16:20"
            },
            {
                id: "ORD-1005", movie: "Dune: Part Two", hall: "Hall 5", seats: "B7, B8",
                showtime: "2023-06-18T19:45", payment: 35.00, paymentMode: "E-Wallet",
                status: "completed", bookingDate: "2023-06-17T11:10"
            }
        ],
        // Page 2
        [
            {
                id: "ORD-1006", movie: "Mission Impossible", hall: "Hall 1", seats: "C4, C5",
                showtime: "2023-06-19T13:30", payment: 30.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-06-18T15:45"
            },
            {
                id: "ORD-1007", movie: "Transformers", hall: "Hall 2", seats: "E10, E11",
                showtime: "2023-06-20T16:45", payment: 35.00, paymentMode: "Online Banking",
                status: "completed", bookingDate: "2023-06-19T12:30"
            },
            {
                id: "ORD-1008", movie: "Fast X", hall: "Hall 3", seats: "G6, G7",
                showtime: "2023-06-21T20:15", payment: 40.00, paymentMode: "Credit Card",
                status: "cancelled", bookingDate: "2023-06-20T14:20"
            },
            {
                id: "ORD-1009", movie: "The Little Mermaid", hall: "Hall 4", seats: "A1, A2",
                showtime: "2023-06-22T15:30", payment: 25.00, paymentMode: "Cash",
                status: "completed", bookingDate: "2023-06-21T10:15"
            },
            {
                id: "ORD-1010", movie: "John Wick 4", hall: "Hall 5", seats: "D8, D9",
                showtime: "2023-06-23T18:00", payment: 45.00, paymentMode: "E-Wallet",
                status: "completed", bookingDate: "2023-06-22T13:40"
            }
        ],
        // Page 3
        [
            {
                id: "ORD-1011", movie: "Guardians 3", hall: "Hall 1", seats: "F3, F4",
                showtime: "2023-06-24T14:45", payment: 35.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-06-23T16:25"
            },
            {
                id: "ORD-1012", movie: "Ant-Man 3", hall: "Hall 2", seats: "B5, B6",
                showtime: "2023-06-25T17:30", payment: 30.00, paymentMode: "Online Banking",
                status: "completed", bookingDate: "2023-06-24T11:50"
            },
            {
                id: "ORD-1013", movie: "Super Mario Bros", hall: "Hall 3", seats: "C7, C8",
                showtime: "2023-06-26T19:15", payment: 25.00, paymentMode: "Cash",
                status: "cancelled", bookingDate: "2023-06-25T15:10"
            },
            {
                id: "ORD-1014", movie: "Oppenheimer", hall: "Hall 4", seats: "E12, E13",
                showtime: "2023-06-27T21:30", payment: 50.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-06-26T12:45"
            },
            {
                id: "ORD-1015", movie: "Elemental", hall: "Hall 5", seats: "G1, G2",
                showtime: "2023-06-28T16:00", payment: 30.00, paymentMode: "E-Wallet",
                status: "completed", bookingDate: "2023-06-27T14:20"
            }
        ],
        // Page 4
        [
            {
                id: "ORD-1016", movie: "Indiana Jones", hall: "Hall 1", seats: "A5, A6",
                showtime: "2023-06-29T15:45", payment: 40.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-06-28T17:30"
            },
            {
                id: "ORD-1017", movie: "The Flash", hall: "Hall 2", seats: "D10, D11",
                showtime: "2023-06-30T18:30", payment: 35.00, paymentMode: "Online Banking",
                status: "completed", bookingDate: "2023-06-29T13:15"
            },
            {
                id: "ORD-1018", movie: "X", hall: "Hall 3", seats: "F7, F8",
                showtime: "2023-07-01T20:45", payment: 30.00, paymentMode: "Cash",
                status: "cancelled", bookingDate: "2023-06-30T16:40"
            },
            {
                id: "ORD-1019", movie: "Avatar", hall: "Hall 4", seats: "B3, B4",
                showtime: "2023-07-02T14:15", payment: 45.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-07-01T11:25"
            },
            {
                id: "ORD-1020", movie: "Ranjhnaa", hall: "Hall 5", seats: "E5, E6",
                showtime: "2023-07-03T17:00", payment: 30.00, paymentMode: "E-Wallet",
                status: "completed", bookingDate: "2023-07-02T15:50"
            }
        ],
        // Page 5
        [
            {
                id: "ORD-1021", movie: "Ra One", hall: "Hall 1", seats: "G10, G11",
                showtime: "2023-07-04T19:30", payment: 35.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-07-03T18:15"
            },
            {
                id: "ORD-1022", movie: "Sultan", hall: "Hall 2", seats: "C12, C13",
                showtime: "2023-07-05T16:45", payment: 30.00, paymentMode: "Online Banking",
                status: "completed", bookingDate: "2023-07-04T12:40"
            },
            {
                id: "ORD-1023", movie: "American Heist", hall: "Hall 3", seats: "A7, A8",
                showtime: "2023-07-06T21:15", payment: 25.00, paymentMode: "Cash",
                status: "cancelled", bookingDate: "2023-07-05T17:30"
            },
            {
                id: "ORD-1024", movie: "Cleaning", hall: "Hall 4", seats: "D1, D2",
                showtime: "2023-07-07T15:00", payment: 20.00, paymentMode: "Credit Card",
                status: "completed", bookingDate: "2023-07-06T13:45"
            },
            {
                id: "ORD-1025", movie: "Maintenance", hall: "Hall 5", seats: "F5, F6",
                showtime: "2023-07-08T18:30", payment: 0.00, paymentMode: "N/A",
                status: "cancelled", bookingDate: "2023-07-07T16:20"
            }
        ]
    ];

    // Current page and filtered data
    let currentPage = 1;
    let filteredData = [];
    let currentTicketId = null;

    // Initialize the page
    document.addEventListener('DOMContentLoaded', function () {
        // Initialize with all data
        filteredData = ticketData.flat();
        renderTable(currentPage);
        setupEventListeners();
    });

    // Render table with pagination
    function renderTable(page) {
        const itemsPerPage = 5;
        const startIdx = (page - 1) * itemsPerPage;
        const endIdx = startIdx + itemsPerPage;
        const pageData = filteredData.slice(startIdx, endIdx);

        const tableBody = document.getElementById('ticketTableBody');
        tableBody.innerHTML = '';

        pageData.forEach(ticket => {
            const row = document.createElement('tr');

            // Format show time
            const showDate = new Date(ticket.showtime);
            const showTimeStr = showDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
                ', ' + showDate.toLocaleDateString('en-US', { day: 'numeric', month: 'short' });

            // Status badge
            const statusClass = ticket.status === 'completed' ? 'completed' : 'cancelled';
            const statusText = ticket.status === 'completed' ? 'Completed' : 'Cancelled';

            row.innerHTML = `
                <td>${ticket.id}</td>
                <td>${ticket.movie}</td>
                <td>${ticket.hall}</td>
                <td>${ticket.seats}</td>
                <td>${showTimeStr}</td>
                <td>RM ${ticket.payment.toFixed(2)}</td>
                <td>${ticket.paymentMode}</td>
                <td><span class="status-badge ${statusClass}">${statusText}</span></td>
                <td>
                    <button type="button" class="action-btn view-btn" data-id="${ticket.id}"><i class="fas fa-eye"></i></button>
                    <button type="button" class="action-btn edit-btn" data-id="${ticket.id}"><i class="fas fa-edit"></i></button>
                    <button type="button" class="action-btn delete-btn" data-id="${ticket.id}"><i class="fas fa-trash"></i></button>
                </td>
            `;

            tableBody.appendChild(row);
        });

        // Update pagination info
        updatePaginationInfo();
    }

    // Update pagination information
    function updatePaginationInfo() {
        const totalItems = filteredData.length;
        const itemsPerPage = 5;
        const startItem = ((currentPage - 1) * itemsPerPage) + 1;
        const endItem = Math.min(currentPage * itemsPerPage, totalItems);

        document.getElementById('paginationInfo').textContent =
            `Showing ${startItem} to ${endItem} of ${totalItems} entries`;

        // Update pagination buttons
        const totalPages = Math.ceil(totalItems / itemsPerPage);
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
        document.querySelector('.next-btn').disabled = currentPage === totalPages;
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
        const editModal = document.getElementById('editTicketModal');
        const addModal = document.getElementById('addTicketModal');
        const deleteModal = document.getElementById('deleteModal');
        const closeButtons = document.querySelectorAll('.close-modal, .close-btn');

        // View buttons (using event delegation)
        document.getElementById('ticketTableBody').addEventListener('click', function (e) {
            const viewBtn = e.target.closest('.view-btn');
            const editBtn = e.target.closest('.edit-btn');
            const deleteBtn = e.target.closest('.delete-btn');

            if (viewBtn) {
                const ticketId = viewBtn.dataset.id;
                showViewModal(ticketId);
            }

            if (editBtn) {
                const ticketId = editBtn.dataset.id;
                showEditModal(ticketId);
            }

            if (deleteBtn) {
                const ticketId = deleteBtn.dataset.id;
                showDeleteModal(ticketId);
            }
        });

        // Add new ticket button
        document.getElementById('addTicketBtn').addEventListener('click', function (e) {
            e.preventDefault();
            document.getElementById('addTicketModal').style.display = 'block';
            // Set default values
            document.getElementById('newShowtime').value = new Date().toISOString().slice(0, 16);
            document.getElementById('newPayment').value = '0.00';
        });

        // Add ticket form submission
        document.querySelector('#addTicketModal .add-btn').addEventListener('click', function (e) {
            e.preventDefault();
            addNewTicket();
        });

        // Close modals
        closeButtons.forEach(button => {
            button.addEventListener('click', function (e) {
                e.preventDefault();
                viewModal.style.display = 'none';
                editModal.style.display = 'none';
                addModal.style.display = 'none';
                deleteModal.style.display = 'none';
            });
        });

        // Close when clicking outside modal
        window.addEventListener('click', function (event) {
            if (event.target === viewModal) viewModal.style.display = 'none';
            if (event.target === editModal) editModal.style.display = 'none';
            if (event.target === addModal) addModal.style.display = 'none';
            if (event.target === deleteModal) deleteModal.style.display = 'none';
        });

        // Filter button
        document.getElementById('applyFilter').addEventListener('click', function (e) {
            e.preventDefault();
            applyFilters();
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
                renderTable(currentPage);
            });
        });

        // Edit and delete buttons
        document.querySelector('#editTicketModal .save-btn').addEventListener('click', function (e) {
            e.preventDefault();
            saveTicketChanges();
        });

        document.querySelector('#deleteModal .delete-btn').addEventListener('click', function (e) {
            e.preventDefault();
            deleteTicket();
        });
    }
    // Add new ticket
    function addNewTicket() {
        // Get form values
        const movie = document.getElementById('newMovie').value;
        const hall = document.getElementById('newHall').value;
        const showtime = document.getElementById('newShowtime').value;
        const seats = document.getElementById('newSeats').value;
        const payment = parseFloat(document.getElementById('newPayment').value) || 0;
        const paymentMode = document.getElementById('newPaymentMode').value;
        const status = document.getElementById('newStatus').value;

        // Generate a new order ID
        const lastId = filteredData.reduce((max, ticket) => {
            const num = parseInt(ticket.id.split('-')[1]);
            return num > max ? num : max;
        }, 0);
        const newId = `ORD-${lastId + 1}`;

        // Create new ticket
        const newTicket = {
            id: newId,
            movie,
            hall,
            seats,
            showtime,
            payment,
            paymentMode,
            status,
            bookingDate: new Date().toISOString()
        };

        // Add to filtered data
        filteredData.unshift(newTicket);

        // Add to the first page of ticketData
        if (ticketData.length === 0) {
            ticketData.push([]);
        }
        ticketData[0].unshift(newTicket);

        // If first page has more than 5 items, move the last item to the second page
        if (ticketData[0].length > 5) {
            const movedItem = ticketData[0].pop();
            if (ticketData.length < 2) {
                ticketData.push([]);
            }
            ticketData[1].unshift(movedItem);
        }

        // Reset to first page
        currentPage = 1;
        renderTable(currentPage);

        // Close modal
        document.getElementById('addTicketModal').style.display = 'none';

        // Show success message
        alert('Ticket added successfully!');
    }
    // Show view modal with ticket details
    function showViewModal(ticketId) {
        const ticket = filteredData.find(t => t.id === ticketId);
        if (!ticket) return;

        // Format dates
        const showDate = new Date(ticket.showtime);
        const bookingDate = new Date(ticket.bookingDate);

        const showTimeStr = showDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
            ', ' + showDate.toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' });

        const bookingTimeStr = bookingDate.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' }) +
            ', ' + bookingDate.toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' });

        // Status badge
        const statusClass = ticket.status === 'completed' ? 'completed' : 'cancelled';
        const statusText = ticket.status === 'completed' ? 'Completed' : 'Cancelled';

        // Update modal content
        document.getElementById('viewOrderId').textContent = ticket.id;
        document.getElementById('viewMovie').textContent = ticket.movie;
        document.getElementById('viewHall').textContent = ticket.hall;
        document.getElementById('viewDateTime').textContent = showTimeStr;
        document.getElementById('viewSeats').textContent = ticket.seats;
        document.getElementById('viewPayment').textContent = `RM ${ticket.payment.toFixed(2)}`;
        document.getElementById('viewPaymentMode').textContent = ticket.paymentMode;
        document.getElementById('viewBookingDate').textContent = bookingTimeStr;
        document.getElementById('viewStatus').innerHTML = `<span class="status-badge ${statusClass}">${statusText}</span>`;

        // Show modal
        const modal = document.getElementById('viewTicketModal');
        modal.style.display = 'block';

        // Prevent modal from closing immediately
        setTimeout(() => {
            modal.style.display = 'block';
        }, 10);
    }

    // Show edit modal with ticket details
    function showEditModal(ticketId) {
        const ticket = filteredData.find(t => t.id === ticketId);
        if (!ticket) return;

        currentTicketId = ticketId;

        // Format showtime for datetime-local input
        const showDate = new Date(ticket.showtime);
        const showTimeStr = showDate.toISOString().slice(0, 16);

        // Update form fields
        document.getElementById('editOrderId').textContent = ticket.id;
        document.getElementById('editMovie').value = ticket.movie;
        document.getElementById('editHall').value = ticket.hall;
        document.getElementById('editShowtime').value = showTimeStr;
        document.getElementById('editSeats').value = ticket.seats;
        document.getElementById('editPayment').value = ticket.payment;
        document.getElementById('editPaymentMode').value = ticket.paymentMode;
        document.getElementById('editStatus').value = ticket.status;

        // Show modal
        document.getElementById('editTicketModal').style.display = 'block';
    }

    // Save changes from edit modal
    function saveTicketChanges() {
        if (!currentTicketId) return;

        // Find the ticket in filteredData
        const ticketIndex = filteredData.findIndex(t => t.id === currentTicketId);
        if (ticketIndex === -1) return;

        // Get form values
        const movie = document.getElementById('editMovie').value;
        const hall = document.getElementById('editHall').value;
        const showtime = document.getElementById('editShowtime').value;
        const seats = document.getElementById('editSeats').value;
        const payment = parseFloat(document.getElementById('editPayment').value);
        const paymentMode = document.getElementById('editPaymentMode').value;
        const status = document.getElementById('editStatus').value;

        // Update the ticket
        filteredData[ticketIndex] = {
            ...filteredData[ticketIndex],
            movie,
            hall,
            showtime,
            seats,
            payment,
            paymentMode,
            status
        };

        // Update in the original ticketData (find and update)
        for (let page of ticketData) {
            for (let i = 0; i < page.length; i++) {
                if (page[i].id === currentTicketId) {
                    page[i] = filteredData[ticketIndex];
                    break;
                }
            }
        }

        // Re-render table
        renderTable(currentPage);

        // Close modal
        document.getElementById('editTicketModal').style.display = 'none';
        currentTicketId = null;

        // Show success message
        alert('Ticket updated successfully!');
    }
    // Show delete confirmation modal
    function showDeleteModal(ticketId) {
        currentTicketId = ticketId;
        document.getElementById('deleteModal').style.display = 'block';
    }

    // Delete ticket
    function deleteTicket() {
        if (!currentTicketId) return;

        // Remove from filteredData
        filteredData = filteredData.filter(t => t.id !== currentTicketId);

        // Remove from the original ticketData (find and remove)
        for (let page of ticketData) {
            const index = page.findIndex(t => t.id === currentTicketId);
            if (index !== -1) {
                page.splice(index, 1);
                break;
            }
        }

        // Adjust current page if needed
        const totalPages = Math.ceil(filteredData.length / 5);
        if (currentPage > totalPages && totalPages > 0) {
            currentPage = totalPages;
        } else if (totalPages === 0) {
            currentPage = 1;
            filteredData = []; // Ensure filteredData is empty if no tickets left
        }

        // Re-render table
        renderTable(currentPage);

        // Close modal
        document.getElementById('deleteModal').style.display = 'none';
        currentTicketId = null;

        // Show success message
        alert('Ticket deleted successfully!');
    }

    // Apply filters
    function applyFilters() {
        const dateFrom = document.getElementById('dateFrom').value;
        const dateTo = document.getElementById('dateTo').value;
        const hall = document.getElementById('hallFilter').value;
        const status = document.getElementById('statusFilter').value;

        // Reset to first page
        currentPage = 1;

        // Filter the data
        filteredData = ticketData.flat().filter(ticket => {
            const showDate = new Date(ticket.showtime);
            const showDateStr = showDate.toISOString().split('T')[0];

            // Check date filters
            let dateMatch = true;
            if (dateFrom) {
                dateMatch = dateMatch && showDateStr >= dateFrom;
            }
            if (dateTo) {
                dateMatch = dateMatch && showDateStr <= dateTo;
            }

            // Check hall filter
            const hallMatch = hall === 'all' || ticket.hall === `Hall ${hall}`;

            // Check status filter
            const statusMatch = status === 'all' || ticket.status === status;

            return dateMatch && hallMatch && statusMatch;
        });

        // Re-render table
        renderTable(currentPage);
    }

    // Reset filters
    function resetFilters() {
        document.getElementById('dateFrom').value = '';
        document.getElementById('dateTo').value = '';
        document.getElementById('hallFilter').value = 'all';
        document.getElementById('statusFilter').value = 'all';

        // Reset to first page with all data
        currentPage = 1;
        filteredData = ticketData.flat();
        renderTable(currentPage);
    }

    // Pagination functions
    function goToPrevPage() {
        if (currentPage > 1) {
            currentPage--;
            renderTable(currentPage);
        }
    }

    function goToNextPage() {
        const totalPages = Math.ceil(filteredData.length / 5);
        if (currentPage < totalPages) {
            currentPage++;
            renderTable(currentPage);
        }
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
    
    .filter-header i {
        color: var(--primary-red);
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
        border: none;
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
    
    .table-header i {
        color: var(--primary-red);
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

    /* Add this to your CSS */
    button, button[type="button"] {
        -webkit-appearance: none;
        -moz-appearance: none;
        appearance: none;
        background: none;
        border: none;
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
        color: white;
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

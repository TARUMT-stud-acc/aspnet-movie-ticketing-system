<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MovieTicketingSystem.Dashboard" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    Dashboard
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
    
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
        <div class="dashboard-container">

    <!-- Dashboard title -->
    <div class="page-title-container">
        <h1 class="page-title">Dashboard</h1>
    </div>
    <!-- Stats Cards -->
    <div class="stats-grid">
        <div class="stat-card" style="background: linear-gradient(135deg, #ff5b66, #ff8c49);">
            <div class="stat-icon">             <i class="fas fa-film"></i>
            </div>
            <div class="stat-content">
                <h3 class="stat-number" id="totalShows">27</h3>
                <p class="stat-label">Today's Total Shows</p>
            </div>
        </div>
        
        <div class="stat-card" style="background: linear-gradient(135deg, #3a86ff, #8338ec);">
            <div class="stat-icon">
                <i class="fas fa-ticket-alt"></i>
            </div>
            <div class="stat-content">
                <h3 class="stat-number" id="totalOrders">184</h3>
                <p class="stat-label">Total Orders</p>
            </div>
        </div>
        
        <div class="stat-card" style="background: linear-gradient(135deg, #8338ec, #06d6a0);">
            <div class="stat-icon">
                <i class="fas fa-couch"></i>
            </div>
            <div class="stat-content">
                <h3 class="stat-number" id="totalSeats">642</h3>
                <p class="stat-label">Total Seats Booked</p>
            </div>
        </div>
        
        <div class="stat-card" style="background: linear-gradient(135deg, #06d6a0, #3a86ff);">
            <div class="stat-icon">
                <i class="fas fa-money-bill-wave"></i>
            </div>
            <div class="stat-content">
                <h3 class="stat-number" id="totalRevenue">RM 12,458</h3>
                <p class="stat-label">Total Revenue</p>
            </div>
        </div>
    </div>

    <!-- Main Content Grid -->
    <div class="content-grid">
        <!-- Left Column -->
        <div class="left-column">
            <!-- Most Booked Shows Chart -->
            <div class="chart-card">
                <div class="chart-header">
                    <h3><i class="fas fa-film"></i> Total Shows by Movie</h3>
                    <div class="location-filter">
                        <div class="select-wrapper">
                            <select id="locationSelect" onchange="updateLocation()">
                                <!-- Options will be populated from database -->
                            </select>
                            <div class="select-arrow">
                                <i class="fas fa-chevron-down"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="chart-container">
                    <canvas id="bookingsChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Right Column -->
        <div class="right-column">
            <!-- Current Running Shows -->
            <div class="shows-card">
                <div class="shows-header">
                    <h3><i class="fas fa-play-circle"></i> Current Running Shows</h3>
                    <div class="shows-filter">
                        <div class="select-wrapper">
                            <select id="showsFilter" onchange="filterRunningShows()">
                                <option value="all">All Movies</option>
                                <!-- Options will be populated from database -->
                            </select>
                            <div class="select-arrow">
                                <i class="fas fa-chevron-down"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="shows-list" id="runningShowsList">
                    <!-- Shows will be populated by JavaScript -->
                </div>
            </div>
        </div>
    </div>

    <!-- Hall Status -->
    <div class="hall-status">
        <h3><i class="fas fa-info-circle"></i> Current Status</h3>
        <div class="hall-grid" id="hallStatusGrid">
            <!-- Halls will be populated by JavaScript -->
        </div>
    </div>
</div>

<!-- Chart.js Library -->
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    let bookingsChart;
    let currentCinemaId = 1; // Default cinema ID

    // Initialize the page
    document.addEventListener('DOMContentLoaded', function () {
        loadCinemas();
    });

    // Load cinemas from database
    function loadCinemas() {
        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetCinemas",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                try {
                    const cinemas = JSON.parse(response.d);
                    if (cinemas.error) {
                        console.error('Error loading cinemas:', cinemas.error);
                        showError('Failed to load cinemas: ' + cinemas.error);
                        return;
                    }

                    const locationSelect = document.getElementById('locationSelect');
                    locationSelect.innerHTML = '';

                    cinemas.forEach(cinema => {
                        const option = document.createElement('option');
                        option.value = cinema.cinemaId;
                        option.textContent = cinema.name;
                        locationSelect.appendChild(option);
                    });

                    if (cinemas.length > 0) {
                        currentCinemaId = cinemas[0].cinemaId;
                        initChart();
                        loadDashboardData();
                    } else {
                        showError('No cinemas found in database');
                    }
                } catch (e) {
                    console.error('Error parsing cinema data:', e);
                    showError('Error loading cinema data');
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading cinemas:', error);
                showError('Network error loading cinemas');
            }
        });
    }

    // Initialize chart
    function initChart() {
        const ctx = document.getElementById('bookingsChart').getContext('2d');
        bookingsChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: [],
                datasets: [{
                    label: 'Total Shows',
                    data: [],
                    backgroundColor: '#ff5b66',
                    borderColor: '#ff5b66',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        grid: {
                            color: 'rgba(255, 255, 255, 0.1)'
                        },
                        ticks: {
                            color: 'rgba(255, 255, 255, 0.7)',
                            stepSize: 1
                        }
                    },
                    x: {
                        grid: {
                            display: false
                        },
                        ticks: {
                            color: 'rgba(255, 255, 255, 0.7)',
                            maxRotation: 45,
                            minRotation: 45
                        }
                    }
                },
                plugins: {
                    legend: {
                        display: false
                    },
                    tooltip: {
                        callbacks: {
                            title: function (context) {
                                return context[0].label;
                            },
                            label: function (context) {
                                return 'Shows: ' + context.parsed.y;
                            }
                        }
                    }
                }
            }
        });
    }

    // Update all data based on cinema selection
    function updateLocation() {
        const cinemaId = document.getElementById('locationSelect').value;
        currentCinemaId = parseInt(cinemaId);
        loadDashboardData();

        // Reset filter to "All"
        document.getElementById('showsFilter').value = 'all';
    }

    // Load all dashboard data
    function loadDashboardData() {
        if (!currentCinemaId) {
            showError('No cinema selected');
            return;
        }

        loadStats();
        loadMovieShows();
        loadAvailableGenres();
        loadRunningShows('all');
        loadHallStatus();
    }

    // Load dashboard statistics
    function loadStats() {
        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetDashboardStats",
            data: JSON.stringify({ cinemaId: currentCinemaId }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                try {
                    const dashboardStats = JSON.parse(response.d);
                    if (dashboardStats.error) {
                        console.error('Error loading stats:', dashboardStats.error);
                        showError('Failed to load statistics: ' + dashboardStats.error);
                        return;
                    }

                    // Update stats display with proper number formatting
                    document.getElementById('totalShows').textContent = dashboardStats.totalShows || 0;
                    document.getElementById('totalOrders').textContent = dashboardStats.totalOrders || 0;
                    document.getElementById('totalSeats').textContent = dashboardStats.totalSeats || 0;

                    const revenue = parseFloat(dashboardStats.totalRevenue) || 0;
                    document.getElementById('totalRevenue').textContent = 'RM ' + revenue.toLocaleString('en-US', {
                        minimumFractionDigits: 2,
                        maximumFractionDigits: 2
                    });
                } catch (e) {
                    console.error('Error parsing stats data:', e);
                    showError('Error processing statistics data');
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading stats:', error);
                showError('Network error loading statistics');
            }
        });
    }

    // Load movie show counts for chart
    function loadMovieShows() {
        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetMovieShowCounts",
            data: JSON.stringify({ cinemaId: currentCinemaId }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                try {
                    const movieShows = JSON.parse(response.d);
                    if (movieShows.error) {
                        console.error('Error loading movie shows:', movieShows.error);
                        showError('Failed to load movie shows: ' + movieShows.error);
                        return;
                    }

                    // Update chart
                    const labels = movieShows.map(item => item.title);
                    const chartData = movieShows.map(item => item.showCount);

                    bookingsChart.data.labels = labels;
                    bookingsChart.data.datasets[0].data = chartData;
                    bookingsChart.update();

                    if (movieShows.length === 0) {
                        // Show message when no data
                        bookingsChart.data.labels = ['No Data'];
                        bookingsChart.data.datasets[0].data = [0];
                        bookingsChart.update();
                    }
                } catch (e) {
                    console.error('Error parsing movie shows data:', e);
                    showError('Error processing movie shows data');
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading movie shows:', error);
                showError('Network error loading movie shows');
            }
        });
    }

    // Load available genres for filtering
    function loadAvailableGenres() {
        console.log('Loading available genres for cinema:', currentCinemaId);

        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetAvailableGenres",
            data: JSON.stringify({ cinemaId: currentCinemaId }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                console.log('Genres response:', response);
                try {
                    const genres = JSON.parse(response.d);
                    if (genres.error) {
                        console.error('Error loading genres:', genres.error);
                        return;
                    }

                    const genreSelect = document.getElementById('showsFilter');
                    if (!genreSelect) {
                        console.error('showsFilter element not found');
                        return;
                    }

                    // Keep "All Movies" option and clear others
                    genreSelect.innerHTML = '<option value="all">All Movies</option>';

                    // Add genres from database
                    genres.forEach(genre => {
                        const option = document.createElement('option');
                        option.value = genre.toLowerCase();
                        option.textContent = genre;
                        genreSelect.appendChild(option);
                    });

                    console.log('Loaded genres:', genres);
                } catch (e) {
                    console.error('Error parsing genres data:', e, 'Response:', response);
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading genres:', error, 'Status:', status);
            }
        });
    }

    // Load running shows
    function loadRunningShows(genre) {
        if (typeof genre === 'undefined') genre = 'all';

        console.log('Loading running shows for cinema:', currentCinemaId, 'genre:', genre);

        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetRunningShows",
            data: JSON.stringify({ cinemaId: currentCinemaId, genre: genre }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                console.log('Running shows response:', response);
                try {
                    const shows = JSON.parse(response.d);
                    if (shows.error) {
                        console.error('Error loading running shows:', shows.error);
                        showError('Failed to load running shows: ' + shows.error);
                        return;
                    }

                    console.log('Parsed shows data:', shows);
                    updateShowsList(shows);
                } catch (e) {
                    console.error('Error parsing running shows data:', e, 'Response:', response);
                    showError('Error processing running shows data');
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading running shows:', error, 'Status:', status, 'Response:', xhr.responseText);
                showError('Network error loading running shows');
            }
        });
    }

    // Load hall status
    function loadHallStatus() {
        $.ajax({
            type: "POST",
            url: "Dashboard.aspx/GetHallStatus",
            data: JSON.stringify({ cinemaId: currentCinemaId }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                try {
                    const halls = JSON.parse(response.d);
                    if (halls.error) {
                        console.error('Error loading hall status:', halls.error);
                        showError('Failed to load hall status: ' + halls.error);
                        return;
                    }

                    updateHallsStatus(halls);
                } catch (e) {
                    console.error('Error parsing hall status data:', e);
                    showError('Error processing hall status data');
                }
            },
            error: function (xhr, status, error) {
                console.error('AJAX Error loading hall status:', error);
                showError('Network error loading hall status');
            }
        });
    }

    // Update running shows list
    function updateShowsList(shows) {
        const showsList = document.getElementById('runningShowsList');
        console.log('Updating shows list with:', shows);

        if (!showsList) {
            console.error('runningShowsList element not found');
            return;
        }

        showsList.innerHTML = '';

        if (!shows || shows.length === 0) {
            showsList.innerHTML = '<div class="no-shows"><i class="fas fa-info-circle"></i> No shows found for selected criteria</div>';
            return;
        }

        shows.forEach(show => {
            const showItem = document.createElement('div');
            showItem.className = 'show-item';

            // Handle image path more robustly
            let imageSrc = '/Image/default-movie.jpg'; // Default fallback
            if (show.image && show.image.trim() !== '') {
                imageSrc = show.image;
            }

            showItem.innerHTML = `
            <div class="show-poster">
                <img src="${imageSrc}" alt="${show.title}" 
                     onerror="this.src='/Image/default-movie.jpg'; this.onerror=null;" />
            </div>
            <div class="show-details">
                <h4 class="show-title">${show.title || 'Unknown Movie'}</h4>
                <div class="show-tags">
                    <span class="tag hall">${show.hallName || 'TBA'}</span>
                    <span class="tag language">${show.genre || 'Unknown'}</span>
                </div>
            </div>
            <div class="show-count">${show.shows || 0} Shows</div>
        `;
            showsList.appendChild(showItem);
        });
    }


    // Filter running shows by genre
    function filterRunningShows() {
        const genre = document.getElementById('showsFilter').value;
        loadRunningShows(genre);
    }

    // Update halls status
    function updateHallsStatus(halls) {
        const hallGrid = document.getElementById('hallStatusGrid');
        hallGrid.innerHTML = '';

        if (halls.length === 0) {
            hallGrid.innerHTML = '<div class="no-halls">No halls found for this cinema</div>';
            return;
        }

        halls.forEach(hall => {
            const hallCard = document.createElement('div');
            hallCard.className = `hall-card ${hall.status}`;
            hallCard.innerHTML = `
            <h4>${hall.name}</h4>
            <div class="movie-info">
                <span class="movie-title">${hall.movie}</span>
                ${hall.time ? `<span class="show-time">${hall.time}</span>` : ''}
            </div>
            <div class="status-indicator"></div>
        `;

            // Click event to redirect to hall.aspx
            hallCard.addEventListener('click', function () {
                window.location.href = 'Hall.aspx';
            });

            hallGrid.appendChild(hallCard);
        });
    }

    // Show error message to user
    function showError(message) {
        console.error('Dashboard Error:', message);

        // Create a more visible error display
        const existingError = document.querySelector('.error-message');
        if (existingError) {
            existingError.remove();
        }

        const errorDiv = document.createElement('div');
        errorDiv.className = 'error-message';
        errorDiv.innerHTML = `<i class="fas fa-exclamation-triangle"></i> ${message}`;

        const container = document.querySelector('.dashboard-container');
        container.insertBefore(errorDiv, container.firstChild);

        // Auto-hide after 5 seconds
        setTimeout(() => {
            if (errorDiv.parentNode) {
                errorDiv.remove();
            }
        }, 5000);
    }
</script>

<style>

    .no-halls {
        text-align: center;
        color: var(--text-muted);
        padding: 20px;
        font-style: italic;
        grid-column: 1 / -1;
    }

    .error-message {
        background-color: rgba(255, 91, 102, 0.1);
        border: 1px solid var(--primary-red);
        color: var(--primary-red);
        padding: 10px;
        border-radius: var(--border-radius);
        margin: 10px 0;
        text-align: center;
    }

    .dashboard-container {
        display: flex;
        flex-direction: column;
        gap: 25px;
        height: calc(100vh - 100px);
        overflow-y: auto;
        padding-right: 30px;
        padding-top:20px;
        padding-left:30px;
    }

    .dashboard-container::-webkit-scrollbar {
        width: 8px;
    }

    .dashboard-container::-webkit-scrollbar-track {
        background: rgba(255, 255, 255, 0.05);
        border-radius: 10px;
    }

    .dashboard-container::-webkit-scrollbar-thumb {
        background: var(--primary-gradient);
        border-radius: 10px;
    }

    /* Stats Grid */
    .stats-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 20px;
    }

    .stat-card {
        border-radius: var(--border-radius);
        padding: 20px;
        display: flex;
        align-items: center;
        color: white;
        box-shadow: var(--shadow);
        transition: transform 0.3s ease;
        position: relative;
        overflow: hidden;
    }

    .stat-card:hover {
        transform: translateY(-5px);
    }

    .stat-card::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: rgba(0, 0, 0, 0.1);
        z-index: 1;
    }

    .stat-icon {
        width: 60px;
        height: 60px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        margin-right: 15px;
        background-color: rgba(255, 255, 255, 0.2);
        z-index: 2;
    }

    .stat-content {
        flex: 1;
        z-index: 2;
    }

    .stat-number {
        font-size: 28px;
        font-weight: 700;
        margin: 0 0 5px 0;
    }

    .stat-label {
        font-size: 14px;
        margin: 0;
        opacity: 0.9;
    }

    /* Content Grid */
    .content-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 20px;
    }

    /* Chart Card */
    .chart-card, .shows-card {
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        padding: 20px;
        box-shadow: var(--shadow);
        height: 100%;
        display: flex;
        flex-direction: column;
    }

    .chart-header, .shows-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 15px;
    }

    .chart-header h3, .shows-header h3 {
        margin: 0;
        color: var(--text-color);
        font-size: 18px;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .chart-header h3 i, .shows-header h3 i {
        color: var(--primary-red);
    }

    .select-wrapper {
        position: relative;
    }

    .select-wrapper select {
        background-color: var(--darker-bg);
        color: var(--text-color);
        border: 1px solid var(--border-color);
        padding: 8px 35px 8px 12px;
        border-radius: 6px;
        cursor: pointer;
        appearance: none;
        font-size: 14px;
        min-width: 150px;
    }

    .select-arrow {
        position: absolute;
        top: 50%;
        right: 12px;
        transform: translateY(-50%);
        pointer-events: none;
        color: var(--text-muted);
        font-size: 12px;
    }

    .chart-container {
        height: 300px;
        position: relative;
        flex: 1;
    }

    /* Shows List */
    .shows-list {
        flex: 1;
        overflow-y: auto;
        padding-right: 5px;
    }

    .shows-list::-webkit-scrollbar {
        width: 6px;
    }

    .shows-list::-webkit-scrollbar-track {
        background: transparent;
    }

    .shows-list::-webkit-scrollbar-thumb {
        background: rgba(255, 255, 255, 0.1);
        border-radius: 3px;
    }

    .show-item {
        padding: 15px;
        border-bottom: 1px solid var(--border-color);
        display: flex;
        align-items: center;
        gap: 15px;
        transition: all 0.2s ease;
        border-radius: var(--border-radius);
    }

    .show-item:hover {
        background-color: rgba(255, 255, 255, 0.05);
        transform: translateX(5px);
    }

    .show-item:last-child {
        border-bottom: none;
    }

    .show-poster img {
        width: 70px;
        height: 100px;
        object-fit: cover;
        border-radius: var(--border-radius);
        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
    }

    .show-details {
        flex: 1;
    }

    .show-title {
        font-weight: 500;
        display: block;
        margin-bottom: 8px;
        font-size: 16px;
    }

    .show-tags {
        display: flex;
        gap: 8px;
    }

    .tag {
        padding: 4px 10px;
        border-radius: var(--border-radius);
        font-size: 12px;
        font-weight: 500;
    }

    .tag.hall {
        background-color: rgba(58, 134, 255, 0.2);
        color: var(--primary-blue);
    }

    .tag.language {
        background-color: rgba(6, 214, 160, 0.2);
        color: var(--primary-mint);
    }

    .show-count {
        color: var(--text-muted);
        font-size: 14px;
        min-width: 80px;
        text-align: right;
        font-weight: 500;
    }
    .no-shows {
    text-align: center;
    color: var(--text-muted);
    padding: 20px;
    font-style: italic;
    }

    .show-poster img {
        width: 70px;
        height: 100px;
        object-fit: cover;
        border-radius: var(--border-radius);
        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
    }
    /* Hall Status */
    .hall-status {
        background-color: var(--card-bg);
        border-radius: var(--border-radius);
        padding: 20px;
        box-shadow: var(--shadow);
    }

    .hall-status h3 {
        margin: 0 0 15px 0;
        color: var(--text-color);
        font-size: 18px;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .hall-status h3 i {
        color: var(--primary-red);
    }

    .hall-grid {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 15px;
    }

    .hall-card {
        background-color: rgba(30, 30, 46, 0.7);
        border-radius: var(--border-radius);
        padding: 15px;
        cursor: pointer;
        transition: all 0.3s ease;
        position: relative;
        overflow: hidden;
        border-left: 4px solid transparent;
    }

    .hall-card::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: rgba(255, 255, 255, 0.03);
        z-index: 1;
    }

    .hall-card:hover {
        transform: translateY(-3px);
        box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
    }

    .hall-card h4 {
        margin: 0 0 10px 0;
        color: var(--text-color);
        position: relative;
        z-index: 2;
    }

    .hall-card.occupied {
        border-left-color: var(--primary-red);
    }

    .hall-card.occupied .status-indicator::before {
        background-color: var(--primary-red);
    }

    .hall-card.cleaning {
        border-left-color: var(--text-muted);
    }

    .hall-card.cleaning .status-indicator::before {
        background-color: var(--text-muted);
    }

    .hall-card.free {
        border-left-color: var(--primary-mint);
    }

    .hall-card.free .status-indicator::before {
        background-color: var(--primary-mint);
    }

    .hall-card.maintenance {
        border-left-color: var(--primary-purple);
    }

    .hall-card.maintenance .status-indicator::before {
        background-color: var(--primary-purple);
    }

    .movie-info {
        display: flex;
        flex-direction: column;
        position: relative;
        z-index: 2;
    }

    .movie-title {
        font-weight: 500;
        font-size: 14px;
    }

    .show-time {
        font-size: 12px;
        color: var(--text-muted);
        margin-top: 5px;
    }

    .status-indicator {
        position: absolute;
        top: 15px;
        right: 15px;
        width: 10px;
        height: 10px;
    }

    .status-indicator::before {
        content: '';
        position: absolute;
        width: 10px;
        height: 10px;
        border-radius: 50%;
    }

    @media (max-width: 1200px) {
        .content-grid {
            grid-template-columns: 1fr;
        }

        .hall-grid {
            grid-template-columns: repeat(2, 1fr);
        }
    }

    @media (max-width: 992px) {
        .stats-grid {
            grid-template-columns: repeat(2, 1fr);
        }
    }

    @media (max-width: 768px) {
        .stats-grid {
            grid-template-columns: 1fr;
        }

        .hall-grid {
            grid-template-columns: 1fr;
        }
    }
</style>
</asp:Content>

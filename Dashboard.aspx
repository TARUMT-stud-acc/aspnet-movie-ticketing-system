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
                    <h3><i class="fas fa-star"></i> Most Booked Shows</h3>
                    <div class="location-filter">
                        <div class="select-wrapper">
                            <select id="locationSelect" onchange="updateLocation()">
                                <option value="setapak">Setapak Central Cinema</option>
                                <option value="sunway">Sunway Pyramid Cinema</option>
                                <option value="midvalley">Mid Valley Cinema</option>
                                <option value="pavilion">Pavilion KL Cinema</option>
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
                                <option value="action">Action</option>
                                <option value="comedy">Comedy</option>
                                <option value="drama">Drama</option>
                                <option value="sci-fi">Sci-Fi</option>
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

<script>
    // Sample data for different locations
    const locationData = {
        setapak: {
            stats: {
                shows: 27,
                orders: 184,
                seats: 642,
                revenue: 12458
            },
            chart: {
                labels: ['Avengers', 'X', 'Avatar', 'Ranjhnaa', 'Ra One', 'Sultan', 'American Heist'],
                data: [27, 16, 25, 22, 15, 18, 20]
            },
            shows: [
                {
                    title: "Avengers: Endgame",
                    genre: "action",
                    shows: 3,
                    image: "/Image/movie1.jpg",
                    tags: ["Hall 1", "English"]
                },
                {
                    title: "Spider-Man: No Way Home",
                    genre: "action",
                    shows: 2,
                    image: "/Image/movie2.jpg",
                    tags: ["Hall 3", "English"]
                },
                {
                    title: "Top Gun: Maverick",
                    genre: "action",
                    shows: 3,
                    image: "/Image/movie3.jpg",
                    tags: ["Hall 4", "English"]
                },
                {
                    title: "Barbie",
                    genre: "comedy",
                    shows: 2,
                    image: "/Image/movie4.jpg",
                    tags: ["Hall 6", "English"]
                },
                {
                    title: "Dune: Part Two",
                    genre: "sci-fi",
                    shows: 1,
                    image: "/Image/movie5.jpg",
                    tags: ["Hall 5", "English"]
                }
            ],
            halls: [
                {
                    id: 1,
                    name: "Hall 1",
                    movie: "Avengers: Endgame",
                    time: "03:19 PM - 05:45 PM",
                    status: "occupied"
                },
                {
                    id: 2,
                    name: "Hall 2",
                    movie: "Cleaning",
                    time: "",
                    status: "cleaning"
                },
                {
                    id: 3,
                    name: "Hall 3",
                    movie: "Spider-Man: No Way Home",
                    time: "02:50 PM - 04:30 PM",
                    status: "occupied"
                },
                {
                    id: 4,
                    name: "Hall 4",
                    movie: "Top Gun: Maverick",
                    time: "03:09 PM - 05:22 PM",
                    status: "occupied"
                },
                {
                    id: 5,
                    name: "Hall 5",
                    movie: "FREE",
                    time: "",
                    status: "free"
                },
                {
                    id: 6,
                    name: "Hall 6",
                    movie: "Barbie",
                    time: "04:15 PM - 06:05 PM",
                    status: "occupied"
                }
            ]
        },
        sunway: {
            stats: {
                shows: 32,
                orders: 245,
                seats: 890,
                revenue: 18500
            },
            chart: {
                labels: ['Barbie', 'Oppenheimer', 'The Flash', 'Elemental', 'Indiana Jones'],
                data: [32, 28, 18, 15, 12]
            },
            shows: [
                {
                    title: "Barbie",
                    genre: "comedy",
                    shows: 4,
                    image: "/Image/movie4.jpg",
                    tags: ["Hall 1", "English"]
                },
                {
                    title: "Oppenheimer",
                    genre: "drama",
                    shows: 3,
                    image: "/Image/movie6.jpg",
                    tags: ["Hall 2", "English"]
                },
                {
                    title: "The Flash",
                    genre: "action",
                    shows: 2,
                    image: "/Image/movie7.jpg",
                    tags: ["Hall 3", "English"]
                },
                {
                    title: "Elemental",
                    genre: "animation",
                    shows: 3,
                    image: "/Image/movie8.jpg",
                    tags: ["Hall 4", "English"]
                }
            ],
            halls: [
                {
                    id: 1,
                    name: "Hall 1",
                    movie: "Barbie",
                    time: "11:00 AM - 01:05 PM",
                    status: "occupied"
                },
                {
                    id: 2,
                    name: "Hall 2",
                    movie: "Oppenheimer",
                    time: "12:30 PM - 03:45 PM",
                    status: "occupied"
                },
                {
                    id: 3,
                    name: "Hall 3",
                    movie: "The Flash",
                    time: "02:15 PM - 04:30 PM",
                    status: "occupied"
                },
                {
                    id: 4,
                    name: "Hall 4",
                    movie: "Elemental",
                    time: "03:00 PM - 04:45 PM",
                    status: "occupied"
                },
                {
                    id: 5,
                    name: "Hall 5",
                    movie: "FREE",
                    time: "",
                    status: "free"
                },
                {
                    id: 6,
                    name: "Hall 6",
                    movie: "Maintenance",
                    time: "",
                    status: "maintenance"
                }
            ]
        },
        midvalley: {
            stats: {
                shows: 25,
                orders: 195,
                seats: 720,
                revenue: 15200
            },
            chart: {
                labels: ['Mission Impossible', 'Transformers', 'Fast X', 'The Little Mermaid'],
                data: [30, 25, 22, 18]
            },
            shows: [
                {
                    title: "Mission Impossible",
                    genre: "action",
                    shows: 4,
                    image: "/Image/movie9.jpg",
                    tags: ["Hall 1", "English"]
                },
                {
                    title: "Transformers",
                    genre: "action",
                    shows: 3,
                    image: "/Image/movie10.jpg",
                    tags: ["Hall 2", "English"]
                },
                {
                    title: "Fast X",
                    genre: "action",
                    shows: 3,
                    image: "/Image/movie11.jpg",
                    tags: ["Hall 3", "English"]
                },
                {
                    title: "The Little Mermaid",
                    genre: "animation",
                    shows: 2,
                    image: "/Image/movie12.jpg",
                    tags: ["Hall 4", "English"]
                }
            ],
            halls: [
                {
                    id: 1,
                    name: "Hall 1",
                    movie: "Mission Impossible",
                    time: "10:30 AM - 01:15 PM",
                    status: "occupied"
                },
                {
                    id: 2,
                    name: "Hall 2",
                    movie: "Transformers",
                    time: "11:45 AM - 02:30 PM",
                    status: "occupied"
                },
                {
                    id: 3,
                    name: "Hall 3",
                    movie: "Fast X",
                    time: "01:15 PM - 03:30 PM",
                    status: "occupied"
                },
                {
                    id: 4,
                    name: "Hall 4",
                    movie: "The Little Mermaid",
                    time: "02:00 PM - 03:45 PM",
                    status: "occupied"
                },
                {
                    id: 5,
                    name: "Hall 5",
                    movie: "FREE",
                    time: "",
                    status: "free"
                },
                {
                    id: 6,
                    name: "Hall 6",
                    movie: "FREE",
                    time: "",
                    status: "free"
                }
            ]
        },
        pavilion: {
            stats: {
                shows: 35,
                orders: 280,
                seats: 950,
                revenue: 22500
            },
            chart: {
                labels: ['John Wick 4', 'Guardians 3', 'Ant-Man 3', 'Super Mario Bros'],
                data: [35, 30, 25, 28]
            },
            shows: [
                {
                    title: "John Wick 4",
                    genre: "action",
                    shows: 5,
                    image: "/Image/movie13.jpg",
                    tags: ["Hall 1", "English"]
                },
                {
                    title: "Guardians 3",
                    genre: "action",
                    shows: 4,
                    image: "/Image/movie14.jpg",
                    tags: ["Hall 2", "English"]
                },
                {
                    title: "Ant-Man 3",
                    genre: "action",
                    shows: 3,
                    image: "/Image/movie15.jpg",
                    tags: ["Hall 3", "English"]
                },
                {
                    title: "Super Mario Bros",
                    genre: "animation",
                    shows: 4,
                    image: "/Image/movie1.jpg",
                    tags: ["Hall 4", "English"]
                }
            ],
            halls: [
                {
                    id: 1,
                    name: "Hall 1",
                    movie: "John Wick 4",
                    time: "10:00 AM - 12:15 PM",
                    status: "occupied"
                },
                {
                    id: 2,
                    name: "Hall 2",
                    movie: "Guardians 3",
                    time: "11:30 AM - 02:00 PM",
                    status: "occupied"
                },
                {
                    id: 3,
                    name: "Hall 3",
                    movie: "Ant-Man 3",
                    time: "12:45 PM - 02:45 PM",
                    status: "occupied"
                },
                {
                    id: 4,
                    name: "Hall 4",
                    movie: "Super Mario Bros",
                    time: "01:30 PM - 03:15 PM",
                    status: "occupied"
                },
                {
                    id: 5,
                    name: "Hall 5",
                    movie: "FREE",
                    time: "",
                    status: "free"
                },
                {
                    id: 6,
                    name: "Hall 6",
                    movie: "Maintenance",
                    time: "",
                    status: "maintenance"
                }
            ]
        }
    };

    // Initialize chart
    let bookingsChart;
    function initChart() {
        const ctx = document.getElementById('bookingsChart').getContext('2d');
        bookingsChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: locationData.setapak.chart.labels,
                datasets: [{
                    label: 'Booking Percentage',
                    data: locationData.setapak.chart.data,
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
                        max: 40,
                        grid: {
                            color: 'rgba(255, 255, 255, 0.1)'
                        },
                        ticks: {
                            color: 'rgba(255, 255, 255, 0.7)',
                            callback: function (value) {
                                return value + '%';
                            }
                        }
                    },
                    x: {
                        grid: {
                            display: false
                        },
                        ticks: {
                            color: 'rgba(255, 255, 255, 0.7)'
                        }
                    }
                },
                plugins: {
                    legend: {
                        display: false
                    }
                }
            }
        });
    }

    // Update all data based on location selection
    function updateLocation() {
        const location = document.getElementById('locationSelect').value;
        const data = locationData[location];

        // Update stats
        document.getElementById('totalShows').textContent = data.stats.shows;
        document.getElementById('totalOrders').textContent = data.stats.orders;
        document.getElementById('totalSeats').textContent = data.stats.seats;
        document.getElementById('totalRevenue').textContent = 'RM ' + data.stats.revenue.toLocaleString();

        // Update chart
        bookingsChart.data.labels = data.chart.labels;
        bookingsChart.data.datasets[0].data = data.chart.data;
        bookingsChart.update();

        // Update shows
        updateShowsList(data.shows);

        // Update halls
        updateHallsStatus(data.halls);

        // Reset filter to "All"
        document.getElementById('showsFilter').value = 'all';
    }

    // Update running shows list
    function updateShowsList(shows) {
        const showsList = document.getElementById('runningShowsList');
        showsList.innerHTML = '';

        shows.forEach(show => {
            const showItem = document.createElement('div');
            showItem.className = 'show-item';
            showItem.innerHTML = `
                <div class="show-poster">
                    <img src="${show.image}" alt="${show.title}" />
                </div>
                <div class="show-details">
                    <h4 class="show-title">${show.title}</h4>
                    <div class="show-tags">
                        <span class="tag hall">${show.tags[0]}</span>
                        <span class="tag language">${show.tags[1]}</span>
                    </div>
                </div>
                <div class="show-count">${show.shows} Shows</div>
            `;
            showsList.appendChild(showItem);
        });
    }

    // Filter running shows by genre
    function filterRunningShows() {
        const location = document.getElementById('locationSelect').value;
        const genre = document.getElementById('showsFilter').value;
        const shows = locationData[location].shows;
        const showsList = document.getElementById('runningShowsList');

        showsList.innerHTML = '';

        const filteredShows = genre === 'all'
            ? shows
            : shows.filter(show => show.genre === genre);

        filteredShows.forEach(show => {
            const showItem = document.createElement('div');
            showItem.className = 'show-item';
            showItem.innerHTML = `
                <div class="show-poster">
                    <img src="${show.image}" alt="${show.title}" />
                </div>
                <div class="show-details">
                    <h4 class="show-title">${show.title}</h4>
                    <div class="show-tags">
                        <span class="tag hall">${show.tags[0]}</span>
                        <span class="tag language">${show.tags[1]}</span>
                    </div>
                </div>
                <div class="show-count">${show.shows} Shows</div>
            `;
            showsList.appendChild(showItem);
        });
    }

    // Update halls status
    function updateHallsStatus(halls) {
        const hallGrid = document.getElementById('hallStatusGrid');
        hallGrid.innerHTML = '';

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

            // Updated click event to redirect to hall.aspx
            hallCard.addEventListener('click', function () {
                window.location.href = 'Hall.aspx';
            });

            hallGrid.appendChild(hallCard);
        });
    }

    // Initialize the page
    document.addEventListener('DOMContentLoaded', function () {
        initChart();
        updateLocation(); // Initialize with Setapak data
    });
</script>

<style>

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

<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="MovieManagement.aspx.cs" Inherits="MovieTicketingSystem.MovieManagement" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
     Manage Movies
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblError" runat="server" ForeColor="Red" Visible="false"></asp:Label>
    <div class="movie-management-container">
        <!-- Dashboard title -->
        <div class="page-title-container">
            <h1 class="page-title">Movie Management</h1>
        </div>

        <!-- Location Filter -->
        <div class="location-filter-section">
            <div class="location-filter-header">
                <h3><i class="fas fa-map-marker-alt"></i> Select Cinema</h3>
            </div>
            <div class="location-buttons" id="cinemaButtons">
                <!-- Cinema buttons will be populated by JavaScript -->
            </div>
        </div>

        <!-- Date and Showtime Filters -->
        <div class="filters-section">
            <div class="filter-row">
                <div class="filter-group">
                    <label for="dateFilter"><i class="fas fa-calendar"></i> Select Date:</label>
                    <input type="date" id="dateFilter" class="date-picker" />
                </div>
                <div class="filter-group">
                    <label for="showtimeFilter"><i class="fas fa-clock"></i> Select Showtime:</label>
                    <select id="showtimeFilter" class="showtime-dropdown">
                        <option value="">All Showtimes</option>
                    </select>
                </div>
                <button class="apply-filters-btn" id="applyFiltersBtn">
                    <i class="fas fa-filter"></i> Apply Filters
                </button>
            </div>
        </div>

        <!-- Selection Info -->
        <div class="selection-info" id="selectionInfo">
            <div class="info-item">
                <i class="fas fa-building"></i>
                <span id="selectedCinema">Cinema: None Selected</span>
            </div>
            <div class="info-item">
                <i class="fas fa-calendar-day"></i>
                <span id="selectedDate">Date: None Selected</span>
            </div>
            <div class="info-item">
                <i class="fas fa-film"></i>
                <span id="movieCount">Movies: 0</span>
            </div>
        </div>

        <!-- Search and Add Movie -->
        <div class="action-bar">
            <div class="search-box">
                <i class="fas fa-search"></i>
                <input type="text" id="movieSearch" placeholder="Search movies..." />
            </div>
            <button class="add-movie-btn" id="addMovieBtn">
                <i class="fas fa-plus"></i> ADD NEW MOVIE
            </button>
        </div>

        <!-- Movies Grid -->
        <div class="movies-grid" id="moviesGrid">
            <div class="loading-spinner" id="loadingSpinner">
                <i class="fas fa-spinner fa-spin"></i>
                <span>Loading movies...</span>
            </div>
        </div>
    </div>

    <!-- View Movie Modal -->
    <div id="viewMovieModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4><i class="fas fa-eye"></i> Movie Details</h4>
                <span class="close-modal" id="viewMovieClose">&times;</span>
            </div>
            <div class="modal-body">
                <div class="movie-details-container">
                    <div class="movie-poster-large">
                        <img id="viewMovieImage" src="" alt="Movie Poster">
                    </div>
                    <div class="movie-info-details">
                        <h2 id="viewMovieTitle"></h2>
                        <div class="movie-meta">
                            <div class="meta-row">
                                <span class="meta-label"><i class="fas fa-masks-theater"></i> Genre:</span>
                                <span class="meta-value" id="viewMovieGenre"></span>
                            </div>
                            <div class="meta-row">
                                <span class="meta-label"><i class="fas fa-clock"></i> Duration:</span>
                                <span class="meta-value" id="viewMovieDuration"></span>
                            </div>
                            <div class="meta-row">
                                <span class="meta-label"><i class="fas fa-star"></i> Rating:</span>
                                <span class="meta-value" id="viewMovieRating"></span>
                            </div>
                            <div class="meta-row">
                                <span class="meta-label"><i class="fas fa-info-circle"></i> Status:</span>
                                <span class="meta-value">
                                    <span class="status-badge" id="viewMovieStatus">Loading...</span>
                                </span>
                            </div>
                        </div>
                        <div class="synopsis-section">
                            <h4><i class="fas fa-align-left"></i> Synopsis:</h4>
                            <p id="viewMovieSynopsis"></p>
                        </div>
                    </div>
                </div>
                
                <div class="filtered-info" id="viewFilteredInfo">
                    <h4><i class="fas fa-filter"></i> Filtered by:</h4>
                    <div class="filter-tags">
                        <span class="filter-tag" id="viewCinemaTag"></span>
                        <span class="filter-tag" id="viewDateTag"></span>
                    </div>
                </div>

                <div class="scheduled-showtimes">
                    <h4><i class="fas fa-calendar-alt"></i> Scheduled Showtimes:</h4>
                    <div id="viewMovieShowtimes" class="showtimes-list">
                        <!-- Showtimes will be populated here -->
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Add/Edit Movie Modal -->
    <div id="editMovieModal" class="modal">
        <div class="modal-content large">
            <div class="modal-header">
                <h4 id="editModalTitle"><i class="fas fa-plus"></i> Add New Movie</h4>
                <span class="close-modal" id="editMovieClose">&times;</span>
            </div>
            <div class="modal-body">
                <!-- Movie Information Section -->
                <div class="form-section">
                    <h3><i class="fas fa-film"></i> Movie Information</h3>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="editMovieTitle"><i class="fas fa-heading"></i> Movie Title *</label>
                            <input type="text" id="editMovieTitle" class="form-control" placeholder="Enter movie title" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieDuration"><i class="fas fa-clock"></i> Duration (minutes) *</label>
                            <input type="number" id="editMovieDuration" class="form-control" min="60" max="300" placeholder="120" required>
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="editMovieGenre"><i class="fas fa-tags"></i> Genre *</label>
                            <select id="editMovieGenre" class="form-control" required>
                                <option value="">Select Genre</option>
                                <option value="Action">Action</option>
                                <option value="Animation">Animation</option>
                                <option value="Biography">Biography</option>
                                <option value="Comedy">Comedy</option>
                                <option value="Drama">Drama</option>
                                <option value="Horror">Horror</option>
                                <option value="Romance">Romance</option>
                                <option value="Sci-Fi">Sci-Fi</option>
                                <option value="Thriller">Thriller</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editMovieRating"><i class="fas fa-star"></i> Rating *</label>
                            <select id="editMovieRating" class="form-control" required>
                                <option value="">Select Rating</option>
                                <!-- Options will be populated from database -->
                            </select>
                        </div>
                    </div>

                    <div class="form-group full-width">
                        <label for="editMovieSynopsis"><i class="fas fa-align-left"></i> Synopsis</label>
                        <textarea id="editMovieSynopsis" class="form-control" rows="4" placeholder="Enter movie synopsis..." maxlength="1000"></textarea>
                        <div class="character-count">
                            <span id="synopsisCount">0</span>/1000 characters
                        </div>
                    </div>

                <!-- Image URL Section -->
                <div class="image-url-section">
                    <div class="url-group">
                        <label><i class="fas fa-image"></i> Movie Poster URL</label>
                        <input type="url" id="editMoviePosterUrl" class="form-control" placeholder="https://example.com/poster.jpg">
                        <div class="image-preview" id="posterPreview" style="display: none;">
                            <img id="posterPreviewImg" src="" alt="Poster Preview">
                        </div>
                    </div>

                    <div class="url-group">
                        <label><i class="fas fa-panorama"></i> Movie Banner URL</label>
                        <input type="url" id="editMovieBannerUrl" class="form-control" placeholder="https://example.com/banner.jpg">
                        <div class="image-preview" id="bannerPreview" style="display: none;">
                            <img id="bannerPreviewImg" src="" alt="Banner Preview">
                        </div>
                    </div>
                </div>

                <!-- Showtime Assignment Section (only for new movies) -->
                <div class="form-section" id="showtimeSection">
                    <h3><i class="fas fa-clock"></i> Showtime Assignment</h3>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="editShowtimeCinema"><i class="fas fa-building"></i> Cinema *</label>
                            <select id="editShowtimeCinema" class="form-control" required>
                                <option value="">Select Cinema</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editShowtimeHall"><i class="fas fa-couch"></i> Hall *</label>
                            <select id="editShowtimeHall" class="form-control" required>
                                <option value="">Select Hall</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="editShowtimeDate"><i class="fas fa-calendar"></i> Date *</label>
                            <input type="date" id="editShowtimeDate" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="editShowtimePrice"><i class="fas fa-money-bill"></i> Movie Price (RM) *</label>
                            <input type="number" id="editShowtimePrice" class="form-control" min="5" max="50" step="0.50" placeholder="15.00" required>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="editShowtimeStart"><i class="fas fa-play"></i> Start Time *</label>
                            <input type="time" id="editShowtimeStart" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="editShowtimeEnd"><i class="fas fa-stop"></i> End Time</label>
                            <input type="time" id="editShowtimeEnd" class="form-control" readonly>
                        </div>
                    </div>

                    <div id="timeConflictWarning" class="warning-message" style="display: none;">
                        <i class="fas fa-exclamation-triangle"></i>
                        <span>Time slot conflicts with existing showtime!</span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button class="modal-btn save-btn" id="saveMovieBtn">
                    <i class="fas fa-save"></i> Save Movie
                </button>
                <button class="modal-btn close-btn" id="cancelMovieBtn">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div id="deleteMovieModal" class="modal">
        <div class="modal-content small">
            <div class="modal-header">
                <h4><i class="fas fa-trash"></i> Confirm Deletion</h4>
                <span class="close-modal" id="deleteMovieClose">&times;</span>
            </div>
            <div class="modal-body">
                <p>Are you sure you want to permanently delete "<span id="deleteMovieName"></span>"?</p>
                <p class="warning-text">This will permanently delete the entire movie and ALL related data including showtimes, bookings, and seat schedules. This action cannot be undone.</p>
            </div>
            <div class="modal-footer">
                <button class="modal-btn delete-btn" id="confirmDeleteBtn">
                    <i class="fas fa-trash"></i> Delete Showtime
                </button>
                <button class="modal-btn close-btn" id="cancelDeleteBtn">Cancel</button>
            </div>
        </div>
    </div>

<script>
    // Global variables
    let currentCinemaId = null;
    let currentDate = null;
    let currentShowtimeId = null;
    let currentMovieId = null;
    let isEditing = false;
    let cinemas = [];
    let ratings = [];
    let statusUpdateInterval;

    // Initialize the page
    document.addEventListener('DOMContentLoaded', function () {
        initializePage();
        startStatusUpdateTimer();
    });

    // Start real-time status updates
    function startStatusUpdateTimer() {
        // Update statuses every 30 seconds
        statusUpdateInterval = setInterval(async function () {
            if (currentCinemaId && currentDate) {
                try {
                    await updateShowtimeStatuses();
                    await loadMovies(); // Refresh movie list to show updated statuses
                } catch (error) {
                    console.error('Error updating statuses:', error);
                }
            }
        }, 30000);
    }

    // Stop status update timer when page unloads
    window.addEventListener('beforeunload', function () {
        if (statusUpdateInterval) {
            clearInterval(statusUpdateInterval);
        }
    });

    async function updateShowtimeStatuses() {
        try {
            const response = await fetch('MovieManagement.aspx/UpdateAllShowtimeStatuses', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: '{}'
            });

            const result = await response.json();
            if (result.d) {
                const data = JSON.parse(result.d);
                if (data.success) {
                    console.log(`Updated ${data.updatedCount} showtime statuses`);
                }
            }
        } catch (error) {
            console.error('Error updating showtime statuses:', error);
        }
    }

    async function loadGenres() {
        try {
            const response = await fetch('MovieManagement.aspx/GetGenres', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: '{}'
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const genres = JSON.parse(result.d).genres;
                populateGenreDropdown(genres);
            } else {
                throw new Error('Failed to load genres');
            }
        } catch (error) {
            console.error('Error loading genres:', error);
            showError('Failed to load genres');
        }
    }

    function populateGenreDropdown(genres) {
        const dropdown = document.getElementById('editMovieGenre');
        dropdown.innerHTML = '<option value="">Select Genre</option>';

        genres.forEach(genre => {
            const option = document.createElement('option');
            option.value = genre;
            option.textContent = genre;
            dropdown.appendChild(option);
        });
    }

    // Update the initializePage function
    async function initializePage() {
        try {
            showLoading(true);

            // Set default date to today
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('dateFilter').value = today;
            currentDate = today;

            // Load initial data
            await loadCinemas();
            await loadRatings();
            await loadGenres();
            await updateShowtimeStatuses(); // Update statuses on page load

            setupEventListeners();
            showLoading(false);

            // Update selection info
            updateSelectionInfo();
        } catch (error) {
            console.error('Error initializing page:', error);
            showError('Failed to initialize page. Please refresh and try again.');
            showLoading(false);
        }
    }

    async function loadCinemas() {
        try {
            const response = await fetch('MovieManagement.aspx/GetCinemas', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: '{}'
            });

            const result = await response.json();

            // JavaScriptSerializer wraps the result in a 'd' property
            let data;
            if (result.d) {
                data = JSON.parse(result.d);
            } else {
                data = result;
            }

            if (data.success) {
                cinemas = data.cinemas;
                renderCinemaButtons();
                populateCinemaDropdown();

                // Set first cinema as default
                if (cinemas.length > 0) {
                    selectCinema(cinemas[0].id);
                }
            } else {
                throw new Error(data.message || 'Failed to load cinemas');
            }
        } catch (error) {
            console.error('Error loading cinemas:', error);
            showError('Failed to load cinemas: ' + error.message);
        }
    }

    async function loadRatings() {
        try {
            const response = await fetch('MovieManagement.aspx/GetRatings', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: '{}'
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                ratings = JSON.parse(result.d).ratings;
                populateRatingDropdown();
            } else {
                throw new Error('Failed to load ratings');
            }
        } catch (error) {
            console.error('Error loading ratings:', error);
            showError('Failed to load ratings');
        }
    }

    function renderCinemaButtons() {
        const container = document.getElementById('cinemaButtons');
        container.innerHTML = '';

        cinemas.forEach(cinema => {
            const button = document.createElement('button');
            button.className = 'location-btn';
            button.dataset.cinemaId = cinema.id;
            button.textContent = cinema.name;
            button.addEventListener('click', () => selectCinema(cinema.id));
            container.appendChild(button);
        });
    }

    function populateCinemaDropdown() {
        const dropdown = document.getElementById('editShowtimeCinema');
        dropdown.innerHTML = '<option value="">Select Cinema</option>';

        cinemas.forEach(cinema => {
            const option = document.createElement('option');
            option.value = cinema.id;
            option.textContent = cinema.name;
            dropdown.appendChild(option);
        });
    }

    function populateRatingDropdown() {
        const dropdown = document.getElementById('editMovieRating');
        dropdown.innerHTML = '<option value="">Select Rating</option>';

        ratings.forEach(rating => {
            const option = document.createElement('option');
            option.value = rating;
            option.textContent = rating;
            dropdown.appendChild(option);
        });
    }

    function selectCinema(cinemaId) {
        currentCinemaId = cinemaId;

        // Update button states
        document.querySelectorAll('.location-btn').forEach(btn => {
            btn.classList.toggle('active', btn.dataset.cinemaId == cinemaId);
        });

        updateSelectionInfo();
        loadShowtimes();
        // Only load movies if we have a current date
        if (currentDate) {
            loadMovies();
        }
    }

    async function loadShowtimes() {
        if (!currentCinemaId || !currentDate) return;

        try {
            const response = await fetch('MovieManagement.aspx/GetShowtimes', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    cinemaId: currentCinemaId,
                    date: currentDate
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const showtimes = JSON.parse(result.d).showtimes;
                updateShowtimeOptions(showtimes);
            } else {
                updateShowtimeOptions([]);
            }
        } catch (error) {
            console.error('Error loading showtimes:', error);
            updateShowtimeOptions([]);
        }
    }

    function updateShowtimeOptions(showtimes) {
        const dropdown = document.getElementById('showtimeFilter');
        dropdown.innerHTML = '<option value="">All Showtimes</option>';

        showtimes.forEach(showtime => {
            const option = document.createElement('option');
            option.value = showtime.id;
            option.textContent = `${showtime.startTime} - ${showtime.endTime} | ${showtime.movieTitle} (${showtime.duration}min) [${showtime.status}]`;
            dropdown.appendChild(option);
        });
    }

    async function loadMovies() {
        if (!currentCinemaId) {
            renderMovies([]);
            updateMovieCount(0);
            return;
        }

        // Use current date if not set
        if (!currentDate) {
            currentDate = new Date().toISOString().split('T')[0];
            document.getElementById('dateFilter').value = currentDate;
        }

        try {
            showLoading(true);

            const searchTerm = document.getElementById('movieSearch').value.trim();

            const response = await fetch('MovieManagement.aspx/GetMovies', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    cinemaId: currentCinemaId,
                    date: currentDate,
                    showtimeId: currentShowtimeId || null,
                    search: searchTerm || ""
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const movies = JSON.parse(result.d).movies;
                renderMovies(movies);
                updateMovieCount(movies.length);
            } else {
                renderMovies([]);
                updateMovieCount(0);
            }
        } catch (error) {
            console.error('Error loading movies:', error);
            renderMovies([]);
            updateMovieCount(0);
            showError('Failed to load movies: ' + error.message);
        } finally {
            showLoading(false);
        }
    }

    function renderMovies(movies) {
        const grid = document.getElementById('moviesGrid');

        if (movies.length === 0) {
            grid.innerHTML = `
                <div class="no-movies">
                    <i class="fas fa-film"></i>
                    <h3>No movies found</h3>
                    <p>Try adjusting your filters or add new movies.</p>
                </div>
            `;
            return;
        }

        // Clear the grid first
        grid.innerHTML = '';

        // Create a document fragment to avoid multiple DOM manipulations
        const fragment = document.createDocumentFragment();

        movies.forEach(movie => {
            const movieCard = createMovieCard(movie);
            fragment.appendChild(movieCard);
        });

        // Append all cards at once
        grid.appendChild(fragment);
    }

    function createMovieCard(movie) {
        const card = document.createElement('div');
        card.className = 'movie-card';
        card.dataset.movieId = movie.id;

        const status = movie.status || 'Unknown';
        const statusClass = status.toLowerCase().replace(' ', '-');

        card.innerHTML = `
        <div class="movie-poster-container">
            <img src="${movie.posterUrl || '/Images/placeholder-poster.jpg'}" alt="${movie.title}" class="movie-poster">
            <div class="movie-overlay">
                <div class="movie-actions">
                    <button type="button" class="action-btn view-btn" data-action="view" data-movie-id="${movie.id}" title="View Details">
                        <i class="fas fa-eye"></i>
                    </button>
                    <button type="button" class="action-btn edit-btn" data-action="edit" data-movie-id="${movie.id}" title="Edit Movie">
                        <i class="fas fa-edit"></i>
                    </button>
                    <button type="button" class="action-btn delete-btn" data-action="delete" data-movie-id="${movie.id}" title="Delete Movie">
                        <i class="fas fa-trash"></i>
                    </button>
                </div>
            </div>
        </div>
        <div class="movie-info">
            <h3 class="movie-title">${movie.title}</h3>
            <div class="movie-tags">
                <span class="tag duration">${movie.duration} min</span>
                <span class="tag genre">${movie.genre}</span>
                <span class="tag hall">${movie.hallName}</span>
            </div>
            <div class="movie-status">
                <span class="status-badge ${statusClass}">${status}</span>
            </div>
        </div>
    `;

        console.log('Created movie card with ID:', movie.id); // Debug log
        return card;
    }

    function updateMovieCount(count) {
        document.getElementById('movieCount').textContent = `Movies: ${count}`;
    }

    function updateSelectionInfo() {
        const cinema = cinemas.find(c => c.id == currentCinemaId);
        document.getElementById('selectedCinema').textContent = `Cinema: ${cinema ? cinema.name : 'None Selected'}`;
        document.getElementById('selectedDate').textContent = `Date: ${currentDate || 'None Selected'}`;
    }

    function setupEventListeners() {
        // Date filter
        document.getElementById('dateFilter').addEventListener('change', function () {
            currentDate = this.value;
            updateSelectionInfo();
            loadShowtimes();
            // Don't auto-load movies here, let user click apply filters
        });

        // Showtime filter
        document.getElementById('showtimeFilter').addEventListener('change', function () {
            currentShowtimeId = this.value || null;
            // Don't auto-load here, let user click apply filters
        });

        // Apply filters button
        document.getElementById('applyFiltersBtn').addEventListener('click', function (e) {
            e.preventDefault();
            loadMovies();
        });

        // Search with proper debouncing and error handling
        let searchTimeout;
        document.getElementById('movieSearch').addEventListener('input', function () {
            clearTimeout(searchTimeout);
            const searchValue = this.value.trim();

            searchTimeout = setTimeout(() => {
                try {
                    loadMovies();
                } catch (error) {
                    console.error('Search error:', error);
                    showError('Search failed: ' + error.message);
                }
            }, 500);
        });

        // Add new movie
        document.getElementById('addMovieBtn').addEventListener('click', function (e) {
            e.preventDefault();
            openAddMovieModal();
        });

        // Modal close buttons
        document.getElementById('viewMovieClose').addEventListener('click', function (e) {
            e.preventDefault();
            closeModals();
        });

        document.getElementById('editMovieClose').addEventListener('click', function (e) {
            e.preventDefault();
            closeModals();
        });

        document.getElementById('confirmDeleteBtn').addEventListener('click', function (e) {
            e.preventDefault();
            confirmDeleteMovie();
        });

        document.getElementById('deleteMovieClose').addEventListener('click', function (e) {
            e.preventDefault();
            closeModals();
        });

        document.getElementById('cancelMovieBtn').addEventListener('click', function (e) {
            e.preventDefault();
            closeModals();
        });

        document.getElementById('cancelDeleteBtn').addEventListener('click', function (e) {
            e.preventDefault();
            closeModals();
        });

        // Save movie button
        document.getElementById('saveMovieBtn').addEventListener('click', function (e) {
            e.preventDefault();
            saveMovie();
        });

        // Cinema selection for showtime assignment
        document.getElementById('editShowtimeCinema').addEventListener('change', function () {
            loadHallsForCinema(this.value);
        });

        // Duration and start time changes for end time calculation
        document.getElementById('editMovieDuration').addEventListener('input', function () {
            calculateEndTime();
            checkTimeConflict();
        });

        document.getElementById('editShowtimeStart').addEventListener('change', function () {
            calculateEndTime();
            checkTimeConflict();
        });

        // Hall and date changes for time conflict checking
        document.getElementById('editShowtimeHall').addEventListener('change', checkTimeConflict);
        document.getElementById('editShowtimeDate').addEventListener('change', checkTimeConflict);

        // FIXED: Handle movie actions through event delegation
        document.getElementById('moviesGrid').addEventListener('click', function (e) {
            console.log('Grid clicked, target:', e.target);
            console.log('Closest action-btn:', e.target.closest('.action-btn'));

            const button = e.target.closest('.action-btn');
            if (!button) {
                console.log('No action button found');
                return;
            }

            e.preventDefault();
            e.stopPropagation();

            const action = button.dataset.action;
            const movieId = parseInt(button.dataset.movieId);

            console.log('Action:', action, 'MovieID:', movieId, 'Button element:', button);

            if (!movieId || isNaN(movieId)) {
                console.error('Invalid movie ID:', movieId);
                showError('Invalid movie ID');
                return;
            }

            // Handle each action differently - only close modals when needed
            switch (action) {
                case 'view':
                    console.log('Calling viewMovie');
                    closeModals(); // Close other modals first
                    viewMovie(movieId);
                    break;
                case 'edit':
                    console.log('Calling editMovie');
                    closeModals(); // Close other modals first
                    editMovie(movieId);
                    break;
                case 'delete':
                    console.log('Calling showDeleteModal');
                    // DON'T close modals here - directly show delete modal
                    showDeleteModal(movieId);
                    break;
                default:
                    console.log('Unknown action:', action);
            }
        });

        // Synopsis character counter
        document.getElementById('editMovieSynopsis').addEventListener('input', function () {
            document.getElementById('synopsisCount').textContent = this.value.length;
        });

        // URL preview for poster and banner
        document.getElementById('editMoviePosterUrl').addEventListener('input', function () {
            previewImageFromUrl(this.value, 'poster');
        });

        document.getElementById('editMovieBannerUrl').addEventListener('input', function () {
            previewImageFromUrl(this.value, 'banner');
        });

        // Close modals when clicking outside
        window.addEventListener('click', function (event) {
            if (event.target.classList.contains('modal')) {
                closeModals();
            }
        });
    }

    function showDeleteModal(movieId) {
        console.log('showDeleteModal called with movieId:', movieId);

        if (!movieId || isNaN(movieId)) {
            console.error('Invalid movie ID provided:', movieId);
            showError('Invalid movie ID');
            return;
        }

        // Close other modals explicitly (but not the delete modal)
        document.getElementById('viewMovieModal').style.display = 'none';
        document.getElementById('editMovieModal').style.display = 'none';

        // Set the current movie ID
        currentMovieId = movieId;
        console.log('Set currentMovieId to:', currentMovieId);

        // Find movie title from the grid
        const movieElement = document.querySelector(`.movie-card[data-movie-id="${movieId}"]`);
        let movieTitle = 'Unknown Movie';

        if (movieElement) {
            const titleElement = movieElement.querySelector('.movie-title');
            if (titleElement) {
                movieTitle = titleElement.textContent.trim();
            }
        }

        console.log('Setting movie title:', movieTitle);

        // Update modal content
        const deleteMovieNameElement = document.getElementById('deleteMovieName');
        if (deleteMovieNameElement) {
            deleteMovieNameElement.textContent = movieTitle;
        }

        // Force show the delete modal
        const deleteModal = document.getElementById('deleteMovieModal');
        if (deleteModal) {
            deleteModal.style.display = 'block';
            console.log('Delete modal display set to:', deleteModal.style.display);
        } else {
            console.error('Delete modal element not found');
        }
    }

    function previewImageFromUrl(url, type) {
        const preview = document.getElementById(`${type}Preview`);
        const previewImg = document.getElementById(`${type}PreviewImg`);

        if (url && url.trim() !== '') {
            previewImg.src = url;
            previewImg.onload = function () {
                preview.style.display = 'block';
            };
            previewImg.onerror = function () {
                preview.style.display = 'none';
            };
        } else {
            preview.style.display = 'none';
        }
    }

    function isValidImageUrl(url) {
        try {
            const urlObj = new URL(url);
            const imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
            const pathname = urlObj.pathname.toLowerCase();
            return imageExtensions.some(ext => pathname.endsWith(ext)) ||
                url.includes('image') ||
                pathname.includes('poster') ||
                pathname.includes('banner');
        } catch (e) {
            return false;
        }
    }

    async function loadHallsForCinema(cinemaId) {
        if (!cinemaId) {
            document.getElementById('editShowtimeHall').innerHTML = '<option value="">Select Hall</option>';
            return;
        }

        try {
            const response = await fetch('MovieManagement.aspx/GetHalls', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ cinemaId: parseInt(cinemaId) })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const halls = JSON.parse(result.d).halls;
                const dropdown = document.getElementById('editShowtimeHall');
                dropdown.innerHTML = '<option value="">Select Hall</option>';

                halls.forEach(hall => {
                    const option = document.createElement('option');
                    option.value = hall.id;
                    option.textContent = hall.name;
                    dropdown.appendChild(option);
                });
            }
        } catch (error) {
            console.error('Error loading halls:', error);
            showError('Failed to load halls');
        }
    }

    function calculateEndTime() {
        const duration = parseInt(document.getElementById('editMovieDuration').value);
        const startTime = document.getElementById('editShowtimeStart').value;

        if (duration && startTime) {
            const [hours, minutes] = startTime.split(':').map(Number);
            const startDate = new Date();
            startDate.setHours(hours, minutes, 0, 0);

            const endDate = new Date(startDate.getTime() + duration * 60000);
            const endTime = endDate.toTimeString().slice(0, 5);

            document.getElementById('editShowtimeEnd').value = endTime;
        }
    }

    async function checkTimeConflict() {
        const hallId = document.getElementById('editShowtimeHall').value;
        const date = document.getElementById('editShowtimeDate').value;
        const startTime = document.getElementById('editShowtimeStart').value;
        const duration = document.getElementById('editMovieDuration').value;

        if (!hallId || !date || !startTime || !duration) {
            document.getElementById('timeConflictWarning').style.display = 'none';
            return;
        }

        try {
            const response = await fetch('MovieManagement.aspx/CheckTimeConflict', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    hallId: parseInt(hallId),
                    date: date,
                    startTime: startTime,
                    duration: parseInt(duration)
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const data = JSON.parse(result.d);
                const warning = document.getElementById('timeConflictWarning');

                if (data.hasConflict) {
                    warning.style.display = 'block';
                    warning.querySelector('span').textContent = data.message;
                } else {
                    warning.style.display = 'none';
                }
            }
        } catch (error) {
            console.error('Error checking time conflict:', error);
        }
    }

    function openAddMovieModal() {
        isEditing = false;
        currentMovieId = null;

        document.getElementById('editModalTitle').innerHTML = '<i class="fas fa-plus"></i> Add New Movie';
        resetMovieForm();

        // Show showtime section for new movies
        document.getElementById('showtimeSection').style.display = 'block';

        // Set minimum date to tomorrow
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        document.getElementById('editShowtimeDate').min = tomorrow.toISOString().split('T')[0];

        document.getElementById('editMovieModal').style.display = 'block';
    }

    async function viewMovie(movieId) {
        try {
            const response = await fetch('MovieManagement.aspx/GetMovieDetails', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    movieId: movieId,
                    cinemaId: currentCinemaId,
                    date: currentDate
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const data = JSON.parse(result.d).data;
                populateViewModal(data);
                document.getElementById('viewMovieModal').style.display = 'block';
            } else {
                showError('Failed to load movie details');
            }
        } catch (error) {
            console.error('Error loading movie details:', error);
            showError('Failed to load movie details');
        }
    }

    async function editMovie(movieId) {
        try {
            isEditing = true;
            currentMovieId = movieId;

            const response = await fetch('MovieManagement.aspx/GetMovieDetails', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    movieId: movieId,
                    cinemaId: null,
                    date: null
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const data = JSON.parse(result.d).data;
                const movie = data.movie;

                document.getElementById('editModalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit Movie';

                // Populate form with movie data
                document.getElementById('editMovieTitle').value = movie.title || '';
                document.getElementById('editMovieDuration').value = movie.duration || '';
                document.getElementById('editMovieGenre').value = movie.genre || '';
                document.getElementById('editMovieRating').value = movie.rating || '';
                document.getElementById('editMovieSynopsis').value = movie.synopsis || '';
                document.getElementById('editMoviePosterUrl').value = movie.posterUrl || '';
                document.getElementById('editMovieBannerUrl').value = movie.bannerUrl || '';

                // Update character count
                document.getElementById('synopsisCount').textContent = (movie.synopsis || '').length;

                // Show previews if URLs exist
                if (movie.posterUrl) {
                    previewImageFromUrl(movie.posterUrl, 'poster');
                }
                if (movie.bannerUrl) {
                    previewImageFromUrl(movie.bannerUrl, 'banner');
                }

                // Hide showtime section for editing existing movies
                document.getElementById('showtimeSection').style.display = 'none';

                document.getElementById('editMovieModal').style.display = 'block';
            } else {
                showError('Failed to load movie details for editing');
            }
        } catch (error) {
            console.error('Error loading movie for edit:', error);
            showError('Failed to load movie details for editing');
        }
    }

    function populateViewModal(data) {
        const movie = data.movie;
        const showtimes = data.showtimes;

        document.getElementById('viewMovieTitle').textContent = movie.title;
        document.getElementById('viewMovieImage').src = movie.posterUrl || '/Images/placeholder-poster.jpg';
        document.getElementById('viewMovieGenre').textContent = movie.genre;
        document.getElementById('viewMovieDuration').textContent = `${movie.duration} minutes`;
        document.getElementById('viewMovieRating').textContent = movie.rating;
        document.getElementById('viewMovieSynopsis').textContent = movie.synopsis || 'No synopsis available.';

        // Update filtered info
        const cinema = cinemas.find(c => c.id == currentCinemaId);
        document.getElementById('viewCinemaTag').textContent = cinema ? cinema.name : 'Unknown Cinema';
        document.getElementById('viewDateTag').textContent = currentDate;

        // Update movie status - use the status from the movie object
        updateMovieStatusInModal(movie.status || 'Unknown');

        // Populate showtimes with real-time status
        populateShowtimesList(showtimes);
    }

    function updateMovieStatusInModal(status) {
        const statusBadge = document.getElementById('viewMovieStatus');
        statusBadge.textContent = status;

        const statusClass = status.toLowerCase().replace(' ', '-');
        statusBadge.className = `status-badge ${statusClass}`;
    }

    function populateShowtimesList(showtimes) {
        const container = document.getElementById('viewMovieShowtimes');

        if (showtimes.length === 0) {
            container.innerHTML = '<p class="no-showtimes">No showtimes scheduled for this date.</p>';
            return;
        }

        container.innerHTML = '';
        showtimes.forEach(showtime => {
            const showtimeElement = createShowtimeElement(showtime);
            container.appendChild(showtimeElement);
        });
    }

    function createShowtimeElement(showtime) {
        const element = document.createElement('div');
        element.className = 'showtime-item';

        // Use status from database instead of calculating
        const status = showtime.status || 'Unknown';
        const statusClass = status.toLowerCase().replace(' ', '-');

        element.innerHTML = `
            <div class="showtime-info">
                <div class="showtime-time">
                    <span class="date">${formatDate(showtime.date)}</span>
                    <span class="time-range">${showtime.startTime} - ${showtime.endTime}</span>
                </div>
                <div class="showtime-details">
                    <span class="cinema">${showtime.cinemaName}</span>
                    <span class="hall">${showtime.hallName}</span>
                </div>
            </div>
            <div class="showtime-status">
                <span class="status-badge ${statusClass}">${status}</span>
            </div>
        `;

        return element;
    }

    async function confirmDeleteMovie() {
        console.log('confirmDeleteMovie called with movieId:', currentMovieId);

        if (!currentMovieId || isNaN(currentMovieId)) {
            console.error('No movie selected for deletion. currentMovieId:', currentMovieId);
            showError('No movie selected for deletion');

            // Try to get movieId from the modal if currentMovieId is not set
            const deleteMovieName = document.getElementById('deleteMovieName').textContent;
            if (deleteMovieName && deleteMovieName !== 'Unknown Movie') {
                // Try to find the movie ID from the visible cards
                const movieCards = document.querySelectorAll('.movie-card');
                for (let card of movieCards) {
                    const titleElement = card.querySelector('.movie-title');
                    if (titleElement && titleElement.textContent.trim() === deleteMovieName) {
                        currentMovieId = parseInt(card.dataset.movieId);
                        console.log('Found movieId from card:', currentMovieId);
                        break;
                    }
                }
            }

            if (!currentMovieId) {
                closeModals();
                return;
            }
        }

        try {
            // Show loading state on delete button
            const deleteBtn = document.getElementById('confirmDeleteBtn');
            const originalText = deleteBtn.innerHTML;
            deleteBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Deleting...';
            deleteBtn.disabled = true;

            const response = await fetch('MovieManagement.aspx/DeleteMovie', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ movieId: currentMovieId })
            });

            const result = await response.json();
            console.log('Delete response:', result);

            // Restore button state
            deleteBtn.innerHTML = originalText;
            deleteBtn.disabled = false;

            if (result.d) {
                const data = JSON.parse(result.d);
                if (data.success) {
                    showSuccess(data.message);
                    closeModals();
                    currentMovieId = null; // Reset the current movie ID
                    loadMovies(); // Refresh the list
                } else {
                    showError(data.message || 'Failed to delete movie');
                }
            } else {
                showError('Invalid response from server');
            }
        } catch (error) {
            console.error('Error deleting movie:', error);
            showError('Failed to delete movie: ' + error.message);

            // Restore button state on error
            const deleteBtn = document.getElementById('confirmDeleteBtn');
            deleteBtn.innerHTML = '<i class="fas fa-trash"></i> Delete Showtime';
            deleteBtn.disabled = false;
        }
    }
    async function saveMovie() {
        try {
            // Show loading state
            const saveBtn = document.getElementById('saveMovieBtn');
            const originalText = saveBtn.innerHTML;
            saveBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Saving...';
            saveBtn.disabled = true;

            // Validate form
            if (!validateMovieForm()) {
                saveBtn.innerHTML = originalText;
                saveBtn.disabled = false;
                return;
            }

            // Check for time conflicts on new movies
            if (!isEditing) {
                const hallId = document.getElementById('editShowtimeHall').value;
                const date = document.getElementById('editShowtimeDate').value;
                const startTime = document.getElementById('editShowtimeStart').value;
                const duration = document.getElementById('editMovieDuration').value;

                const conflictResponse = await fetch('MovieManagement.aspx/CheckTimeConflict', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        hallId: parseInt(hallId),
                        date: date,
                        startTime: startTime,
                        duration: parseInt(duration)
                    })
                });

                const conflictResult = await conflictResponse.json();
                if (conflictResult.d && JSON.parse(conflictResult.d).success) {
                    const conflictData = JSON.parse(conflictResult.d);
                    if (conflictData.hasConflict) {
                        showError('Cannot save: Time slot conflicts with existing showtime!');
                        saveBtn.innerHTML = originalText;
                        saveBtn.disabled = false;
                        return;
                    }
                }
            }

            // Prepare movie data
            const movieData = {
                MovieID: isEditing ? currentMovieId : 0,
                Title: document.getElementById('editMovieTitle').value.trim(),
                Duration: parseInt(document.getElementById('editMovieDuration').value),
                Genre: document.getElementById('editMovieGenre').value,
                Rating: document.getElementById('editMovieRating').value,
                Synopsis: document.getElementById('editMovieSynopsis').value.trim(),
                PosterUrl: document.getElementById('editMoviePosterUrl').value.trim(),
                BannerUrl: document.getElementById('editMovieBannerUrl').value.trim()
            };

            // Prepare showtime data (for new movies only)
            let showtimeData = null;
            if (!isEditing) {
                showtimeData = {
                    HallID: parseInt(document.getElementById('editShowtimeHall').value),
                    Date: document.getElementById('editShowtimeDate').value,
                    StartTime: document.getElementById('editShowtimeStart').value,
                    Price: parseFloat(document.getElementById('editShowtimePrice').value)
                };
            }

            // Save movie
            const response = await fetch('MovieManagement.aspx/SaveMovie', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    movieData: JSON.stringify(movieData),
                    showtimeData: showtimeData ? JSON.stringify(showtimeData) : null
                })
            });

            const result = await response.json();
            if (result.d && JSON.parse(result.d).success) {
                const responseData = JSON.parse(result.d);
                showSuccess(responseData.message);
                closeModals();
                loadMovies(); // Refresh the list
            } else {
                const error = JSON.parse(result.d);
                showError(error.message || 'Failed to save movie');
            }

            saveBtn.innerHTML = originalText;
            saveBtn.disabled = false;

        } catch (error) {
            console.error('Error saving movie:', error);
            showError('Failed to save movie: ' + error.message);

            const saveBtn = document.getElementById('saveMovieBtn');
            saveBtn.innerHTML = '<i class="fas fa-save"></i> Save Movie';
            saveBtn.disabled = false;
        }
    }

    function validateMovieForm() {
        const requiredFields = [
            { id: 'editMovieTitle', name: 'Movie Title' },
            { id: 'editMovieDuration', name: 'Duration' },
            { id: 'editMovieGenre', name: 'Genre' },
            { id: 'editMovieRating', name: 'Rating' }
        ];

        // Check if it's a new movie (not editing)
        if (!isEditing) {
            requiredFields.push(
                { id: 'editShowtimeCinema', name: 'Cinema' },
                { id: 'editShowtimeHall', name: 'Hall' },
                { id: 'editShowtimeDate', name: 'Date' },
                { id: 'editShowtimeStart', name: 'Start Time' },
                { id: 'editShowtimePrice', name: 'Seat Price' }
            );
        }

        for (let field of requiredFields) {
            const element = document.getElementById(field.id);
            if (!element.value.trim()) {
                showError(`${field.name} is required`);
                element.focus();
                return false;
            }
        }

        // Validate duration
        const duration = parseInt(document.getElementById('editMovieDuration').value);
        if (duration < 60 || duration > 300) {
            showError('Duration must be between 60 and 300 minutes');
            return false;
        }

        // Validate price for new movies
        if (!isEditing) {
            const price = parseFloat(document.getElementById('editShowtimePrice').value);
            if (price < 5 || price > 50) {
                showError('Seat price must be between RM 5.00 and RM 50.00');
                return false;
            }
        }

        return true;
    }

    function resetMovieForm() {
        // Reset all form fields
        document.getElementById('editMovieTitle').value = '';
        document.getElementById('editMovieDuration').value = '';
        document.getElementById('editMovieGenre').value = '';
        document.getElementById('editMovieRating').value = '';
        document.getElementById('editMovieSynopsis').value = '';
        document.getElementById('editMoviePosterUrl').value = '';
        document.getElementById('editMovieBannerUrl').value = '';

        // Reset showtime fields
        document.getElementById('editShowtimeCinema').value = '';
        document.getElementById('editShowtimeHall').value = '';
        document.getElementById('editShowtimeDate').value = '';
        document.getElementById('editShowtimeStart').value = '';
        document.getElementById('editShowtimeEnd').value = '';
        document.getElementById('editShowtimePrice').value = '';

        // Reset character counter
        document.getElementById('synopsisCount').textContent = '0';

        // Hide warnings and previews
        document.getElementById('timeConflictWarning').style.display = 'none';
        document.getElementById('posterPreview').style.display = 'none';
        document.getElementById('bannerPreview').style.display = 'none';
    }

    function closeModals() {
        // Hide all modals explicitly
        const modals = ['viewMovieModal', 'editMovieModal', 'deleteMovieModal'];
        modals.forEach(modalId => {
            const modal = document.getElementById(modalId);
            if (modal) {
                modal.style.display = 'none';
                console.log(`Closed modal: ${modalId}`); // Debug log
            }
        });
    }

    function showLoading(show) {
        const grid = document.getElementById('moviesGrid');

        if (show) {
            grid.innerHTML = `
                <div class="loading-spinner" style="display: flex;">
                    <i class="fas fa-spinner fa-spin"></i>
                    <span>Loading movies...</span>
                </div>
            `;
        } else {
            // Only clear if it's showing the loading spinner
            const spinner = grid.querySelector('.loading-spinner');
            if (spinner) {
                grid.innerHTML = '';
            }
        }
    }

    function showError(message) {
        // Create a better notification system
        const notification = document.createElement('div');
        notification.className = 'notification error';
        notification.innerHTML = `
            <i class="fas fa-exclamation-circle"></i>
            <span>${message}</span>
            <button class="close-notification" onclick="this.parentElement.remove()">
                <i class="fas fa-times"></i>
            </button>
        `;

        document.body.appendChild(notification);

        // Auto remove after 5 seconds
        setTimeout(() => {
            if (notification.parentElement) {
                notification.remove();
            }
        }, 5000);
    }

    function showSuccess(message) {
        // Create a better notification system
        const notification = document.createElement('div');
        notification.className = 'notification success';
        notification.innerHTML = `
            <i class="fas fa-check-circle"></i>
            <span>${message}</span>
            <button class="close-notification" onclick="this.parentElement.remove()">
                <i class="fas fa-times"></i>
            </button>
        `;

        document.body.appendChild(notification);

        // Auto remove after 3 seconds
        setTimeout(() => {
            if (notification.parentElement) {
                notification.remove();
            }
        }, 3000);
    }

    function formatDate(dateStr) {
        const date = new Date(dateStr);
        return date.toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric'
        });
    }

    function debounce(func, wait) {
        let timeout;
        return function executedFunction(...args) {
            const later = () => {
                clearTimeout(timeout);
                func(...args);
            };
            clearTimeout(timeout);
            timeout = setTimeout(later, wait);
        };
    }
</script>

    <style>

       body {
           background: linear-gradient(135deg, rgba(30, 30, 46, 0.95), rgba(41, 39, 40, 0.95));
           color: var(--text-color);
           font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
           margin: 0;
           padding: 0;
       }

       .movie-management-container {
           padding: 25px;
           min-height: calc(100vh - 100px);
           background: transparent;
       }

       /* Page Header */
       .page-header {
           display: flex;
           justify-content: space-between;
           align-items: flex-end;
           margin-bottom: 30px;
           flex-wrap: wrap;
           gap: 20px;
       }

       .page-title {
           margin: 0;
           color: var(--text-color);
           font-size: 30px;
           font-weight: 600;
       }

        /* Location Filter Section */
        .location-filter-section {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border-color);
        }

        .location-filter-header h3 {
            color: var(--text-color);
            margin: 0 0 1rem 0;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .location-filter-header i {
            color: var(--primary-red);
        }

        .location-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .location-btn {
            padding: 10px 20px;
            background: var(--darker-bg);
            border: 1px solid var(--border-color);
            color: var(--text-color);
            border-radius: var(--border-radius);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .location-btn:hover {
            background: rgba(255, 255, 255, 0.1);
        }

        .location-btn.active {
            background: var(--primary-gradient);
            border-color: transparent;
            color: white;
        }

        /* Filters Section */
        .filters-section {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border-color);
        }

        .filter-row {
            display: flex;
            align-items: end;
            gap: 1.5rem;
            flex-wrap: wrap;
        }

        .filter-group {
            flex: 1;
            min-width: 200px;
        }

        .filter-group label {
            display: block;
            color: var(--text-color);
            margin-bottom: 0.5rem;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .date-picker::-webkit-calendar-picker-indicator {
            filter: invert(1) brightness(0.8);
            cursor: pointer;
            opacity: 1;
        }
        .date-picker, .showtime-dropdown {
            width: 100%;
            padding: 0.75rem;
            background: var(--darker-bg);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            color: var(--text-color);
            font-size: 0.95rem;
        }

        .date-picker:focus, .showtime-dropdown:focus {
            outline: none;
            border-color: var(--primary-red);
        }

        .apply-filters-btn {
            padding: 0.75rem 1.5rem;
            background: var(--primary-gradient);
            color: white;
            border: none;
            border-radius: var(--border-radius);
            cursor: pointer;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            white-space: nowrap;
        }

        .apply-filters-btn:hover {
            opacity: 0.9;
            transform: translateY(-1px);
        }

        /* Selection Info */
        .selection-info {
            background: linear-gradient(135deg, rgba(58, 134, 255, 0.1), rgba(131, 56, 236, 0.1));
            border: 1px solid rgba(58, 134, 255, 0.2);
            border-radius: var(--border-radius);
            padding: 1rem;
            margin-bottom: 1.5rem;
            display: flex;
            gap: 2rem;
            flex-wrap: wrap;
        }

        .info-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--text-color);
            font-weight: 500;
        }

        /* Action Bar */
        .action-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            gap: 1rem;
        }

        .search-box {
            position: relative;
            flex: 1;
            max-width: 400px;
        }

        .search-box i {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
        }

        .search-box input {
            width: 100%;
            padding: 0.75rem 1rem 0.75rem 2.5rem;
            background: var(--darker-bg);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            color: var(--text-color);
            font-size: 0.95rem;
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary-red);
        }

        .add-movie-btn {
            padding: 0.75rem 1.5rem;
            background: var(--primary-mint);
            color: white;
            border: none;
            border-radius: var(--border-radius);
            cursor: pointer;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            white-space: nowrap;
        }

        .add-movie-btn:hover {
            opacity: 0.9;
            transform: translateY(-1px);
        }

        /* Loading Spinner */
        .loading-spinner {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 12vw;
            color: var(--text-muted);
            gap: 1rem;
        }

        .loading-spinner i {
            font-size: 2rem;
            color: var(--primary-red);
        }

        /* Movies Grid */
        .movies-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 1.5rem;
        }

        .no-movies {
            grid-column: 1 / -1;
            text-align: center;
            padding: 4rem;
            color: var(--text-muted);
        }

        .no-movies i {
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        .no-movies h3 {
            margin-bottom: 0.5rem;
        }

        /* Movie Card */
        .movie-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            overflow: hidden;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .movie-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(255, 77, 77, 0.3);
            border-color: var(--primary-red);
        }

        .movie-poster-container {
            position: relative;
            height: 400px;
            overflow: hidden;
        }

        .movie-poster {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: all 0.3s ease;
        }

        .movie-card:hover .movie-poster {
            transform: scale(1.05);
            filter: blur(2px);
        }

        .movie-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: all 0.3s ease;
        }

        .movie-card:hover .movie-overlay {
            opacity: 1;
        }

        .movie-actions {
            display: flex;
            gap: 0.75rem;
        }

        .action-btn {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .action-btn:hover {
            background: var(--primary-red);
            transform: scale(1.1);
        }

        .movie-info {
            padding: 1.25rem;
        }

        .movie-title {
            color: var(--text-color);
            font-size: 1.1rem;
            font-weight: 600;
            margin: 0 0 0.75rem 0;
            line-height: 1.4;
        }

        .movie-tags {
            display: flex;
            gap: 0.5rem;
            margin-bottom: 0.75rem;
            flex-wrap: wrap;
        }

        .tag {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .tag.duration {
            background: rgba(33, 158, 188, 0.2);
            color: var(--primary-blue);
            border: 1px solid rgba(33, 158, 188, 0.4);
        }

        .tag.genre {
            background: rgba(131, 56, 236, 0.2);
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.4);
        }

        .tag.hall {
            background: rgba(6, 214, 160, 0.2);
            color: var(--primary-mint);
            border: 1px solid rgba(6, 214, 160, 0.4);
        }

        .movie-status {
            margin-top: 0.75rem;
            padding-top: 0.75rem;
            border-top: 1px solid rgba(255, 77, 77, 0.2);
        }

        /* Status Badges */
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-badge.ended {
            background: rgba(255, 77, 77, 0.2);
            color: #ff4d4f;
            border: 1px solid rgba(255, 77, 77, 0.4);
        }

        .status-badge.upcoming {
            background: rgba(6, 214, 160, 0.2);
            color: var(--primary-mint);
            border: 1px solid rgba(6, 214, 160, 0.4);
        }

        .status-badge.on-show {
            background: rgba(131, 56, 236, 0.2);
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.4);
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
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
        }

        .modal-content {
            background: var(--card-bg);
            margin: 2% auto;
            border-radius: var(--border-radius);
            width: 90%;
            max-width: 900px;
            max-height: 90vh;
            overflow-y: auto;
            border: 1px solid var(--border-color);
        }

        .modal-content.small {
            max-width: 500px;
        }

        .modal-content.large {
            max-width: 1200px;
        }

        .modal-header {
            padding: 1.5rem;
            background: rgba(255, 255, 255, 0.05);
            border-bottom: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h4 {
            margin: 0;
            color: var(--text-color);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .close-modal {
            color: var(--text-muted);
            font-size: 1.5rem;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            padding: 0.25rem;
        }

        .close-modal:hover {
            color: var(--text-color);
        }

        .modal-body {
            padding: 2rem;
        }

        /* View Movie Details */
        .movie-details-container {
            display: flex;
            gap: 2rem;
            margin-bottom: 2rem;
        }

        .movie-poster-large {
            flex: 0 0 300px;
        }

        .movie-poster-large img {
            width: 100%;
            border-radius: var(--border-radius);
        }

        .movie-info-details {
            flex: 1;
        }

        .movie-info-details h2 {
            color: var(--text-color);
            margin: 0 0 1.5rem 0;
            font-size: 2rem;
        }

        .movie-meta {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .meta-row {
            display: flex;
            flex-direction: column;
            gap: 0.25rem;
        }

        .meta-label {
            color: var(--text-muted);
            font-size: 0.875rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .meta-value {
            color: var(--text-color);
            font-weight: 500;
        }

        .synopsis-section h4 {
            color: var(--text-color);
            margin: 0 0 0.75rem 0;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .synopsis-section p {
            color: var(--text-color);
            line-height: 1.6;
            margin: 0;
        }

        .filtered-info {
            background: rgba(255, 77, 77, 0.1);
            border: 1px solid rgba(255, 77, 77, 0.3);
            border-radius: var(--border-radius);
            padding: 1rem;
            margin-bottom: 1.5rem;
        }

        .filtered-info h4 {
            color: var(--text-color);
            margin: 0 0 0.75rem 0;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .filter-tags {
            display: flex;
            gap: 0.75rem;
            flex-wrap: wrap;
        }

        .filter-tag {
            padding: 0.5rem 1rem;
            background: rgba(255, 77, 77, 0.2);
            border: 1px solid rgba(255, 77, 77, 0.4);
            border-radius: 20px;
            color: var(--primary-red);
            font-size: 0.875rem;
            font-weight: 500;
        }

        .scheduled-showtimes h4 {
            color: var(--text-color);
            margin: 0 0 1rem 0;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .showtimes-list {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        .showtime-item {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            padding: 1rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .showtime-info {
            flex: 1;
        }

        .showtime-time {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 0.5rem;
        }

        .date {
            color: var(--primary-blue);
            font-weight: 600;
        }

        .time-range {
            color: var(--text-color);
            font-weight: 500;
        }

        .showtime-details {
            display: flex;
            gap: 1rem;
            color: var(--text-muted);
            font-size: 0.875rem;
        }

        .showtime-status {
            flex: 0 0 auto;
        }

        .no-showtimes {
            text-align: center;
            color: var(--text-muted);
            padding: 2rem;
            font-style: italic;
        }

        /* Form Styles */
        .form-section {
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .form-section h3 {
            color: var(--text-color);
            margin: 0 0 1.5rem 0;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 1.25rem;
        }

        .form-row {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .form-group {
            flex: 1;
        }

        .form-group.full-width {
            flex: 0 0 100%;
        }

        .form-group label {
            display: block;
            color: var(--text-color);
            margin-bottom: 0.5rem;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .form-control {
            width: 100%;
            padding: 0.75rem;
            background: var(--darker-bg);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            color: var(--text-color);
            font-size: 0.95rem;
            transition: all 0.3s ease;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary-red);
            box-shadow: 0 0 0 3px rgba(255, 77, 77, 0.1);
        }

        .form-control::placeholder {
            color: var(--text-muted);
        }

        textarea.form-control {
            resize: vertical;
            min-height: 100px;
        }

        .character-count {
            text-align: right;
            font-size: 0.75rem;
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        .file-upload-area {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1rem;
            flex-wrap: wrap;
        }

        .file-upload-btn {
            padding: 0.75rem 1.25rem;
            background: var(--primary-gradient);
            color: white;
            border: none;
            border-radius: var(--border-radius);
            cursor: pointer;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            font-size: 0.9rem;
            min-width: 140px;
            justify-content: center;
        }

        .file-upload-btn:hover {
            opacity: 0.9;
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(255, 77, 77, 0.3);
        }

        input[type="date"]::-webkit-calendar-picker-indicator,
        input[type="time"]::-webkit-calendar-picker-indicator {
            filter: invert(1) brightness(0.8);
            cursor: pointer;
            opacity: 1;
        }

        .file-upload-btn:active {
            transform: translateY(0);
            opacity: 0.8;
        }

        .file-name {
            color: var(--text-muted);
            font-size: 0.875rem;
            font-style: italic;
            flex: 1;
            min-width: 120px;
        }

        /* Replace the image-upload-section styles with: */
        .image-url-section {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2rem;
            margin-top: 1.5rem;
        }

        .url-group {
            display: flex;
            flex-direction: column;
        }

        .url-group label {
            color: var(--text-color);
            font-weight: 600;
            margin-bottom: 0.75rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.95rem;
        }

        .url-group label i {
            font-size: 1.1rem;
        }

        .url-group .form-control {
            margin-bottom: 1rem;
        }

        .image-preview {
            border: 2px dashed var(--border-color);
            border-radius: var(--border-radius);
            padding: 1rem;
            background: rgba(255, 255, 255, 0.02);
            text-align: center;
            transition: all 0.3s ease;
        }

        .image-preview:hover {
            border-color: var(--primary-blue);
            background: rgba(33, 158, 188, 0.05);
        }

        .image-preview img {
            width: 100%;
            max-height: 200px;
            object-fit: cover;
            border-radius: calc(var(--border-radius) - 2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
        }

        @media (max-width: 992px) {
            .image-url-section {
                grid-template-columns: 1fr;
                gap: 1.5rem;
            }
        }


        /* Notification System */
        .notification {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 10000;
            padding: 1rem 1.5rem;
            border-radius: var(--border-radius);
            color: white;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            min-width: 300px;
            max-width: 500px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
            backdrop-filter: blur(10px);
            animation: slideInRight 0.3s ease-out;
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .notification.success {
            background: linear-gradient(135deg, rgba(6, 214, 160, 0.9), rgba(17, 153, 142, 0.9));
            border-left: 4px solid var(--primary-mint);
        }

        .notification.error {
            background: linear-gradient(135deg, rgba(255, 77, 77, 0.9), rgba(220, 38, 38, 0.9));
            border-left: 4px solid var(--primary-red);
        }

        .notification i {
            font-size: 1.2rem;
            flex-shrink: 0;
        }

        .notification span {
            flex: 1;
            line-height: 1.4;
        }

        .close-notification {
            background: none;
            border: none;
            color: white;
            cursor: pointer;
            padding: 0.25rem;
            border-radius: 4px;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            flex-shrink: 0;
        }

        .close-notification:hover {
            background: rgba(255, 255, 255, 0.2);
        }

        @keyframes slideInRight {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }

        /* Responsive notifications */
        @media (max-width: 768px) {
            .notification {
                top: 10px;
                right: 10px;
                left: 10px;
                width: auto;
                min-width: auto;
            }
        }
        /* Warning Messages */
        .warning-message {
            background: rgba(255, 193, 7, 0.1);
            border: 1px solid rgba(255, 193, 7, 0.3);
            color: #ffc107;
            padding: 0.75rem;
            border-radius: var(--border-radius);
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin-top: 1rem;
        }

        .warning-text {
            color: var(--primary-red);
            font-size: 0.875rem;
            margin-top: 0.5rem;
        }

        /* Modal Footer */
        .modal-footer {
            padding: 1.5rem;
            background: rgba(255, 255, 255, 0.05);
            border-top: 1px solid var(--border-color);
            display: flex;
            justify-content: flex-end;
            gap: 1rem;
        }

        .modal-btn {
            padding: 0.75rem 1.5rem;
            border-radius: var(--border-radius);
            border: none;
            cursor: pointer;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            font-size: 0.95rem;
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

        .modal-btn:hover {
            opacity: 0.9;
            transform: translateY(-1px);
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .file-upload-area {
                flex-direction: column;
                align-items: stretch;
                gap: 0.75rem;
            }
    
            .file-upload-btn {
                min-width: auto;
                width: 100%;
            }
    
            .file-name {
                text-align: center;
                min-width: auto;
            }
        }
        @media (max-width: 1200px) {
            .movies-grid {
                grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            }
        }

        @media (max-width: 992px) {
            .movie-details-container {
                flex-direction: column;
            }

            .movie-poster-large {
                flex: 0 0 auto;
                max-width: 300px;
                margin: 0 auto;
            }

            .movie-meta {
                grid-template-columns: 1fr;
            }

            .form-row {
                flex-direction: column;
                gap: 1rem;
            }

            .image-upload-section {
                grid-template-columns: 1fr;
                gap: 1.5rem;
            }
        }

        @media (max-width: 768px) {
            .action-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .search-box {
                max-width: none;
            }

            .filter-row {
                flex-direction: column;
                gap: 1rem;
            }

            .selection-info {
                flex-direction: column;
                gap: 0.5rem;
            }

            .modal-content {
                width: 95%;
                margin: 5% auto;
            }

            .modal-body {
                padding: 1.5rem;
            }
        }

        @media (max-width: 576px) {
            .movies-grid {
                grid-template-columns: 1fr;
            }

            .location-buttons {
                flex-direction: column;
            }

            .location-btn {
                text-align: center;
            }

            .modal-footer {
                flex-direction: column;
            }
        }

        /* Scrollbar Styling */
        .modal-content::-webkit-scrollbar,
        .movie-management-container::-webkit-scrollbar {
            width: 8px;
        }

        .modal-content::-webkit-scrollbar-track,
        .movie-management-container::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
        }

        .modal-content::-webkit-scrollbar-thumb,
        .movie-management-container::-webkit-scrollbar-thumb {
            background: var(--primary-gradient);
            border-radius: 10px;
        }
    </style>
</asp:Content>
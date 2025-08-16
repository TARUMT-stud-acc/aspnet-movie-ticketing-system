<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="MovieManagement.aspx.cs" Inherits="MovieTicketingSystem.MovieManagement" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
     Manage Movies
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <div class="movie-management-container">

        
        <!-- Dashboard title -->
        <div class="page-title-container">
            <h1 class="page-title">Movie Management </h1>
        </div>

        <!-- Location Filter -->
        <div class="location-filter-section">
            <div class="location-filter-header">
                <h3><i class="fas fa-map-marker-alt"></i> Select Cinema</h3>
            </div>
            <div class="location-buttons">
                <button class="location-btn active" data-location="setapak">Setapak Central Cinema</button>
                <button class="location-btn" data-location="sunway">Sunway Pyramid Cinema</button>
                <button class="location-btn" data-location="midvalley">Mid Valley Cinema</button>
                <button class="location-btn" data-location="pavilion">Pavilion KL Cinema</button>
            </div>
        </div>

        <!-- Search and Add Movie -->
        <div class="action-bar">
            <div class="search-box">
                <i class="fas fa-search"></i>
                <input type="text" id="movieSearch" placeholder="Search movies..." />
            </div>
            <button class="add-movie-btn" id="addMovieBtn">
                <i class="fas fa-plus"></i> Add New Movie
            </button>
        </div>

        <!-- Movies Grid -->
        <div class="movies-grid" id="moviesGrid">
            <!-- Movies will be populated by JavaScript -->
        </div>
    </div>

    <!-- View Movie Modal -->
    <div id="viewMovieModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4>Movie Details - <span id="viewMovieTitle"></span></h4>
                <span class="close-modal">&times;</span>
            </div>
            <div class="modal-body">
                <div class="movie-details-container">
                    <div class="movie-poster-large">
                        <img id="viewMovieImage" src="" alt="Movie Poster">
                    </div>
                    <div class="movie-info">
                        <div class="info-row">
                            <span class="info-label">Cinema:</span>
                            <span class="info-value" id="viewMovieLocation"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Shows per day:</span>
                            <span class="info-value" id="viewMovieShows"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Hall:</span>
                            <span class="info-value" id="viewMovieHall"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Language:</span>
                            <span class="info-value" id="viewMovieLanguage"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Genre:</span>
                            <span class="info-value" id="viewMovieGenre"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Duration:</span>
                            <span class="info-value" id="viewMovieDuration"></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Rating:</span>
                            <span class="info-value" id="viewMovieRating"></span>
                        </div>
                        <div class="info-row full-width">
                            <span class="info-label">Description:</span>
                            <p class="info-value" id="viewMovieDescription"></p>
                        </div>
                        <div class="info-row full-width">
                            <span class="info-label">Show Times:</span>
                            <div class="show-times" id="viewMovieShowTimes"></div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button class="modal-btn manage-btn"><i class="fas fa-couch"></i> Manage Seat</button>
            </div>
        </div>
    </div>

    <!-- Add/Edit Movie Modal -->
    <div id="editMovieModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h4 id="editModalTitle">Add New Movie</h4>
                <span class="close-modal">&times;</span>
            </div>
            <div class="modal-body">
                <div class="form-container">
                    <div class="form-column">
                        <div class="form-group">
                            <label for="editMovieName">Movie Title</label>
                            <input type="text" id="editMovieName" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieLocation">Location</label>
                            <select id="editMovieLocation" class="form-control" required>
                                <option value="setapak">Setapak Central Cinema</option>
                                <option value="sunway">Sunway Pyramid Cinema</option>
                                <option value="midvalley">Mid Valley Cinema</option>
                                <option value="pavilion">Pavilion KL Cinema</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editMovieShows">Shows per day</label>
                            <input type="number" id="editMovieShows" class="form-control" min="1" max="10" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieHall">Hall</label>
                            <select id="editMovieHall" class="form-control" required>
                                <option value="Hall 1">Hall 1</option>
                                <option value="Hall 2">Hall 2</option>
                                <option value="Hall 3">Hall 3</option>
                                <option value="Hall 4">Hall 4</option>
                                <option value="Hall 5">Hall 5</option>
                                <option value="Hall 6">Hall 6</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editMovieStartDate">Start Date</label>
                            <input type="date" id="editMovieStartDate" class="form-control" min="" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieEndDate">End Date</label>
                            <input type="date" id="editMovieEndDate" class="form-control" min="" required>
                        </div>
                    </div>
                    <div class="form-column">
                        <div class="form-group">
                            <label for="editMovieLanguage">Language</label>
                            <select id="editMovieLanguage" class="form-control" required>
                                <option value="English">English</option>
                                <option value="Malay">Malay</option>
                                <option value="Chinese">Chinese</option>
                                <option value="Tamil">Tamil</option>
                                <option value="Hindi">Hindi</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editMovieGenre">Genre</label>
                            <select id="editMovieGenre" class="form-control" required>
                                <option value="Action">Action</option>
                                <option value="Comedy">Comedy</option>
                                <option value="Drama">Drama</option>
                                <option value="Sci-Fi">Sci-Fi</option>
                                <option value="Horror">Horror</option>
                                <option value="Romance">Romance</option>
                                <option value="Animation">Animation</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="editMovieDuration">Duration (minutes)</label>
                            <input type="number" id="editMovieDuration" class="form-control" min="60" max="240" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieRating">Rating</label>
                            <select id="editMovieRating" class="form-control" required>
                                <option value="G">G - General Audiences</option>
                                <option value="PG">PG - Parental Guidance</option>
                                <option value="NC-17">NC-17 - Adults Only</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-column full-width">
                        <div class="form-group">
                            <label for="editMovieImage">Poster Image URL</label>
                            <input type="text" id="editMovieImage" class="form-control" placeholder="https://example.com/poster.jpg" required>
                        </div>
                        <div class="form-group">
                            <label for="editMovieDescription">Description</label>
                            <textarea id="editMovieDescription" class="form-control" rows="4" required></textarea>
                        </div>
                    </div>
                </div>
                <div id="showTimesContainer" class="form-column full-width" style="display: none;">
                    <h4>Show Times</h4>
                    <div id="showTimesInputs"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button class="modal-btn save-btn"><i class="fas fa-save"></i> Save</button>
                <button class="modal-btn close-btn">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Schedule Show Modal -->
    <div id="scheduleShowModal" class="modal">
        <div class="modal-content small">
            <div class="modal-header">
                <h4>Schedule Show - <span id="scheduleMovieTitle"></span></h4>
                <span class="close-modal">&times;</span>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label for="scheduleDate">Date</label>
                    <input type="date" id="scheduleDate" class="form-control" required>
                </div>
                <div class="form-group">
                    <label for="scheduleTime">Time</label>
                    <select id="scheduleTime" class="form-control" required>
                        <option value="10:00">10:00 AM</option>
                        <option value="13:00">1:00 PM</option>
                        <option value="16:00">4:00 PM</option>
                        <option value="19:00">7:00 PM</option>
                        <option value="22:00">10:00 PM</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="scheduleHall">Hall</label>
                    <select id="scheduleHall" class="form-control" required>
                        <option value="Hall 1">Hall 1</option>
                        <option value="Hall 2">Hall 2</option>
                        <option value="Hall 3">Hall 3</option>
                        <option value="Hall 4">Hall 4</option>
                        <option value="Hall 5">Hall 5</option>
                        <option value="Hall 6">Hall 6</option>
                    </select>
                </div>
                <div id="scheduleError" class="error-message" style="color: red; display: none;"></div>
            </div>
            <div class="modal-footer">
                <button class="modal-btn proceed-btn"><i class="fas fa-arrow-right"></i> Proceed to Seat Management</button>
                <button class="modal-btn close-btn">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div id="deleteMovieModal" class="modal">
        <div class="modal-content small">
            <div class="modal-header">
                <h4>Confirm Deletion</h4>
                <span class="close-modal">&times;</span>
            </div>
            <div class="modal-body">
                <p>Are you sure you want to delete <span id="deleteMovieName"></span>?</p>
                <p class="text-warning">This action cannot be undone.</p>
            </div>
            <div class="modal-footer">
                <button class="modal-btn delete-btn"><i class="fas fa-trash"></i> Delete</button>
                <button class="modal-btn close-btn">Cancel</button>
            </div>
        </div>
    </div>

    <script>
        // Movie Data with show times and status
        const movieData = {
            setapak: [
                {
                    id: 1,
                    title: "Avengers",
                    image: "/Image/movie1.jpg",
                    shows: 3,
                    hall: "Hall 1",
                    language: "English",
                    genre: "Action",
                    duration: 181,
                    rating: "PG-13",
                    description: "After the devastating events of Avengers: Infinity War, the universe is in ruins. With the help of remaining allies, the Avengers assemble once more in order to reverse Thanos' actions and restore balance to the universe.",
                    startDate: "2023-06-01",
                    endDate: "2023-07-15",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 1" }
                    ]
                },
                {
                    id: 2,
                    title: "Spider-Man",
                    image: "/Image/movie2.jpg",
                    shows: 2,
                    hall: "Hall 3",
                    language: "English",
                    genre: "Action",
                    duration: 148,
                    rating: "PG-13",
                    description: "With Spider-Man's identity now revealed, Peter asks Doctor Strange for help. When a spell goes wrong, dangerous foes from other worlds start to appear, forcing Peter to discover what it truly means to be Spider-Man.",
                    startDate: "2023-06-10",
                    endDate: "2023-07-10",
                    showTimes: [
                        { date: "2023-06-15", time: "13:00", hall: "Hall 3" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 3" }
                    ]
                },
                {
                    id: 3,
                    title: "Top Gun",
                    image: "/Image/movie3.jpg",
                    shows: 3,
                    hall: "Hall 4",
                    language: "English",
                    genre: "Action",
                    duration: 131,
                    rating: "PG-13",
                    description: "After more than thirty years of service as one of the Navy's top aviators, Pete Mitchell is where he belongs, pushing the envelope as a courageous test pilot and dodging the advancement in rank that would ground him.",
                    startDate: "2023-07-01",
                    endDate: "2023-08-15",
                    showTimes: []
                },
                {
                    id: 4,
                    title: "Barbie",
                    image: "/Image/movie4.jpg",
                    shows: 2,
                    hall: "Hall 6",
                    language: "English",
                    genre: "Comedy",
                    duration: 114,
                    rating: "PG-13",
                    description: "Barbie suffers a crisis that leads her to question her world and her existence, and to embark on a journey to the real world.",
                    startDate: "2023-06-05",
                    endDate: "2023-07-20",
                    showTimes: [
                        { date: "2023-06-15", time: "16:00", hall: "Hall 6" },
                        { date: "2023-06-15", time: "22:00", hall: "Hall 6" }
                    ]
                },
                {
                    id: 5,
                    title: "Dune: Part Two",
                    image: "/Image/movie5.jpg",
                    shows: 1,
                    hall: "Hall 5",
                    language: "English",
                    genre: "Sci-Fi",
                    duration: 166,
                    rating: "PG-13",
                    description: "Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.",
                    startDate: "2023-08-01",
                    endDate: "2023-09-15",
                    showTimes: []
                }
            ],
            sunway: [
                {
                    id: 6,
                    title: "Barbie",
                    image: "/Image/movie4.jpg",
                    shows: 4,
                    hall: "Hall 1",
                    language: "English",
                    genre: "Comedy",
                    duration: 114,
                    rating: "PG-13",
                    description: "Barbie suffers a crisis that leads her to question her world and her existence, and to embark on a journey to the real world.",
                    startDate: "2023-06-05",
                    endDate: "2023-07-20",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 1" }
                    ]
                },
                {
                    id: 7,
                    title: "Oppenheimer",
                    image: "/Image/movie6.jpg",
                    shows: 3,
                    hall: "Hall 2",
                    language: "English",
                    genre: "Drama",
                    duration: 180,
                    rating: "R",
                    description: "The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.",
                    startDate: "2023-06-10",
                    endDate: "2023-07-30",
                    showTimes: [
                        { date: "2023-06-15", time: "13:00", hall: "Hall 2" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 2" },
                        { date: "2023-06-15", time: "22:00", hall: "Hall 2" }
                    ]
                },
                {
                    id: 8,
                    title: "The Flash",
                    image: "/Image/movie7.jpg",
                    shows: 2,
                    hall: "Hall 3",
                    language: "English",
                    genre: "Action",
                    duration: 144,
                    rating: "PG-13",
                    description: "Barry Allen uses his super speed to change the past, but his attempt to save his family creates a world without super heroes, forcing him to race for his life in order to save the future.",
                    startDate: "2023-07-15",
                    endDate: "2023-08-30",
                    showTimes: []
                },
                {
                    id: 9,
                    title: "Elemental",
                    image: "/Image/movie8.jpg",
                    shows: 3,
                    hall: "Hall 4",
                    language: "English",
                    genre: "Animation",
                    duration: 102,
                    rating: "PG",
                    description: "In a city where fire, water, land, and air residents live together, a fiery young woman and a go-with-the-flow guy discover something elemental: how much they actually have in common.",
                    startDate: "2023-06-01",
                    endDate: "2023-07-15",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 4" }
                    ]
                }
            ],
            midvalley: [
                {
                    id: 10,
                    title: "Mission Impossible",
                    image: "/Image/movie9.jpg",
                    shows: 4,
                    hall: "Hall 1",
                    language: "English",
                    genre: "Action",
                    duration: 163,
                    rating: "PG-13",
                    description: "Ethan Hunt and his IMF team must track down a dangerous weapon before it falls into the wrong hands.",
                    startDate: "2023-06-10",
                    endDate: "2023-07-25",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 1" }
                    ]
                },
                {
                    id: 11,
                    title: "Transformers",
                    image: "/Image/movie10.jpg",
                    shows: 3,
                    hall: "Hall 2",
                    language: "English",
                    genre: "Action",
                    duration: 127,
                    rating: "PG-13",
                    description: "An ancient struggle between two Cybertronian races, the heroic Autobots and the evil Decepticons, comes to Earth, with a clue to the ultimate power held by a teenager.",
                    startDate: "2023-07-01",
                    endDate: "2023-08-15",
                    showTimes: []
                },
                {
                    id: 12,
                    title: "Fast X",
                    image: "/Image/movie11.jpg",
                    shows: 3,
                    hall: "Hall 3",
                    language: "English",
                    genre: "Action",
                    duration: 141,
                    rating: "PG-13",
                    description: "Dom Toretto and his family are targeted by the vengeful son of drug kingpin Hernan Reyes.",
                    startDate: "2023-06-05",
                    endDate: "2023-07-20",
                    showTimes: [
                        { date: "2023-06-15", time: "13:00", hall: "Hall 3" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 3" },
                        { date: "2023-06-15", time: "22:00", hall: "Hall 3" }
                    ]
                },
                {
                    id: 13,
                    title: "The Little Mermaid",
                    image: "/Image/movie12.jpg",
                    shows: 2,
                    hall: "Hall 4",
                    language: "English",
                    genre: "Animation",
                    duration: 135,
                    rating: "PG",
                    description: "A mermaid princess makes a Faustian bargain in an attempt to become human and win a prince's love.",
                    startDate: "2023-05-20",
                    endDate: "2023-07-10",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 4" }
                    ]
                }
            ],
            pavilion: [
                {
                    id: 14,
                    title: "John Wick 4",
                    image: "/Image/movie13.jpg",
                    shows: 5,
                    hall: "Hall 1",
                    language: "English",
                    genre: "Action",
                    duration: 169,
                    rating: "R",
                    description: "John Wick uncovers a path to defeating The High Table. But before he can earn his freedom, Wick must face off against a new enemy with powerful alliances across the globe and forces that turn old friends into foes.",
                    startDate: "2023-06-01",
                    endDate: "2023-07-30",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 1" },
                        { date: "2023-06-15", time: "22:00", hall: "Hall 1" }
                    ]
                },
                {
                    id: 15,
                    title: "Guardians 3",
                    image: "/Image/movie14.jpg",
                    shows: 4,
                    hall: "Hall 2",
                    language: "English",
                    genre: "Action",
                    duration: 150,
                    rating: "PG-13",
                    description: "Still reeling from the loss of Gamora, Peter Quill rallies his team to defend the universe and one of their own - a mission that could mean the end of the Guardians if not successful.",
                    startDate: "2023-05-15",
                    endDate: "2023-07-20",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 2" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 2" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 2" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 2" }
                    ]
                },
                {
                    id: 16,
                    title: "Ant-Man 3",
                    image: "/Image/movie15.jpg",
                    shows: 3,
                    hall: "Hall 3",
                    language: "English",
                    genre: "Action",
                    duration: 125,
                    rating: "PG-13",
                    description: "Scott Lang and Hope Van Dyne are dragged into the Quantum Realm, along with Hope's parents and Scott's daughter Cassie. Together they must find a way to escape, but what secrets is Hope's mother hiding?",
                    startDate: "2023-07-10",
                    endDate: "2023-08-25",
                    showTimes: []
                },
                {
                    id: 17,
                    title: "Super Mario Bros",
                    image: "/Image/movie16.jpg",
                    shows: 4,
                    hall: "Hall 4",
                    language: "English",
                    genre: "Animation",
                    duration: 92,
                    rating: "PG",
                    description: "The story of The Super Mario Bros. on their journey through the Mushroom Kingdom.",
                    startDate: "2023-04-20",
                    endDate: "2023-07-15",
                    showTimes: [
                        { date: "2023-06-15", time: "10:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "13:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "16:00", hall: "Hall 4" },
                        { date: "2023-06-15", time: "19:00", hall: "Hall 4" }
                    ]
                }
            ]
        };

        // Current state
        let currentLocation = 'setapak';
        let currentMovies = [];
        let currentMovieId = null;
        let isEditing = false;
        let selectedShowTime = null;

        // Initialize the page
        document.addEventListener('DOMContentLoaded', function () {
            // Set minimum dates for date inputs
            const today = new Date();
            const tomorrow = new Date(today);
            tomorrow.setDate(tomorrow.getDate() + 1);
            const tomorrowStr = tomorrow.toISOString().split('T')[0];

            document.getElementById('editMovieStartDate').min = tomorrowStr;
            document.getElementById('editMovieEndDate').min = tomorrowStr;
            document.getElementById('scheduleDate').min = tomorrowStr;

            // Load initial data
            loadMovies(currentLocation);

            // Setup event listeners
            setupEventListeners();
        });

        // Load movies for a location
        function loadMovies(location) {
            currentLocation = location;
            currentMovies = movieData[location] || [];

            // Update active location button
            document.querySelectorAll('.location-btn').forEach(btn => {
                btn.classList.toggle('active', btn.dataset.location === location);
            });

            // Render movies
            renderMovies(currentMovies);
        }

        // Render movies to the grid
        function renderMovies(movies) {
            const grid = document.getElementById('moviesGrid');
            grid.innerHTML = '';

            if (movies.length === 0) {
                grid.innerHTML = '<div class="no-movies">No movies found for this location</div>';
                return;
            }

            movies.forEach(movie => {
                const movieCard = document.createElement('div');
                movieCard.className = 'movie-card';

                movieCard.innerHTML = `
                    <div class="movie-poster">
                        <img src="${movie.image}" alt="${movie.title}">
                        <div class="movie-overlay"></div>
                        <div class="movie-actions">
                            <button class="action-btn view-btn" data-id="${movie.id}"><i class="fas fa-eye"></i></button>
                            <button class="action-btn edit-btn" data-id="${movie.id}"><i class="fas fa-edit"></i></button>
                            <button class="action-btn delete-btn" data-id="${movie.id}"><i class="fas fa-trash"></i></button>
                        </div>
                    </div>
                    <div class="movie-info">
                        <h4 class="movie-title">${movie.title}</h4>
                        <div class="movie-tags">
                            <span class="tag language">${movie.language}</span>
                            <span class="tag genre">${movie.genre}</span>
                        </div>
                        <div class="shows-count"><i class="fas fa-ticket-alt"></i> ${movie.shows} shows/day</div>
                    </div>
                `;
                grid.appendChild(movieCard);
            });
        }

        // Setup event listeners
        function setupEventListeners() {
            // Location buttons
            document.querySelectorAll('.location-btn').forEach(btn => {
                btn.addEventListener('click', function () {
                    loadMovies(this.dataset.location);
                });
            });

            // Search functionality
            document.getElementById('movieSearch').addEventListener('input', function () {
                const searchTerm = this.value.toLowerCase();
                if (searchTerm === '') {
                    renderMovies(currentMovies);
                } else {
                    const filtered = currentMovies.filter(movie =>
                        movie.title.toLowerCase().includes(searchTerm)
                    );
                    renderMovies(filtered);
                }
            });

            // Add new movie button
            document.getElementById('addMovieBtn').addEventListener('click', function () {
                isEditing = false;
                currentMovieId = null;
                document.getElementById('editModalTitle').textContent = 'Add New Movie';
                resetEditForm();
                document.getElementById('editMovieModal').style.display = 'block';
            });

            // View buttons (using event delegation)
            document.getElementById('moviesGrid').addEventListener('click', function (e) {
                if (e.target.closest('.view-btn')) {
                    const movieId = parseInt(e.target.closest('.view-btn').dataset.id);
                    showViewModal(movieId);
                }
            });

            // Edit buttons
            document.getElementById('moviesGrid').addEventListener('click', function (e) {
                if (e.target.closest('.edit-btn')) {
                    const movieId = parseInt(e.target.closest('.edit-btn').dataset.id);
                    showEditModal(movieId);
                }
            });

            // Delete buttons
            document.getElementById('moviesGrid').addEventListener('click', function (e) {
                if (e.target.closest('.delete-btn')) {
                    const movieId = parseInt(e.target.closest('.delete-btn').dataset.id);
                    showDeleteModal(movieId);
                }
            });

            // Save movie
            document.querySelector('#editMovieModal .save-btn').addEventListener('click', saveMovie);

            // Confirm delete
            document.querySelector('#deleteMovieModal .delete-btn').addEventListener('click', function () {
                deleteMovie();
            });

            // Close modals
            document.querySelectorAll('.close-modal, .close-btn').forEach(btn => {
                btn.addEventListener('click', function () {
                    document.getElementById('viewMovieModal').style.display = 'none';
                    document.getElementById('editMovieModal').style.display = 'none';
                    document.getElementById('deleteMovieModal').style.display = 'none';
                    document.getElementById('scheduleShowModal').style.display = 'none';
                });
            });

            // Manage seat button
            document.querySelector('.manage-btn')?.addEventListener('click', function () {
                const movieId = currentMovieId;
                const movie = currentMovies.find(m => m.id === movieId);
                if (!movie || !selectedShowTime) {
                    alert('Please select a showtime first.');
                    return;
                }

                // Redirect to SeatManagement page with parameters
                const params = new URLSearchParams();
                params.append('movieId', movieId);
                params.append('movieTitle', movie.title);
                params.append('date', selectedShowTime.date);
                params.append('time', selectedShowTime.time);
                params.append('hall', selectedShowTime.hall);
                params.append('location', currentLocation);

                window.location.href = `SeatManagement.aspx?${params.toString()}`;
            });

            // Show times input when shows per day changes
            document.getElementById('editMovieShows').addEventListener('change', function () {
                const shows = parseInt(this.value);
                const container = document.getElementById('showTimesInputs');
                container.innerHTML = '';

                if (shows > 0) {
                    document.getElementById('showTimesContainer').style.display = 'block';

                    for (let i = 0; i < shows; i++) {
                        const div = document.createElement('div');
                        div.className = 'form-group';
                        div.innerHTML = `
                            <label>Show ${i + 1}</label>
                            <div class="show-time-inputs">
                                <input type="date" class="form-control show-date" min="${new Date().toISOString().split('T')[0]}" required>
                                <select class="form-control show-time" required>
                                    <option value="10:00">10:00 AM</option>
                                    <option value="13:00">1:00 PM</option>
                                    <option value="16:00">4:00 PM</option>
                                    <option value="19:00">7:00 PM</option>
                                    <option value="22:00">10:00 PM</option>
                                </select>
                            </div>
                        `;
                        container.appendChild(div);
                    }
                } else {
                    document.getElementById('showTimesContainer').style.display = 'none';
                }
            });

            // Close when clicking outside modal
            window.addEventListener('click', function (event) {
                if (event.target === document.getElementById('viewMovieModal')) {
                    document.getElementById('viewMovieModal').style.display = 'none';
                }
                if (event.target === document.getElementById('editMovieModal')) {
                    document.getElementById('editMovieModal').style.display = 'none';
                }
                if (event.target === document.getElementById('deleteMovieModal')) {
                    document.getElementById('deleteMovieModal').style.display = 'none';
                }
                if (event.target === document.getElementById('scheduleShowModal')) {
                    document.getElementById('scheduleShowModal').style.display = 'none';
                }
            });
        }

        // Show view modal
        function showViewModal(movieId) {
            const movie = currentMovies.find(m => m.id === movieId);
            if (!movie) return;

            currentMovieId = movieId;
            selectedShowTime = null;

            document.getElementById('viewMovieTitle').textContent = movie.title;
            document.getElementById('viewMovieImage').src = movie.image;
            document.getElementById('viewMovieImage').alt = movie.title;
            document.getElementById('viewMovieLocation').textContent = getLocationName(currentLocation);
            document.getElementById('viewMovieShows').textContent = movie.shows;
            document.getElementById('viewMovieHall').textContent = movie.hall;
            document.getElementById('viewMovieLanguage').textContent = movie.language;
            document.getElementById('viewMovieGenre').textContent = movie.genre;
            document.getElementById('viewMovieDuration').textContent = `${movie.duration} minutes`;
            document.getElementById('viewMovieRating').textContent = movie.rating;
            document.getElementById('viewMovieDescription').textContent = movie.description;

            // Show times
            const showTimesContainer = document.getElementById('viewMovieShowTimes');
            showTimesContainer.innerHTML = '';

            if (movie.showTimes.length > 0) {
                movie.showTimes.forEach(st => {
                    const showTimeElement = document.createElement('div');
                    showTimeElement.className = 'show-time-item';
                    showTimeElement.innerHTML = `
                        <span>${formatDate(st.date)} at ${formatTime(st.time)} in ${st.hall}</span>
                    `;

                    // Make the show time clickable
                    showTimeElement.addEventListener('click', function () {
                        // Remove active class from all show times
                        document.querySelectorAll('.show-time-item').forEach(item => {
                            item.classList.remove('active');
                        });

                        // Add active class to clicked show time
                        this.classList.add('active');

                        // Store the selected show time
                        selectedShowTime = st;
                    });

                    showTimesContainer.appendChild(showTimeElement);
                });
            } else {
                showTimesContainer.innerHTML = '<p>No shows scheduled yet</p>';
            }

            document.getElementById('viewMovieModal').style.display = 'block';
        }

        // Show edit modal
        function showEditModal(movieId) {
            const movie = currentMovies.find(m => m.id === movieId);
            if (!movie) return;

            isEditing = true;
            currentMovieId = movieId;
            document.getElementById('editModalTitle').textContent = `Edit ${movie.title}`;

            // Fill form with movie data
            document.getElementById('editMovieName').value = movie.title;
            document.getElementById('editMovieLocation').value = currentLocation;
            document.getElementById('editMovieShows').value = movie.shows;
            document.getElementById('editMovieHall').value = movie.hall;
            document.getElementById('editMovieLanguage').value = movie.language;
            document.getElementById('editMovieGenre').value = movie.genre;
            document.getElementById('editMovieDuration').value = movie.duration;
            document.getElementById('editMovieRating').value = movie.rating;
            document.getElementById('editMovieImage').value = movie.image;
            document.getElementById('editMovieDescription').value = movie.description;
            document.getElementById('editMovieStartDate').value = movie.startDate;
            document.getElementById('editMovieEndDate').value = movie.endDate;

            // Trigger shows per day change to populate show times
            document.getElementById('editMovieShows').dispatchEvent(new Event('change'));

            // Fill show times if they exist
            if (movie.showTimes.length > 0) {
                const showDateInputs = document.querySelectorAll('.show-date');
                const showTimeInputs = document.querySelectorAll('.show-time');

                movie.showTimes.forEach((st, index) => {
                    if (index < showDateInputs.length) {
                        showDateInputs[index].value = st.date;
                        showTimeInputs[index].value = st.time;
                    }
                });
            }

            document.getElementById('editMovieModal').style.display = 'block';
        }

        // Reset edit form
        function resetEditForm() {
            document.getElementById('editMovieName').value = '';
            document.getElementById('editMovieLocation').value = currentLocation;
            document.getElementById('editMovieShows').value = 1;
            document.getElementById('editMovieHall').value = 'Hall 1';
            document.getElementById('editMovieLanguage').value = 'English';
            document.getElementById('editMovieGenre').value = 'Action';
            document.getElementById('editMovieDuration').value = 120;
            document.getElementById('editMovieRating').value = 'PG-13';
            document.getElementById('editMovieImage').value = 'https://via.placeholder.com/300x450?text=Movie+Poster';
            document.getElementById('editMovieDescription').value = '';

            const today = new Date();
            const tomorrow = new Date(today);
            tomorrow.setDate(tomorrow.getDate() + 1);
            const tomorrowStr = tomorrow.toISOString().split('T')[0];

            document.getElementById('editMovieStartDate').value = tomorrowStr;
            document.getElementById('editMovieEndDate').value = tomorrowStr;

            // Trigger shows per day change
            document.getElementById('editMovieShows').dispatchEvent(new Event('change'));
        }

        // Save movie (add or edit)
        function saveMovie() {
            // Get form values
            const title = document.getElementById('editMovieName').value.trim();
            const location = document.getElementById('editMovieLocation').value;
            const shows = parseInt(document.getElementById('editMovieShows').value);
            const hall = document.getElementById('editMovieHall').value;
            const language = document.getElementById('editMovieLanguage').value;
            const genre = document.getElementById('editMovieGenre').value;
            const duration = parseInt(document.getElementById('editMovieDuration').value);
            const rating = document.getElementById('editMovieRating').value;
            const image = document.getElementById('editMovieImage').value.trim();
            const description = document.getElementById('editMovieDescription').value.trim();
            const startDate = document.getElementById('editMovieStartDate').value;
            const endDate = document.getElementById('editMovieEndDate').value;

            // Get show times
            const showTimes = [];
            const showDateInputs = document.querySelectorAll('.show-date');
            const showTimeInputs = document.querySelectorAll('.show-time');

            showDateInputs.forEach((dateInput, index) => {
                if (dateInput.value && showTimeInputs[index].value) {
                    showTimes.push({
                        date: dateInput.value,
                        time: showTimeInputs[index].value,
                        hall: hall
                    });
                }
            });

            // Validate
            if (!title || !image || !startDate || !endDate) {
                alert('Please fill in all required fields');
                return;
            }

            // Validate show times
            if (showTimes.length !== shows) {
                alert(`Please select all ${shows} show times`);
                return;
            }

            // Check for hall conflicts
            const isConflict = showTimes.some(st => {
                return movieData[location].some(m => {
                    if (isEditing && m.id === currentMovieId) return false;
                    return m.showTimes.some(mst =>
                        mst.date === st.date &&
                        mst.time === st.time &&
                        mst.hall === st.hall
                    );
                });
            });

            if (isConflict) {
                alert('One or more show times conflict with existing shows in the same hall');
                return;
            }

            const movieDataObj = {
                title,
                shows,
                hall,
                language,
                genre,
                duration,
                rating,
                image,
                description,
                startDate,
                endDate,
                showTimes
            };

            if (isEditing) {
                // Update existing movie
                const movieIndex = currentMovies.findIndex(m => m.id === currentMovieId);
                if (movieIndex !== -1) {
                    // Keep the same ID
                    movieDataObj.id = currentMovieId;
                    currentMovies[movieIndex] = movieDataObj;

                    // Also update in the main data structure
                    const mainMovieIndex = movieData[location].findIndex(m => m.id === currentMovieId);
                    if (mainMovieIndex !== -1) {
                        movieData[location][mainMovieIndex] = movieDataObj;
                    }
                }
            } else {
                // Add new movie
                const newId = Math.max(...movieData[location].map(m => m.id), 0) + 1;
                movieDataObj.id = newId;
                currentMovies.push(movieDataObj);
                movieData[location].push(movieDataObj);
            }

            // Re-render movies
            renderMovies(currentMovies);

            // Close modal
            document.getElementById('editMovieModal').style.display = 'none';

            // Show success message
            alert(`Movie ${isEditing ? 'updated' : 'added'} successfully!`);
        }

        // Show delete confirmation modal
        function showDeleteModal(movieId) {
            const movie = currentMovies.find(m => m.id === movieId);
            if (!movie) return;

            currentMovieId = movieId;
            document.getElementById('deleteMovieName').textContent = movie.title;
            document.getElementById('deleteMovieModal').style.display = 'block';
        }

        // Delete movie
        function deleteMovie() {
            if (!currentMovieId) return;

            // Remove from current movies
            currentMovies = currentMovies.filter(m => m.id !== currentMovieId);

            // Remove from the main data structure
            movieData[currentLocation] = movieData[currentLocation].filter(m => m.id !== currentMovieId);

            // Re-render movies
            renderMovies(currentMovies);

            // Close modal
            document.getElementById('deleteMovieModal').style.display = 'none';
            currentMovieId = null;

            // Show success message
            alert('Movie deleted successfully!');
        }

        // Helper function to get location name
        function getLocationName(locationKey) {
            const locations = {
                setapak: "Setapak",
                sunway: "Sunway Pyramid",
                midvalley: "Mid Valley",
                pavilion: "Pavilion KL"
            };
            return locations[locationKey] || locationKey;
        }

        // Format date
        function formatDate(dateStr) {
            const date = new Date(dateStr);
            return date.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
        }

        // Format time
        function formatTime(timeStr) {
            const [hours, minutes] = timeStr.split(':');
            const hour = parseInt(hours);
            const period = hour >= 12 ? 'PM' : 'AM';
            const displayHour = hour % 12 || 12;
            return `${displayHour}:${minutes} ${period}`;
        }
    </script>

    <style>
        /* Movie Management Styles */
        .movie-management-container {
            padding: 20px;
            height: calc(100vh - 100px);
            overflow-y: auto;
            padding-right: 30px;
        }
        
        .movie-management-container::-webkit-scrollbar {
            width: 8px;
        }

        .movie-management-container::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
        }

        .movie-management-container::-webkit-scrollbar-thumb {
            background: var(--primary-gradient);
            border-radius: 10px;
        }
        
        /* Location Filter */
        .location-filter-section {
            background-color: var(--card-bg);
            border-radius: var(--border-radius);
            padding: 20px;
            margin-bottom: 20px;
            border: 1px solid var(--border-color);
        }
        
        .location-filter-header {
            display: flex;
            align-items: center;
            margin-bottom: 15px;
        }
        
        .location-filter-header h3 {
            margin: 0;
            color: var(--text-color);
            font-size: 18px;
            display: flex;
            align-items: center;
            gap: 10px;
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
            background-color: var(--darker-bg);
            border: 1px solid var(--border-color);
            color: var(--text-color);
            border-radius: var(--border-radius);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .location-btn:hover {
            background-color: rgba(255, 255, 255, 0.1);
        }
        
        .location-btn.active {
            background: var(--primary-gradient);
            border-color: transparent;
            color: white;
        }
        
        /* Action Bar */
        .action-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .search-box {
            position: relative;
            width: 300px;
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
            padding: 10px 15px 10px 40px;
            background-color: var(--darker-bg);
            border: 1px solid var(--border-color);
            border-radius: var(--border-radius);
            color: var(--text-color);
        }
        
        .search-box input:focus {
            outline: none;
            border-color: var(--primary-red);
        }
        
        .add-movie-btn {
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
        
        .add-movie-btn:hover {
            opacity: 0.9;
            transform: translateY(-2px);
        }
        
        /* Movies Grid */
        .movies-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }
        
        .no-movies {
            grid-column: 1 / -1;
            text-align: center;
            padding: 40px;
            color: var(--text-muted);
        }

        .movie-card {
            background-color: var(--card-bg);
            border-radius: var(--border-radius);
            overflow: hidden;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        
        .movie-card:hover {
            box-shadow: 0 8px 30px rgba(255, 77, 77, 0.3);
            transform: translateY(-5px);
            border-color: var(--primary-red);
        }
        
        .movie-poster {
            position: relative;
            height: 0;
            padding-bottom: 120%;
            overflow: hidden;
        }
        
        .movie-poster img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: all 0.3s ease;
        }
        
        .movie-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.3);
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .movie-card:hover .movie-overlay {
            opacity: 1;
        }
        
        .movie-actions {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            display: flex;
            gap: 10px;
            opacity: 0;
            transition: opacity 0.3s ease;
            z-index: 2;
        }
        
        .movie-card:hover .movie-actions {
            opacity: 1;
        }
        
        .movie-actions .action-btn {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background-color: rgba(0, 0, 0, 0.7);
            color: white;
            border: none;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .movie-actions .action-btn:hover {
            background-color: var(--primary-red);
            transform: scale(1.1);
        }
        
        .movie-info {
            padding: 16px;
            background: linear-gradient(135deg, rgba(30, 30, 30, 0.8), rgba(20, 20, 20, 0.9));
        }
        
        .movie-title {
            margin: 0 0 8px 0;
            font-size: 18px;
            font-weight: 600;
            white-space: normal;
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            min-height: 30px;
            color: var(--text-color);
            line-height: 1.3;
        }
        
        .movie-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            margin-bottom: 12px;
        }
        
        .tag {
            padding: 4px 10px;
            border-radius: var(--border-radius);
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .tag.language {
            background-color: rgba(6, 214, 160, 0.2);
            background: linear-gradient(135deg, rgba(6, 214, 160, 0.3), rgba(6, 214, 160, 0.1));
            color: var(--primary-mint);
            border: 1px solid rgba(6, 214, 160, 0.4);
        }
        
        .tag.genre {
            background: linear-gradient(135deg, rgba(131, 56, 236, 0.3), rgba(131, 56, 236, 0.1));
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.4);
        }
        
        .shows-count {
            font-size: 15px;
            color: var(--primary-red);
            display: flex;
            align-items: center;
            gap: 6px;
            font-weight: 600;
            padding: 6px 0;
            border-top: 1px solid rgba(255, 77, 77, 0.2);
            margin-top: 8px;
            padding-top: 12px;
        }
        
        .shows-count i {
            color: var(--primary-red);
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
            max-width: 800px;
            border: 1px solid var(--border-color);
            overflow: hidden;
            max-height: 90vh;
            overflow-y: auto;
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
        
        .movie-details-container {
            display: flex;
            gap: 20px;
        }
        
        .movie-poster-large {
            flex: 0 0 300px;
        }
        
        .movie-poster-large img {
            width: 100%;
            border-radius: var(--border-radius);
        }
        
        .movie-info {
            flex: 1;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }
        
        .info-row {
            margin-bottom: 10px;
        }
        
        .info-row.full-width {
            grid-column: 1 / -1;
        }
        
        .info-label {
            display: block;
            font-size: 14px;
            color: var(--text-muted);
            margin-bottom: 3px;
        }
        
        .info-value {
            font-weight: 500;
        }
        
        .show-times {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-top: 5px;
        }
        
        .show-time-item {
            padding: 8px;
            background-color: rgba(255, 255, 255, 0.05);
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.05s ease;
        }
        
        .show-time-item:hover {
            background-color: rgba(255, 255, 255, 0.1);
        }
        
        .show-time-item.active {
            background-color: rgba(255, 91, 102, 0.2);
            border-left: 3px solid var(--primary-red);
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
        
        .modal-btn.manage-btn {
            background: var(--primary-purple);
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
        
        .modal-btn.proceed-btn {
            background: var(--primary-red);
            color: white;
        }
        
        .modal-btn.close-btn {
            background: var(--darker-bg);
            border: 1px solid var(--border-color);
            color: var(--text-color);
        }
        
        /* Form Styles */
        .form-container {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
        }
        
        .form-column {
            flex: 1;
            min-width: 250px;
        }
        
        .form-column.full-width {
            flex: 0 0 100%;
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
        
        textarea.form-control {
            resize: vertical;
            min-height: 100px;
        }
        
        .show-time-inputs {
            display: flex;
            gap: 10px;
        }
        
        .show-time-inputs .form-control {
            flex: 1;
        }
        
        .error-message {
            margin-top: 10px;
            font-size: 14px;
        }
        
        @media (max-width: 1200px) {
            .movies-grid {
                grid-template-columns: repeat(3, 1fr);
            }
            
            .modal-content {
                width: 80%;
            }
            
            .modal-content.small {
                width: 60%;
            }
            
            .movie-details-container {
                flex-direction: column;
            }
            
            .movie-poster-large {
                flex: 0 0 auto;
                max-width: 300px;
                margin: 0 auto;
            }
        }

        .modal-content::-webkit-scrollbar {
            width: 8px;
        }

        .modal-content::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
        }

        .modal-content::-webkit-scrollbar-thumb {
            background: var(--primary-gradient);
            border-radius: 10px;
        }
        
        @media (max-width: 992px) {
            .movies-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        
        @media (max-width: 768px) {
            .action-bar {
                flex-direction: column;
                gap: 15px;
            }
            
            .search-box {
                width: 100%;
            }
            
            .add-movie-btn {
                width: 100%;
                justify-content: center;
            }
            
            .modal-content {
                width: 95%;
                margin: 10% auto;
            }
            
            .modal-content.small {
                width: 90%;
            }
            
            .movie-info {
                grid-template-columns: 1fr;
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
                width: 100%;
                text-align: center;
            }
        }
    </style>
</asp:Content>

<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Hall.aspx.cs" Inherits="MovieTicketingSystem.Hall" %>
<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
     Hall Management
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
     <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
 
 <div class="hall-management-container">

     
     <!-- Dashboard title -->
     <div class="page-title-container">
         <h1 class="page-title">Hall Management</h1>
     </div>

     <!-- Location Tabs -->
     <div class="location-tabs">
         <div class="tab active" data-location="setapak">
             <i class="fas fa-map-marker-alt"></i> Setapak Central Cinema
         </div>
         <div class="tab" data-location="sunway">
             <i class="fas fa-map-marker-alt"></i> Sunway Pyramid Cinema
         </div>
         <div class="tab" data-location="midvalley">
             <i class="fas fa-map-marker-alt"></i> Mid Valley Cinema
         </div>
         <div class="tab" data-location="pavilion">
             <i class="fas fa-map-marker-alt"></i> Pavilion KL Cinema
         </div>
     </div>

     <!-- Filter Controls -->
     <div class="filter-controls">
         <div class="filter-group">
             <label>Filter by Status:</label>
             <div class="filter-buttons">
                 <button type="button" class="filter-btn active" data-status="all">All Halls</button>
                 <button type="button" class="filter-btn" data-status="free">Available</button>
                 <button type="button" class="filter-btn" data-status="occupied">Occupied</button>
                 <button type="button" class="filter-btn" data-status="maintenance">Maintenance</button>
                 <button type="button" class="filter-btn" data-status="cleaning">Cleaning</button>
             </div>
         </div>
         <button type="button" class="action-btn add-hall-btn" id="addHallBtn">
             <i class="fas fa-plus"></i> Add New Hall
         </button>
     </div>

     <!-- Halls Grid -->
     <div class="halls-grid" id="hallsGrid">
         <!-- Halls will be populated by JavaScript -->
     </div>
 </div>

 <!-- Add/Edit Hall Modal -->
 <div id="hallModal" class="modal">
     <div class="modal-content">
         <div class="modal-header">
             <h4 id="modalTitle">Add New Hall</h4>
             <span class="close-modal">&times;</span>
         </div>
         <div class="modal-body">
             <div class="form-group">
                 <label for="hallName">Hall Name</label>
                 <input type="text" id="hallName" class="form-control" placeholder="Enter hall name (e.g., Hall 1)">
             </div>
             <div class="form-group">
                 <label for="hallStatus">Status</label>
                 <select id="hallStatus" class="form-control">
                     <option value="free">Available</option>
                     <option value="occupied">Occupied (Movie Showing)</option>
                     <option value="maintenance">Maintenance</option>
                     <option value="cleaning">Cleaning</option>
                 </select>
             </div>
             <div class="form-group" id="movieInfoGroup" style="display:none;">
                 <label for="movieSelect">Current Movie</label>
                 <select id="movieSelect" class="form-control">
                     <option value="">Select a movie</option>
                     <option value="Avengers: Endgame">Avengers: Endgame</option>
                     <option value="Spider-Man: No Way Home">Spider-Man: No Way Home</option>
                     <option value="Top Gun: Maverick">Top Gun: Maverick</option>
                     <option value="Barbie">Barbie</option>
                     <option value="Dune: Part Two">Dune: Part Two</option>
                 </select>
             </div>
             <div class="form-group" id="showTimeGroup" style="display:none;">
                 <label for="showTime">Show Time</label>
                 <input type="text" id="showTime" class="form-control" placeholder="e.g., 02:00 PM - 04:30 PM">
             </div>
             <div class="form-group">
                 <label for="hallNotes">Notes</label>
                 <textarea id="hallNotes" class="form-control" rows="3" placeholder="Any additional notes..."></textarea>
             </div>
         </div>
         <div class="modal-footer">
             <button type="button" class="modal-btn save-btn" id="saveHallBtn"><i class="fas fa-save"></i> Save</button>
             <button type="button" class="modal-btn delete-btn" id="deleteHallBtn" style="display:none;"><i class="fas fa-trash"></i> Delete</button>
         </div>
     </div>
 </div>

 <script>
     // Sample data matching dashboard
     const hallData = {
         setapak: [
             {
                 id: 1,
                 name: "Hall 1",
                 status: "occupied",
                 movie: "Avengers: Endgame",
                 showTime: "02:00 PM - 04:30 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 2,
                 name: "Hall 2",
                 status: "cleaning",
                 movie: "",
                 showTime: "",
                 notes: "Cleaning after morning show"
             },
             {
                 id: 3,
                 name: "Hall 3",
                 status: "occupied",
                 movie: "Spider-Man: No Way Home",
                 showTime: "03:15 PM - 05:45 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 4,
                 name: "Hall 4",
                 status: "free",
                 movie: "",
                 showTime: "",
                 notes: "Available for next show"
             },
             {
                 id: 5,
                 name: "Hall 5",
                 status: "maintenance",
                 movie: "",
                 showTime: "",
                 notes: "Sound system upgrade"
             },
             {
                 id: 6,
                 name: "Hall 6",
                 status: "occupied",
                 movie: "Barbie",
                 showTime: "04:15 PM - 06:05 PM",
                 notes: "Regular seating only"
             }
         ],
         sunway: [
             {
                 id: 1,
                 name: "Hall 1",
                 status: "occupied",
                 movie: "Barbie",
                 showTime: "11:00 AM - 01:05 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 2,
                 name: "Hall 2",
                 status: "occupied",
                 movie: "Oppenheimer",
                 showTime: "12:30 PM - 03:45 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 3,
                 name: "Hall 3",
                 status: "occupied",
                 movie: "The Flash",
                 showTime: "02:15 PM - 04:30 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 4,
                 name: "Hall 4",
                 status: "occupied",
                 movie: "Elemental",
                 showTime: "03:00 PM - 04:45 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 5,
                 name: "Hall 5",
                 status: "free",
                 movie: "",
                 showTime: "",
                 notes: "Available for booking"
             },
             {
                 id: 6,
                 name: "Hall 6",
                 status: "maintenance",
                 movie: "",
                 showTime: "",
                 notes: "Seat replacement"
             }
         ],
         midvalley: [
             {
                 id: 1,
                 name: "Hall 1",
                 status: "occupied",
                 movie: "Mission Impossible",
                 showTime: "10:30 AM - 01:15 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 2,
                 name: "Hall 2",
                 status: "occupied",
                 movie: "Transformers",
                 showTime: "11:45 AM - 02:30 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 3,
                 name: "Hall 3",
                 status: "occupied",
                 movie: "Fast X",
                 showTime: "01:15 PM - 03:30 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 4,
                 name: "Hall 4",
                 status: "occupied",
                 movie: "The Little Mermaid",
                 showTime: "02:00 PM - 03:45 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 5,
                 name: "Hall 5",
                 status: "free",
                 movie: "",
                 showTime: "",
                 notes: "Available for booking"
             },
             {
                 id: 6,
                 name: "Hall 6",
                 status: "free",
                 movie: "",
                 showTime: "",
                 notes: "Available for booking"
             }
         ],
         pavilion: [
             {
                 id: 1,
                 name: "Hall 1",
                 status: "occupied",
                 movie: "John Wick 4",
                 showTime: "10:00 AM - 12:15 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 2,
                 name: "Hall 2",
                 status: "occupied",
                 movie: "Guardians 3",
                 showTime: "11:30 AM - 02:00 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 3,
                 name: "Hall 3",
                 status: "occupied",
                 movie: "Ant-Man 3",
                 showTime: "12:45 PM - 02:45 PM",
                 notes: "Couple seats available"
             },
             {
                 id: 4,
                 name: "Hall 4",
                 status: "occupied",
                 movie: "Super Mario Bros",
                 showTime: "01:30 PM - 03:15 PM",
                 notes: "Regular seating only"
             },
             {
                 id: 5,
                 name: "Hall 5",
                 status: "free",
                 movie: "",
                 showTime: "",
                 notes: "Available for booking"
             },
             {
                 id: 6,
                 name: "Hall 6",
                 status: "maintenance",
                 movie: "",
                 showTime: "",
                 notes: "Projector maintenance"
             }
         ]
     };

     // Current state
     let currentLocation = 'setapak';
     let currentFilter = 'all';
     let currentHallId = null;
     let isEditing = false;

     // Initialize the page
     document.addEventListener('DOMContentLoaded', function () {
         loadHalls(currentLocation, currentFilter);
         setupEventListeners();
     });

     // Load halls based on location and filter
     function loadHalls(location, filter) {
         const hallsGrid = document.getElementById('hallsGrid');
         hallsGrid.innerHTML = '';

         let halls = JSON.parse(JSON.stringify(hallData[location])); // Deep copy

         // Apply filter if not 'all'
         if (filter !== 'all') {
             halls = halls.filter(hall => hall.status === filter);
         }

         // Create hall cards
         halls.forEach(hall => {
             const hallCard = document.createElement('div');
             hallCard.className = `hall-card ${hall.status}`;
             hallCard.dataset.id = hall.id;

             let statusIcon = '';
             let statusText = '';
             switch (hall.status) {
                 case 'occupied':
                     statusIcon = '<i class="fas fa-film"></i>';
                     statusText = 'Now Showing';
                     break;
                 case 'free':
                     statusIcon = '<i class="fas fa-door-open"></i>';
                     statusText = 'Available';
                     break;
                 case 'maintenance':
                     statusIcon = '<i class="fas fa-tools"></i>';
                     statusText = 'Maintenance';
                     break;
                 case 'cleaning':
                     statusIcon = '<i class="fas fa-broom"></i>';
                     statusText = 'Cleaning';
                     break;
             }

             const movieInfo = hall.status === 'occupied'
                 ? `<div class="movie-info">
                         <div class="movie-title">${hall.movie}</div>
                         <div class="show-time">${hall.showTime}</div>
                    </div>`
                 : '';

             const notes = hall.notes
                 ? `<div class="hall-notes">${hall.notes}</div>`
                 : '';

             hallCard.innerHTML = `
                 <div class="hall-header">
                     <h4>${hall.name}</h4>
                     <div class="hall-status-badge">
                         ${statusIcon}
                         <span>${statusText}</span>
                     </div>
                 </div>
                 ${movieInfo}
                 ${notes}
                 <div class="hall-actions">
                     <button type="button" class="action-btn edit-btn"><i class="fas fa-edit"></i> Edit</button>
                     ${hall.status === 'free'
                     ? '<button type="button" class="action-btn assign-btn"><i class="fas fa-ticket-alt"></i> Assign Movie</button>'
                     : ''}
                 </div>
             `;

             hallsGrid.appendChild(hallCard);
         });

         if (halls.length === 0) {
             hallsGrid.innerHTML = `
                 <div class="no-halls">
                     <i class="fas fa-theater-masks"></i>
                     <p>No halls match the current filter</p>
                 </div>
             `;
         }
     }

     // Setup event listeners
     // Modify the setupEventListeners function
     function setupEventListeners() {
         // Prevent default for all buttons
         document.querySelectorAll('button').forEach(btn => {
             btn.addEventListener('click', function (e) {
                 e.preventDefault();
             });
         });

         // Location tabs
         document.querySelectorAll('.location-tabs .tab').forEach(tab => {
             tab.addEventListener('click', function (e) {
                 e.preventDefault();
                 document.querySelectorAll('.location-tabs .tab').forEach(t => t.classList.remove('active'));
                 this.classList.add('active');
                 currentLocation = this.dataset.location;
                 loadHalls(currentLocation, currentFilter);
             });
         });

         // Filter buttons
         document.querySelectorAll('.filter-btn').forEach(btn => {
             btn.addEventListener('click', function (e) {
                 e.preventDefault();
                 document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                 this.classList.add('active');
                 currentFilter = this.dataset.status;
                 loadHalls(currentLocation, currentFilter);
             });
         });

         // Add hall button
         document.getElementById('addHallBtn').addEventListener('click', function (e) {
             e.preventDefault();
             openHallModal(null);
         });

         // Save hall button
         document.getElementById('saveHallBtn').addEventListener('click', function (e) {
             e.preventDefault();
             const name = document.getElementById('hallName').value;
             const status = document.getElementById('hallStatus').value;
             const notes = document.getElementById('hallNotes').value;
             let movie = '';
             let showTime = '';

             if (status === 'occupied') {
                 movie = document.getElementById('movieSelect').value;
                 showTime = document.getElementById('showTime').value;

                 if (!movie || !showTime) {
                     alert('Please fill all required fields for occupied halls');
                     return;
                 }
             }

             if (!name) {
                 alert('Please enter a hall name');
                 return;
             }

             if (isEditing) {
                 // Update existing hall
                 const hallIndex = hallData[currentLocation].findIndex(h => h.id === currentHallId);
                 if (hallIndex !== -1) {
                     hallData[currentLocation][hallIndex] = {
                         id: currentHallId,
                         name,
                         status,
                         movie,
                         showTime,
                         notes
                     };
                 }
             } else {
                 // Add new hall
                 const newId = hallData[currentLocation].length > 0
                     ? Math.max(...hallData[currentLocation].map(h => h.id)) + 1
                     : 1;
                 hallData[currentLocation].push({
                     id: newId,
                     name,
                     status,
                     movie,
                     showTime,
                     notes
                 });
             }

             loadHalls(currentLocation, currentFilter);
             document.getElementById('hallModal').style.display = 'none';
         });

         // Delete hall button
         document.getElementById('deleteHallBtn').addEventListener('click', function (e) {
             e.preventDefault();
             if (confirm('Are you sure you want to delete this hall?')) {
                 hallData[currentLocation] = hallData[currentLocation].filter(h => h.id !== currentHallId);
                 loadHalls(currentLocation, currentFilter);
                 document.getElementById('hallModal').style.display = 'none';
             }
         });

         // Close modal buttons
         document.querySelectorAll('.close-modal, .close-btn').forEach(btn => {
             btn.addEventListener('click', function (e) {
                 e.preventDefault();
                 document.getElementById('hallModal').style.display = 'none';
             });
         });

         // Delegate events for hall cards
         document.getElementById('hallsGrid').addEventListener('click', function (e) {
             e.preventDefault();
             const hallCard = e.target.closest('.hall-card');
             const editBtn = e.target.closest('.edit-btn');
             const assignBtn = e.target.closest('.assign-btn');

             if (hallCard) {
                 if (editBtn) {
                     const hallId = parseInt(hallCard.dataset.id);
                     openHallModal(hallId);
                 } else if (assignBtn) {
                     const hallId = parseInt(hallCard.dataset.id);
                     assignMovie(hallId);
                 }
             }
         });
     }

     // Update the openHallModal function
     function openHallModal(hallId) {
         const modal = document.getElementById('hallModal');
         const modalTitle = document.getElementById('modalTitle');
         const deleteBtn = document.getElementById('deleteHallBtn');

         if (hallId) {
             isEditing = true;
             currentHallId = hallId;
             modalTitle.textContent = 'Edit Hall';
             deleteBtn.style.display = 'block';

             const hall = hallData[currentLocation].find(h => h.id === hallId);

             document.getElementById('hallName').value = hall.name;
             document.getElementById('hallStatus').value = hall.status;
             document.getElementById('hallNotes').value = hall.notes || '';

             if (hall.status === 'occupied') {
                 document.getElementById('movieInfoGroup').style.display = 'block';
                 document.getElementById('showTimeGroup').style.display = 'block';
                 document.getElementById('movieSelect').value = hall.movie;
                 document.getElementById('showTime').value = hall.showTime;
             } else {
                 document.getElementById('movieInfoGroup').style.display = 'none';
                 document.getElementById('showTimeGroup').style.display = 'none';
             }
         } else {
             isEditing = false;
             currentHallId = null;
             modalTitle.textContent = 'Add New Hall';
             deleteBtn.style.display = 'none';

             document.getElementById('hallName').value = '';
             document.getElementById('hallStatus').value = 'free';
             document.getElementById('hallNotes').value = '';
             document.getElementById('movieInfoGroup').style.display = 'none';
             document.getElementById('showTimeGroup').style.display = 'none';
         }

         modal.style.display = 'block';
     }

     // Assign movie to available hall
     function assignMovie(hallId) {
         const hall = hallData[currentLocation].find(h => h.id === hallId);
         openHallModal(hallId);
         document.getElementById('hallStatus').value = 'occupied';
         document.getElementById('movieInfoGroup').style.display = 'block';
         document.getElementById('showTimeGroup').style.display = 'block';
         setTimeout(() => {
             document.getElementById('movieSelect').focus();
         }, 100);
     }
 </script>

 <style>
     /* Hall Management Styles */
     .hall-management-container {
         padding: 20px;
         height: calc(100vh - 100px);
         overflow-y: auto;
     }

     .hall-management-container::-webkit-scrollbar {
         width: 8px;
     }

     .hall-management-container::-webkit-scrollbar-track {
         background: rgba(255, 255, 255, 0.05);
         border-radius: 10px;
     }

     .hall-management-container::-webkit-scrollbar-thumb {
         background: var(--primary-gradient);
         border-radius: 10px;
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

     /* Location Tabs */
     .location-tabs {
         display: flex;
         gap: 10px;
         margin-bottom: 25px;
         border-bottom: 1px solid var(--border-color);
         padding-bottom: 10px;
     }

     .tab {
         padding: 12px 25px;
         border-radius: var(--border-radius);
         background-color: var(--darker-bg);
         cursor: pointer;
         font-weight: 500;
         display: flex;
         align-items: center;
         gap: 8px;
         transition: all 0.3s ease;
         border: 1px solid transparent;
     }

     .tab:hover {
         background-color: rgba(255, 255, 255, 0.1);
     }

     .tab.active {
         background: var(--primary-gradient);
         color: white;
         border-color: rgba(255, 255, 255, 0.2);
         box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);
     }

     .tab i {
         font-size: 14px;
     }

     /* Filter Controls */
     .filter-controls {
         display: flex;
         justify-content: space-between;
         align-items: center;
         margin-bottom: 20px;
         flex-wrap: wrap;
         gap: 15px;
     }

     .filter-group {
         display: flex;
         align-items: center;
         gap: 15px;
     }

     .filter-group label {
         font-weight: 500;
         color: var(--text-muted);
         white-space: nowrap;
     }

     .filter-buttons {
         display: flex;
         gap: 8px;
         flex-wrap: wrap;
     }

     .filter-btn {
         padding: 8px 15px;
         border-radius: var(--border-radius);
         background-color: var(--darker-bg);
         border: 1px solid var(--border-color);
         color: var(--text-color);
         cursor: pointer;
         font-size: 14px;
         transition: all 0.3s ease;
     }

     .filter-btn:hover {
         background-color: rgba(255, 255, 255, 0.1);
     }

     .filter-btn.active {
         background: var(--primary-gradient);
         color: white;
         border-color: transparent;
     }

     .action-btn {
         padding: 10px 20px;
         border-radius: var(--border-radius);
         background-color: var(--primary-blue);
         color: white;
         border: none;
         cursor: pointer;
         font-weight: 500;
         display: flex;
         align-items: center;
         gap: 8px;
         transition: all 0.3s ease;
     }

     .action-btn:hover {
         opacity: 0.9;
         transform: translateY(-2px);
     }

     .action-btn.add-hall-btn {
         background: var(--primary-mint);
         color: black;
     }

     /* Halls Grid */
     .halls-grid {
         display: grid;
         grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
         gap: 20px;
     }

     .no-halls {
         grid-column: 1 / -1;
         text-align: center;
         padding: 40px;
         color: var(--text-muted);
     }

     .no-halls i {
         font-size: 50px;
         margin-bottom: 15px;
         opacity: 0.5;
     }

     .no-halls p {
         margin: 0;
         font-size: 16px;
     }

     /* Hall Card */
     .hall-card {
         background-color: var(--card-bg);
         border-radius: var(--border-radius);
         padding: 20px;
         box-shadow: var(--shadow);
         transition: all 0.3s ease;
         display: flex;
         flex-direction: column;
         gap: 15px;
         position: relative;
         overflow: hidden;
         border-top: 4px solid transparent;
     }

     .hall-card::before {
         content: '';
         position: absolute;
         top: 0;
         left: 0;
         right: 0;
         bottom: 0;
         background: linear-gradient(135deg, rgba(255, 255, 255, 0.03), transparent);
         z-index: 1;
     }

     .hall-card:hover {
         transform: translateY(-5px);
         box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
     }

     /* Status-specific styling */
     .hall-card.occupied {
         border-top-color: var(--primary-red);
     }

     .hall-card.free {
         border-top-color: var(--primary-mint);
     }

     .hall-card.maintenance {
         border-top-color: var(--primary-purple);
     }

     .hall-card.cleaning {
         border-top-color: var(--primary-blue);
     }

     .hall-header {
         display: flex;
         justify-content: space-between;
         align-items: center;
         position: relative;
         z-index: 2;
     }

     .hall-header h4 {
         margin: 0;
         font-size: 18px;
         color: var(--text-color);
     }

     .hall-status-badge {
         display: flex;
         align-items: center;
         gap: 8px;
         padding: 5px 12px;
         border-radius: 20px;
         font-size: 13px;
         font-weight: 500;
     }

     .hall-card.occupied .hall-status-badge {
         background-color: rgba(255, 91, 102, 0.2);
         color: var(--primary-red);
     }

     .hall-card.free .hall-status-badge {
         background-color: rgba(6, 214, 160, 0.2);
         color: var(--primary-mint);
     }

     .hall-card.maintenance .hall-status-badge {
         background-color: rgba(131, 56, 236, 0.2);
         color: var(--primary-purple);
     }

     .hall-card.cleaning .hall-status-badge {
         background-color: rgba(58, 134, 255, 0.2);
         color: var(--primary-blue);
     }

     .hall-status-badge i {
         font-size: 14px;
     }

     .movie-info {
         background-color: rgba(30, 30, 46, 0.5);
         padding: 12px;
         border-radius: var(--border-radius);
         position: relative;
         z-index: 2;
     }

     .movie-title {
         font-weight: 500;
         margin: 0 0 5px 0;
         color: var(--text-color);
     }

     .show-time {
         font-size: 13px;
         color: var(--text-muted);
         margin: 0;
     }

     .hall-notes {
         font-size: 14px;
         color: var(--text-muted);
         line-height: 1.5;
         position: relative;
         z-index: 2;
         padding: 10px;
         background-color: rgba(255, 255, 255, 0.05);
         border-radius: var(--border-radius);
     }

     .hall-actions {
         display: flex;
         gap: 10px;
         margin-top: auto;
         position: relative;
         z-index: 2;
     }

     .hall-actions button {
         flex: 1;
         padding: 8px 12px;
         border-radius: var(--border-radius);
         font-size: 13px;
         display: flex;
         align-items: center;
         justify-content: center;
         gap: 6px;
         cursor: pointer;
         transition: all 0.3s ease;
     }

     .hall-actions .edit-btn {
         background-color: var(--darker-bg);
         border: 1px solid var(--border-color);
         color: var(--text-color);
     }

     .hall-actions .edit-btn:hover {
         background-color: rgba(255, 255, 255, 0.1);
     }

     .hall-actions .assign-btn {
         background-color: var(--primary-blue);
         color: white;
         border: none;
     }

     .hall-actions .assign-btn:hover {
         opacity: 0.9;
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
         width: 50%;
         max-width: 500px;
         border: 1px solid var(--border-color);
         overflow: hidden;
         max-height: 90vh;
         overflow-y: auto;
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

     .form-group {
         margin-bottom: 20px;
     }

     .form-group label {
         display: block;
         margin-bottom: 8px;
         font-weight: 500;
         color: var(--text-color);
     }

     .form-control {
         width: 100%;
         padding: 10px;
         background-color: var(--darker-bg);
         border: 1px solid var(--border-color);
         border-radius: var(--border-radius);
         color: var(--text-color);
         font-size: 14px;
     }

     .form-control:focus {
         outline: none;
         border-color: var(--primary-blue);
     }

     textarea.form-control {
         resize: vertical;
         min-height: 80px;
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
         padding: 10px 20px;
         border-radius: var(--border-radius);
         border: none;
         cursor: pointer;
         font-weight: 500;
         display: flex;
         align-items: center;
         gap: 8px;
         transition: all 0.3s ease;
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
     .action-btn, .filter-btn, .modal-btn {
         cursor: pointer;
     }

     /* Prevent form submission */
     form {
         display: contents; /* This prevents form submission behavior */
     }


     /* Responsive Styles */
     @media (max-width: 1200px) {
         .halls-grid {
             grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
         }
     }

     @media (max-width: 992px) {
         .filter-controls {
             flex-direction: column;
             align-items: flex-start;
         }

         .modal-content {
             width: 70%;
         }
     }

     @media (max-width: 768px) {
         .location-tabs {
             flex-wrap: wrap;
         }

         .tab {
             padding: 8px 15px;
             font-size: 14px;
         }

         .modal-content {
             width: 90%;
         }
     }

     @media (max-width: 576px) {
         .halls-grid {
             grid-template-columns: 1fr;
         }

         .filter-buttons {
             width: 100%;
         }

         .filter-btn {
             flex: 1;
             text-align: center;
         }
     }
 </style>
</asp:Content>

<%@ Page Title="Hall Management" Language="C#" MasterPageFile="~/MasterPages/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Hall.aspx.cs" Inherits="MovieTicketingSystem.Hall" %>

<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    Hall Management
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="HeadContent" runat="server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary-blue: #3a86ff;
            --primary-red: #ff5b66;
            --primary-mint: #06d6a0;
            --primary-purple: #8338ec;
            --primary-orange: #ff9500;
            --text-color: #ffffff;
            --text-muted: #a0a0a0;
            --darker-bg: #2c2c54;
            --card-bg: #40407a;
            --border-color: #666;
            --shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            --primary-gradient: linear-gradient(135deg, var(--primary-blue), var(--primary-purple));
        }

        body {
            background: linear-gradient(135deg, rgba(30, 30, 46, 0.95), rgba(41, 39, 40, 0.95));
            color: var(--text-color);
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
        }

        .hall-management-container {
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
            font-size: 32px;
            font-weight: 700;
        }

        .date-controls {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .date-controls label {
            font-weight: 600;
            color: var(--text-color);
            white-space: nowrap;
            font-size: 14px;
        }

        .date-controls .form-control {
            width: 220px;
            padding: 10px 14px;
            border-radius: 8px;
            border: 2px solid var(--border-color);
            background: var(--darker-bg) !important;
            color: var(--text-color) !important;
            transition: all 0.3s ease;
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 20 20'%3e%3cpath stroke='%23FFFFFF' stroke-linecap='round' stroke-linejoin='round' stroke-width='1.5' d='m6 8 4 4 4-4'/%3e%3c/svg%3e") !important;
            background-position: right 8px center !important;
            background-repeat: no-repeat !important;
            background-size: 16px !important;
            appearance: none !important;
            -webkit-appearance: none !important;
            -moz-appearance: none !important;
        }

        .date-controls .form-control:focus {
            border-color: var(--primary-blue);
            box-shadow: 0 0 0 4px rgba(58, 134, 255, 0.1);
            outline: none;
        }

        input[type="date"]::-webkit-calendar-picker-indicator,
        input[type="time"]::-webkit-calendar-picker-indicator,
        input[type="datetime-local"]::-webkit-calendar-picker-indicator {
            filter: invert(1) brightness(2) !important;
            cursor: pointer;
            opacity: 0.9 !important;
            width: 16px;
            height: 16px;
        }

        input[type="date"]::-webkit-calendar-picker-indicator:hover,
        input[type="time"]::-webkit-calendar-picker-indicator:hover,
        input[type="datetime-local"]::-webkit-calendar-picker-indicator:hover {
            opacity: 1 !important;
            transform: scale(1.1);
        }

        /* Cinema Tabs */
        .cinema-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 25px;
            flex-wrap: wrap;
        }

        .cinema-tab {
            padding: 14px 24px;
            background: linear-gradient(135deg, var(--darker-bg), rgba(255, 255, 255, 0.05));
            border: 2px solid var(--border-color);
            border-radius: 12px;
            color: var(--text-muted);
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
            transition: all 0.3s ease;
            text-decoration: none;
        }

        .cinema-tab:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            color: var(--text-color);
        }

        .cinema-tab.active {
            background: var(--primary-gradient);
            color: white;
            border-color: transparent;
            box-shadow: 0 8px 25px rgba(58, 134, 255, 0.3);
        }

        /* Control Bar */
        .control-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
            flex-wrap: wrap;
            gap: 20px;
        }

        .filter-group {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .filter-buttons {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .filter-btn {
            padding: 10px 16px;
            border-radius: 8px;
            background: var(--darker-bg);
            border: 2px solid var(--border-color);
            color: var(--text-color);
            cursor: pointer;
            font-size: 13px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 6px;
            transition: all 0.3s ease;
        }

        .filter-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        }

        .filter-btn.active {
            background: var(--primary-gradient);
            color: white;
            border-color: transparent;
            box-shadow: 0 4px 15px rgba(58, 134, 255, 0.3);
        }

        /* Form Controls */
        .form-control, select.form-control, .dropdown-dark {
            padding: 10px 14px;
            border-radius: 8px;
            border: 2px solid var(--border-color);
            background: var(--darker-bg) !important;
            color: var(--text-color) !important;
            transition: all 0.3s ease;
        }

        .form-control:focus, select.form-control:focus {
            border-color: var(--primary-blue);
            box-shadow: 0 0 0 4px rgba(58, 134, 255, 0.1);
            outline: none;
        }

        select.form-control option, .dropdown-dark option {
            background: var(--darker-bg) !important;
            color: var(--text-color) !important;
        }

        .add-hall-btn {
            padding: 14px 28px;
            border-radius: 12px;
            background: var(--primary-mint);
            color: black;
            border: none;
            cursor: pointer;
            font-weight: 700;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            transition: all 0.3s ease;
        }

        .add-hall-btn:hover {
            opacity: 0.9;
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(6, 214, 160, 0.3);
        }

        /* Date Info Banner */
        .date-info-banner {
            background: linear-gradient(135deg, rgba(58, 134, 255, 0.1), rgba(131, 56, 236, 0.1));
            border: 1px solid rgba(58, 134, 255, 0.2);
            border-radius: 12px;
            padding: 15px 20px;
            margin-bottom: 25px;
        }

        .date-info-content {
            display: flex;
            align-items: center;
            gap: 12px;
            color: var(--text-color);
            font-size: 14px;
        }

        .live-indicator {
            display: flex;
            align-items: center;
            gap: 6px;
            margin-left: auto;
            color: var(--primary-mint);
            font-weight: 500;
            font-size: 12px;
        }

        .live-dot {
            width: 8px;
            height: 8px;
            background: var(--primary-mint);
            border-radius: 50%;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { opacity: 1; transform: scale(1); }
            50% { opacity: 0.7; transform: scale(1.1); }
        }

        /* Halls Grid */
        .halls-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(380px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }

        .hall-card {
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 255, 255, 0.02));
            border-radius: 16px;
            padding: 28px;
            box-shadow: var(--shadow);
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            border-top: 4px solid transparent;
            min-height: 320px;
            display: flex;
            flex-direction: column;
            position: relative;
            overflow: hidden;
            backdrop-filter: blur(10px);
        }

        .hall-card:hover {
            transform: translateY(-12px) scale(1.02);
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
        }

        /* Status-specific styling */
        .hall-card.occupied { 
            border-top-color: var(--primary-red); 
            background: linear-gradient(135deg, var(--card-bg), rgba(255, 91, 102, 0.03));
        }
        .hall-card.available { 
            border-top-color: var(--primary-mint); 
            background: linear-gradient(135deg, var(--card-bg), rgba(6, 214, 160, 0.03));
        }
        .hall-card.maintenance { 
            border-top-color: var(--primary-purple); 
            background: linear-gradient(135deg, var(--card-bg), rgba(131, 56, 236, 0.03));
        }
        .hall-card.cleaning { 
            border-top-color: var(--primary-blue); 
            background: linear-gradient(135deg, var(--card-bg), rgba(58, 134, 255, 0.03));
        }
        .hall-card.past-date { 
            border-top-color: #666; 
            background: linear-gradient(135deg, var(--card-bg), rgba(128, 128, 128, 0.03));
            opacity: 0.7;
        }

        .hall-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 24px;
        }

        .hall-title-section h4 {
            margin: 0;
            font-size: 22px;
            color: var(--text-color);
            font-weight: 700;
        }

        .hall-status-badge {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            border-radius: 25px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .hall-status-badge.occupied {
            background: rgba(255, 91, 102, 0.2);
            color: var(--primary-red);
            border: 1px solid rgba(255, 91, 102, 0.3);
        }

        .hall-status-badge.available {
            background: rgba(6, 214, 160, 0.2);
            color: var(--primary-mint);
            border: 1px solid rgba(6, 214, 160, 0.3);
        }

        .hall-status-badge.maintenance {
            background: rgba(131, 56, 236, 0.2);
            color: var(--primary-purple);
            border: 1px solid rgba(131, 56, 236, 0.3);
        }

        .hall-status-badge.cleaning {
            background: rgba(58, 134, 255, 0.2);
            color: var(--primary-blue);
            border: 1px solid rgba(58, 134, 255, 0.3);
        }

        .hall-status-badge.past-date {
            background: rgba(128, 128, 128, 0.2);
            color: #999;
            border: 1px solid rgba(128, 128, 128, 0.3);
        }

        /* Movie Info Section */
        .movie-info-section {
            flex: 1;
            margin-bottom: 24px;
        }

        .current-movie {
            background: linear-gradient(135deg, rgba(255, 91, 102, 0.1), rgba(255, 91, 102, 0.05));
            border: 1px solid rgba(255, 91, 102, 0.2);
            padding: 18px;
            border-radius: 12px;
            margin-bottom: 18px;
            position: relative;
        }

        .current-movie-header {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 8px;
            font-size: 12px;
            color: var(--primary-red);
            font-weight: 600;
            text-transform: uppercase;
        }

        .movie-title {
            font-weight: 700;
            font-size: 17px;
            margin: 0 0 10px 0;
            color: var(--text-color);
        }

        .show-time {
            font-size: 13px;
            color: var(--text-muted);
            font-family: monospace;
        }


        .show-time.current {
            color: var(--primary-red);
            font-weight: 600;
        }

        .schedule-section {
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            padding: 18px;
        }

        .schedule-header {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 15px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text-color);
        }

        .schedule-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .schedule-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 15px;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 8px;
            transition: all 0.3s ease;
        }

        .schedule-item.current {
            background: linear-gradient(135deg, rgba(255, 91, 102, 0.1), rgba(255, 91, 102, 0.05));
            border-color: rgba(255, 91, 102, 0.3);
        }

        .schedule-content {
            flex: 1;
            margin-right: 15px;
        }

        .movie-name {
            font-size: 14px;
            color: var(--text-color);
            font-weight: 600;
            margin-bottom: 2px;
        }

        .movie-genre {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .time-slot {
            font-size: 12px;
            color: var(--text-muted);
            font-family: monospace;
            background: rgba(255, 255, 255, 0.05);
            padding: 4px 8px;
            border-radius: 4px;
            white-space: nowrap;
        }

        .more-shows {
            text-align: center;
            font-size: 12px;
            color: var(--text-muted);
            font-style: italic;
            padding: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
        }

        .no-shows {
            display: flex;
            align-items: center;
            justify-content: center;
            flex-direction: column;
            padding: 40px 20px;
            text-align: center;
        }

        .no-shows-icon {
            font-size: 36px;
            color: var(--text-muted);
            margin-bottom: 12px;
            opacity: 0.6;
        }

        .no-shows-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-color);
        }

        .no-shows-subtitle {
            font-size: 13px;
            color: var(--text-muted);
        }

        /* Hall Notes */
        .hall-notes {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 13px;
            color: var(--text-muted);
            line-height: 1.5;
            padding: 15px;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
            margin-bottom: 24px;
        }

        /* Hall Actions */
        .hall-actions {
            display: flex;
            gap: 12px;
            margin-top: auto;
        }

        .action-btn {
            flex: 1;
            padding: 14px 18px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            border: none;
            text-decoration: none;
        }

        .action-btn.edit-btn {
            background: var(--darker-bg);
            border: 2px solid var(--border-color);
            color: var(--text-color);
        }

        .action-btn.edit-btn:hover {
            background: rgba(255, 255, 255, 0.1);
            transform: translateY(-3px);
        }

        .action-btn.assign-btn {
            background: var(--primary-blue);
            color: white;
        }

        .action-btn.assign-btn:hover {
            opacity: 0.9;
            transform: translateY(-3px);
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
            background-color: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
        }

        .modal-content {
            background: var(--card-bg);
            margin: 3% auto;
            border-radius: 20px;
            width: 90%;
            max-width: 800px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .modal-open {
            overflow: hidden;
        }

        #hallModal, #assignMovieModal {
            display: none;
            position: fixed;
            z-index: 10000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
        }

        .modal-content {
            background: var(--card-bg);
            margin: 3% auto;
            border-radius: 20px;
            width: 90%;
            max-width: 800px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
            position: relative;
            z-index: 10001;
        }

        .modal-header {
            padding: 25px 30px;
            background: rgba(255, 255, 255, 0.05);
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h4 {
            margin: 0;
            color: var(--text-color);
            font-size: 20px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .close-modal {
            background: rgba(255, 255, 255, 0.05);
            border: none;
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
            color: var(--text-color);
            background: rgba(255, 255, 255, 0.1);
        }

        .modal-body {
            padding: 30px;
        }

        .form-row {
            display: flex;
            gap: 20px;
        }

        .form-group {
            margin-bottom: 24px;
            flex: 1;
        }

        .form-group label {
            display: block;
            margin-bottom: 10px;
            font-weight: 600;
            color: var(--text-color);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .form-control, textarea.form-control {
            width: 100%;
            padding: 14px 16px;
            background: var(--darker-bg);
            border: 2px solid var(--border-color);
            border-radius: 10px;
            color: var(--text-color);
            font-size: 14px;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .form-control::placeholder, textarea.form-control::placeholder {
            color: var(--text-muted);
        }

        textarea.form-control {
            resize: vertical;
            min-height: 100px;
            line-height: 1.6;
            font-family: inherit;
        }

        .section-title {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 16px;
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .section-info {
            font-size: 14px;
            color: var(--text-muted);
            margin-bottom: 20px;
            padding: 12px;
            background: rgba(58, 134, 255, 0.1);
            border-radius: 8px;
            border-left: 4px solid var(--primary-blue);
        }

        /* Maintenance/Cleaning Schedule Styles */
        .schedule-type-selector {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-bottom: 20px;
        }

        .schedule-type-option {
            padding: 20px;
            border: 2px solid var(--border-color);
            border-radius: 12px;
            background: var(--darker-bg);
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
        }

        .schedule-type-option:hover {
            border-color: var(--primary-blue);
        }

        .schedule-type-option.active {
            border-color: var(--primary-purple);
            background: rgba(131, 56, 236, 0.1);
        }

        .schedule-type-option.active.maintenance {
            border-color: var(--primary-purple);
            background: rgba(131, 56, 236, 0.1);
        }

        .schedule-type-option.active.cleaning {
            border-color: var(--primary-blue);
            background: rgba(58, 134, 255, 0.1);
        }

        .schedule-type-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-color);
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .schedule-type-desc {
            font-size: 13px;
            color: var(--text-muted);
        }

        .time-schedule-inputs {
            display: none;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-top: 20px;
        }

        .time-schedule-inputs.show {
            display: grid;
        }

        /* Showtime Management Styles */

        .showtime-display-item {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 18px;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 12px;
    margin-bottom: 15px;
}

.showtime-movie strong {
    color: var(--text-color);
    font-size: 14px;
    display: block;
    margin-bottom: 4px;
}

.showtime-time-display {
    text-align: right;
}

.time-label {
    font-size: 12px;
    color: var(--text-muted);
    margin-bottom: 4px;
}

.time-value {
    font-size: 14px;
    color: var(--primary-mint);
    font-weight: 600;
    font-family: monospace;
}

        .showtime-movie strong {
            color: var(--text-color);
            font-size: 14px;
            display: block;
            margin-bottom: 4px;
        }

        .form-info {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 16px;
            background: rgba(6, 214, 160, 0.1);
            border: 1px solid rgba(6, 214, 160, 0.2);
            border-radius: 10px;
            font-size: 13px;
            color: var(--text-color);
            line-height: 1.5;
        }

        .modal-footer {
            padding: 25px 30px;
            background: rgba(255, 255, 255, 0.05);
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            gap: 15px;
            justify-content: center;
        }

        .modal-btn {
            padding: 14px 28px;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
            min-width: 150px;
            justify-content: center;
        }

        .modal-btn.save-btn {
            background: var(--primary-mint);
            color: black;
        }

        .modal-btn.save-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(6, 214, 160, 0.3);
        }

        .modal-btn.delete-btn {
            background: var(--primary-red);
            color: white;
        }

        .modal-btn.delete-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 91, 102, 0.3);
        }

        .modal-btn.assign-btn {
            background: var(--primary-blue);
            color: white;
        }

        .modal-btn.assign-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 149, 0, 0.3);
        }

        /* Validation Styles */
        .validation-error {
            color: var(--primary-red);
            font-size: 12px;
            margin-top: 5px;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .conflict-warning {
            background: rgba(255, 91, 102, 0.1);
            border: 1px solid rgba(255, 91, 102, 0.3);
            border-radius: 8px;
            padding: 12px;
            margin-top: 10px;
            color: var(--primary-red);
            font-size: 13px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .halls-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            
            .modal-content {
                width: 95%;
                margin: 5% auto;
            }
            
            .form-row {
                flex-direction: column;
            }
            
            .showtime-edit-item {
                grid-template-columns: 1fr;
                gap: 10px;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .schedule-type-selector {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
    <div class="hall-management-container">

        <!-- Page Header -->
        <div class="page-header">
            <div class="page-title-section">
                <h1 class="page-title">Hall Management</h1>
            </div>
            
            <!-- Date Selector -->
            <div class="date-controls">
                <label>Select Date:</label>
                <asp:TextBox ID="txtSelectedDate" runat="server" TextMode="Date" CssClass="form-control" AutoPostBack="true" OnTextChanged="txtSelectedDate_TextChanged"></asp:TextBox>
            </div>
        </div>
        
        <!-- Cinema Selection Tabs -->
        <div class="cinema-tabs">
            <asp:Repeater ID="rptCinemaTabs" runat="server">
                <ItemTemplate>
                    <asp:LinkButton ID="lnkCinemaTab" runat="server" 
                        CommandArgument='<%# Eval("CinemaID") %>'
                        OnCommand="lnkCinemaTab_Command"
                        CssClass='<%# "cinema-tab" + (Convert.ToInt32(Eval("CinemaID")) == SelectedCinemaID ? " active" : "") %>'>
                        <i class="fas fa-map-marker-alt"></i>
                        <%# Eval("Name") %>
                    </asp:LinkButton>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <!-- Date Info Banner -->
        <div class="date-info-banner">
            <div class="date-info-content">
                <i class="fas fa-calendar-alt"></i>
                <span>
                    Viewing halls for <strong><%= GetDateDisplayText() %></strong>
                </span>
                <% if (IsToday) { %>
                    <div class="live-indicator">
                        <span class="live-dot"></span>
                        <span>Live Status - Real Time: <span id="currentTime"></span></span>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Control Bar -->
        <div class="control-bar">
            <!-- Status Filters -->
            <div class="filter-group">
                <label>Filter by Status:</label>
                <div class="filter-buttons">
                    <button type="button" class="filter-btn active" data-status="all">
                        <i class="fas fa-th"></i> All Halls
                    </button>
                    <% if (!IsPastDate) { %>
                        <button type="button" class="filter-btn" data-status="available">
                            <i class="fas fa-door-open"></i> Available
                        </button>
                        <button type="button" class="filter-btn" data-status="occupied">
                            <i class="fas fa-film"></i> Occupied
                        </button>
                        <button type="button" class="filter-btn" data-status="maintenance">
                            <i class="fas fa-tools"></i> Maintenance
                        </button>
                        <button type="button" class="filter-btn" data-status="cleaning">
                            <i class="fas fa-broom"></i> Cleaning
                        </button>
                    <% } %>
                </div>
            </div>
            
            <% if (!IsPastDate) { %>
                <asp:Button ID="btnAddHall" runat="server" 
                    Text="Add New Hall" 
                    CssClass="add-hall-btn" 
                    UseSubmitBehavior="false"
                    OnClientClick="return openAddModal();" />
            <% } %>
        </div>

        <!-- Halls Grid -->
        <div class="halls-grid" id="hallsGrid">
            <asp:Repeater ID="rptHalls" runat="server">
                <ItemTemplate>
                    <div class="hall-card <%# Eval("CalculatedStatus") %>" data-id="<%# Eval("HallID") %>" data-status="<%# Eval("CalculatedStatus") %>">
                        <div class="hall-header">
                            <div class="hall-title-section">
                                <h4><%# Eval("HallName") %></h4>
                            </div>
                            <div class="hall-status-badge <%# Eval("CalculatedStatus") %>">
                                <%# GetStatusIcon(Eval("CalculatedStatus").ToString()) %>
                                <span><%# GetStatusText(Eval("CalculatedStatus").ToString()) %></span>
                            </div>
                        </div>
                        
                        <!-- Movie Information Section -->
                        <div class="movie-info-section">
                            <%# GetShowtimeDisplay(Container.DataItem) %>
                        </div>
                        
                        <!-- Hall Notes -->
                        <%# GetNotesDisplay(Eval("CalculatedNotes").ToString()) %>
                        
                        <div class="hall-actions">
                            <!-- Edit Button - Only show for non-past dates -->
                            <% if (!IsPastDate) { %>
                                <asp:Button ID="btnEditHall" runat="server"
                                    CommandArgument='<%# Eval("HallID") %>'
                                    OnCommand="btnEditHall_Command"
                                    CssClass="action-btn edit-btn"
                                    UseSubmitBehavior="false"
                                    OnClientClick='<%# "return handleEditClick(\"" + Eval("HallID") + "\");" %>'
                                    Text="Edit Hall" />
                            <% } %>

                            <!-- Assign Movie Button - Only for future dates and available halls -->
                            <%# GetAssignButtonDisplay(Eval("CalculatedStatus").ToString(), Eval("HallID").ToString(), Eval("HallName").ToString()) %>
                        </div>

                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <!-- Add/Edit Hall Modal -->
        <div id="hallModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h4 id="modalTitle">Add New Hall</h4>
                    <button type="button" class="close-modal" onclick="return closeModal();">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="modal-body">
                    <asp:HiddenField ID="hdnHallID" runat="server" />
                    <asp:HiddenField ID="hdnModalMode" runat="server" />
                    
                    <div class="form-group">
                        <label>
                            <i class="fas fa-door-open"></i> Hall Name
                        </label>
                        <asp:TextBox ID="txtHallName" runat="server" CssClass="form-control" placeholder="Enter hall name (e.g., Hall 7)" MaxLength="50"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvHallName" runat="server" 
                            ControlToValidate="txtHallName" 
                            ErrorMessage="Hall name is required" 
                            CssClass="validation-error" 
                            Display="Dynamic" 
                            ValidationGroup="HallValidation">
                            <i class="fas fa-exclamation-triangle"></i> Hall name is required
                        </asp:RequiredFieldValidator>
                        <asp:RegularExpressionValidator ID="revHallName" runat="server"
                            ControlToValidate="txtHallName"
                            ValidationExpression="^[a-zA-Z0-9\s\-]{1,50}$"
                            ErrorMessage="Hall name can only contain letters, numbers, spaces, and hyphens"
                            CssClass="validation-error"
                            Display="Dynamic"
                            ValidationGroup="HallValidation">
                            <i class="fas fa-exclamation-triangle"></i> Invalid characters in hall name
                        </asp:RegularExpressionValidator>
                    </div>
                    
                    <div class="form-group">
                        <label>
                            <i class="fas fa-sticky-note"></i> Notes
                        </label>
                        <asp:TextBox ID="txtHallNotes" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control" placeholder="Any additional notes about this hall..." MaxLength="255"></asp:TextBox>
                    </div>

                    <!-- Status Change Section -->
                    <div id="statusChangeSection" runat="server" style="display:none;">
                        <div class="form-group">
                            <label>
                                <i class="fas fa-cog"></i> Hall Status
                            </label>
                            <asp:DropDownList ID="ddlHallStatus" runat="server" CssClass="form-control dropdown-dark">
                                <asp:ListItem Value="">Keep current status</asp:ListItem>
                                <asp:ListItem Value="Available">Available</asp:ListItem>
                                <asp:ListItem Value="Maintenance">Maintenance</asp:ListItem>
                                <asp:ListItem Value="Cleaning">Cleaning</asp:ListItem>
                            </asp:DropDownList>
                            <small class="status-help-text">
                                <% if (IsToday) { %>
                                    Movies can still be assigned if there are no time conflicts.
                                <% } else if (IsFuture) { %>
                                    Movies can still be assigned if there are no conflicts.
                                <% } %>
                            </small>
                        </div>
                    </div>
                </div>
                
                <div class="modal-footer">
                    <asp:Button ID="btnSaveHall" runat="server" Text="Save Changes" 
                        CssClass="modal-btn save-btn" OnClick="btnSaveHall_Click" 
                        ValidationGroup="HallValidation" UseSubmitBehavior="true" />
                    <asp:Button ID="btnDeleteHall" runat="server" Text="Delete Hall" 
                        CssClass="modal-btn delete-btn" OnClick="btnDeleteHall_Click" 
                        OnClientClick="return confirm('Are you sure you want to delete this hall? This action cannot be undone.');" 
                        UseSubmitBehavior="true" />
                </div>
            </div>
        </div>

        <!-- Assign Movie Modal -->
        <div id="assignMovieModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h4><i class="fas fa-film"></i> Assign Movie to <span id="assignHallName"></span></h4>
                    <button type="button" class="close-modal" onclick="return closeAssignModal();">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="modal-body">
                    <asp:HiddenField ID="hdnAssignHallID" runat="server" />
                    
                    <div class="form-group">
                        <label>
                            <i class="fas fa-film"></i> Select Movie
                        </label>
                        <asp:DropDownList ID="ddlMovieSelect" runat="server" CssClass="form-control dropdown-dark" onchange="calculateEndTime()">
                            <asp:ListItem Value="">-- Select a Movie --</asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvMovie" runat="server" 
                            ControlToValidate="ddlMovieSelect" 
                            InitialValue=""
                            ErrorMessage="Please select a movie" 
                            CssClass="validation-error" 
                            Display="Dynamic" 
                            ValidationGroup="AssignValidation">
                            <i class="fas fa-exclamation-triangle"></i> Please select a movie
                        </asp:RequiredFieldValidator>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label>
                                <i class="fas fa-clock"></i> Start Time
                            </label>
                            <asp:TextBox ID="txtStartTime" runat="server" TextMode="Time" CssClass="form-control" onchange="calculateEndTime()"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvStartTime" runat="server" 
                                ControlToValidate="txtStartTime" 
                                ErrorMessage="Start time is required" 
                                CssClass="validation-error" 
                                Display="Dynamic" 
                                ValidationGroup="AssignValidation">
                                <i class="fas fa-exclamation-triangle"></i> Start time is required
                            </asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label>
                                <i class="fas fa-clock"></i> End Time (Auto-calculated)
                            </label>
                            <asp:TextBox ID="txtEndTimeDisplay" runat="server" CssClass="form-control" ReadOnly="true" 
                                placeholder="Select movie and start time first" 
                                style="background-color: var(--darker-bg); color: var(--primary-mint); font-weight: 600;"></asp:TextBox>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label>
                            <i class="fas fa-dollar-sign"></i> Ticket Price (RM)
                        </label>
                        <asp:TextBox ID="txtPrice" runat="server" TextMode="Number" step="0.01" min="0" max="999.99" CssClass="form-control" placeholder="e.g., 22.00"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvPrice" runat="server" 
                            ControlToValidate="txtPrice" 
                            ErrorMessage="Price is required" 
                            CssClass="validation-error" 
                            Display="Dynamic" 
                            ValidationGroup="AssignValidation">
                            <i class="fas fa-exclamation-triangle"></i> Price is required
                        </asp:RequiredFieldValidator>
                        <asp:RangeValidator ID="rvPrice" runat="server" 
                            ControlToValidate="txtPrice" 
                            MinimumValue="0.01" 
                            MaximumValue="999.99" 
                            Type="Double"
                            ErrorMessage="Price must be between RM 0.01 and RM 999.99" 
                            CssClass="validation-error" 
                            Display="Dynamic" 
                            ValidationGroup="AssignValidation">
                            <i class="fas fa-exclamation-triangle"></i> Price must be between RM 0.01 and RM 999.99
                        </asp:RangeValidator>
                    </div>

                    <!-- Time Conflict Warning -->
                    <div id="timeConflictWarning" class="conflict-warning" style="display: none;">
                        <i class="fas fa-exclamation-triangle"></i>
                        <span>Time slot conflicts with existing showtime. Please choose another time.</span>
                    </div>
                </div>
                
                <div class="modal-footer">
                    <asp:Button ID="btnAssignMovie" runat="server" Text="Assign Movie" 
                        CssClass="modal-btn assign-btn" OnClick="btnAssignMovie_Click" 
                        ValidationGroup="AssignValidation" UseSubmitBehavior="true" />
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        // Global variables
        window.calculateEndTime = calculateEndTime;
        window.updateShowtimeEndTime = updateShowtimeEndTime;
        window.openAssignModal = openAssignModal;
        let currentHallData = null;

        // Update current time display for today
        <% if (IsToday) { %>
        function updateCurrentTime() {
            const now = new Date();
            const malaysiaTime = new Date(now.toLocaleString("en-US", { timeZone: "Asia/Kuala_Lumpur" }));
            const timeString = malaysiaTime.toLocaleTimeString('en-US', {
                hour: '2-digit',
                minute: '2-digit',
                second: '2-digit',
                hour12: true
            });
            const currentTimeElement = document.getElementById('currentTime');
            if (currentTimeElement) {
                currentTimeElement.textContent = timeString;
            }
        }

        updateCurrentTime();
        setInterval(updateCurrentTime, 1000);

        // Auto-refresh hall status every 30 seconds for real-time updates
        setInterval(function () {
            window.location.reload();
        }, 30000);
        <% } %>

        // Modal management functions - FIXED VERSION
        function openAddModal() {
            console.log('Opening Add Modal');
            try {
                // Prevent any postback
                event.preventDefault();
                event.stopPropagation();

                document.getElementById('modalTitle').innerHTML = '<i class="fas fa-plus"></i> Add New Hall';
                document.getElementById('<%= hdnModalMode.ClientID %>').value = 'add';
                document.getElementById('<%= hdnHallID.ClientID %>').value = '';
                document.getElementById('<%= txtHallName.ClientID %>').value = '';
                document.getElementById('<%= txtHallNotes.ClientID %>').value = '';

                const statusDropdown = document.getElementById('<%= ddlHallStatus.ClientID %>');
                if (statusDropdown) {
                    statusDropdown.selectedIndex = 0;
                }

                // Hide delete button for add mode
                const deleteBtn = document.getElementById('<%= btnDeleteHall.ClientID %>');
                if (deleteBtn) deleteBtn.style.display = 'none';

                // Hide sections that shouldn't show in add mode
                const statusSection = document.getElementById('<%= statusChangeSection.ClientID %>');
                if (statusSection) statusSection.style.display = 'none';

                // Show the modal
                const modal = document.getElementById('hallModal');
                if (modal) {
                    modal.style.display = 'block';
                    document.body.style.overflow = 'hidden';
                    document.body.classList.add('modal-open');
                }

                moviesToRemove = [];
                originalShowtimes = [];
            } catch (error) {
                console.error('Error opening add modal:', error);
            }
            return false;
        }

        function openEditModal() {
            console.log('Opening Edit Modal');
            const modal = document.getElementById('hallModal');
            if (modal) {
                modal.style.display = 'block';
                document.body.style.overflow = 'hidden';
                document.body.classList.add('modal-open');

                // Initialize arrays for showtime management
                moviesToRemove = [];
                originalShowtimes = [];
            }
        }

        function openAssignModal(hallId, hallName) {
            try {
                if (event) {
                    event.preventDefault();
                    event.stopPropagation();
                }

                // Clear all fields first
                clearAssignModalFields();

                // Set modal data
                document.getElementById('assignHallName').textContent = hallName;
                document.getElementById('<%= hdnAssignHallID.ClientID %>').value = hallId;

                const modal = document.getElementById('assignMovieModal');
                if (modal) {
                    modal.style.display = 'block';
                    document.body.style.overflow = 'hidden';
                    document.body.classList.add('modal-open');
                }

                // Ensure event listeners are attached after modal opens
                setTimeout(() => {
                    const movieSelect = document.getElementById('<%= ddlMovieSelect.ClientID %>');
                    const startTimeInput = document.getElementById('<%= txtStartTime.ClientID %>');

                    if (movieSelect) {
                        // Remove any existing listeners and add new ones
                        movieSelect.removeEventListener('change', calculateEndTime);
                        movieSelect.addEventListener('change', calculateEndTime);
                    }

                    if (startTimeInput) {
                        // Remove any existing listeners and add new ones
                        startTimeInput.removeEventListener('change', calculateEndTime);
                        startTimeInput.addEventListener('change', calculateEndTime);
                    }
                }, 100);

            } catch (error) {
                console.error('Error opening assign modal:', error);
            }
            return false;
        }

        function closeAssignModal() {
            const modal = document.getElementById('assignMovieModal');
            if (modal) {
                modal.style.display = 'none';
                document.body.style.overflow = '';
                document.body.classList.remove('modal-open');
            }

            // Clear form
            clearEndTime();
            const conflictWarning = document.getElementById('timeConflictWarning');
            if (conflictWarning) conflictWarning.style.display = 'none';
        }

        function validateAssignMovie() {
            const movie = document.getElementById('<%= ddlMovieSelect.ClientID %>').value;
            const startTime = document.getElementById('<%= txtStartTime.ClientID %>').value;
            const price = document.getElementById('<%= txtPrice.ClientID %>').value;
            const endTime = document.getElementById('<%= txtEndTimeDisplay.ClientID %>').value;
            const conflictWarning = document.getElementById('timeConflictWarning');

            // Clear previous error states
            clearValidationErrors();

            let isValid = true;
            let errorMessages = [];

            if (!movie) {
                errorMessages.push('Please select a movie');
                highlightError('<%= ddlMovieSelect.ClientID %>');
                isValid = false;
            }
            if (!startTime) {
                errorMessages.push('Please enter start time');
                highlightError('<%= txtStartTime.ClientID %>');
                isValid = false;
            }
            if (!endTime) {
                errorMessages.push('End time not calculated - please select movie and start time');
                isValid = false;
            }
            if (!price || parseFloat(price) <= 0 || parseFloat(price) > 999.99) {
                errorMessages.push('Please enter a valid price between RM 0.01 and RM 999.99');
                highlightError('<%= txtPrice.ClientID %>');
                isValid = false;
            }
            if (conflictWarning && conflictWarning.style.display !== 'none') {
                errorMessages.push('Please resolve time conflict before assigning movie');
                isValid = false;
            }

            if (!isValid) {
                showValidationMessage(errorMessages.join('\n'), 'error');
            }

            return isValid;
        }

        function clearValidationErrors() {
            const inputs = [
        '<%= ddlMovieSelect.ClientID %>',
        '<%= txtStartTime.ClientID %>',
                '<%= txtPrice.ClientID %>'
            ];

            inputs.forEach(id => {
                const element = document.getElementById(id);
                if (element) {
                    element.style.borderColor = 'var(--border-color)';
                }
            });
        }

        function highlightError(elementId) {
            const element = document.getElementById(elementId);
            if (element) {
                element.style.borderColor = 'var(--primary-red)';
                element.focus();
            }
        }

        function showValidationMessage(message, type) {
            const messageType = type === 'error' ? 'Validation Error' : 'Success';
            alert(messageType + ':\n' + message);
        }

        function closeModal() {
            console.log('Closing Modal');
            const modal = document.getElementById('hallModal');
            if (modal) {
                modal.style.display = 'none';
                document.body.style.overflow = '';
                document.body.classList.remove('modal-open');
            }
            moviesToRemove = [];
            originalShowtimes = [];
        }

        // Fixed edit handler to prevent postback issues
        function handleEditClick(hallId) {
            console.log('Edit button clicked for hall:', hallId);
            try {
                // Prevent default action
                if (event) {
                    event.preventDefault();
                    event.stopPropagation();
                }

                // Show loading state
                const editButton = event.target.closest('.action-btn');
                if (editButton) {
                    editButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Loading...';
                    editButton.disabled = true;
                }

                // Use setTimeout to ensure proper execution
                setTimeout(function() {
                    // Trigger the server-side event through postback
                    __doPostBack('', 'edit_' + hallId);
                }, 100);

            } catch (error) {
                console.error('Error in handleEditClick:', error);
            }
            return false;
        }

        // Calculate end time based on movie duration and start time
        function calculateEndTime() {
            const movieSelect = document.getElementById('<%= ddlMovieSelect.ClientID %>');
            const startTimeInput = document.getElementById('<%= txtStartTime.ClientID %>');
            const endTimeDisplay = document.getElementById('<%= txtEndTimeDisplay.ClientID %>');

            if (!movieSelect || !startTimeInput || !endTimeDisplay) return;

            const selectedOption = movieSelect.options[movieSelect.selectedIndex];
            const startTime = startTimeInput.value;

            // Check if both movie and start time are selected
            if (selectedOption && selectedOption.value && startTime) {
                const duration = parseInt(selectedOption.getAttribute('data-duration'));
                if (duration && duration > 0) {
                    const [hours, minutes] = startTime.split(':').map(Number);
                    const startDate = new Date();
                    startDate.setHours(hours, minutes, 0, 0);

                    // Calculate end time
                    const endDate = new Date(startDate.getTime() + duration * 60000);

                    // Format and display end time
                    const endTimeString = endDate.toLocaleTimeString('en-US', {
                        hour: '2-digit',
                        minute: '2-digit',
                        hour12: true
                    });

                    endTimeDisplay.value = endTimeString;
                    endTimeDisplay.style.backgroundColor = 'rgba(6, 214, 160, 0.1)';
                    endTimeDisplay.style.borderColor = 'rgba(6, 214, 160, 0.3)';
                    endTimeDisplay.style.color = 'var(--primary-mint)';
                    endTimeDisplay.style.fontWeight = '600';

                    // Check for conflicts after calculation
                    checkTimeConflict();
                } else {
                    clearEndTime();
                }
            } else {
                clearEndTime();
            }
        }

        function clearEndTime() {
            const endTimeDisplay = document.getElementById('<%= txtEndTimeDisplay.ClientID %>');
            const conflictWarning = document.getElementById('timeConflictWarning');

            if (endTimeDisplay) {
                endTimeDisplay.value = '';
                endTimeDisplay.style.backgroundColor = 'var(--darker-bg)';
                endTimeDisplay.style.borderColor = 'var(--border-color)';
                endTimeDisplay.style.color = 'var(--text-muted)';
                endTimeDisplay.style.fontWeight = 'normal';
            }

            if (conflictWarning) {
                conflictWarning.style.display = 'none';
            }
        }

        function clearAssignModalFields() {
            const ddlMovie = document.getElementById('<%= ddlMovieSelect.ClientID %>');
            const txtStartTime = document.getElementById('<%= txtStartTime.ClientID %>');
            const txtPrice = document.getElementById('<%= txtPrice.ClientID %>');
            const txtEndTime = document.getElementById('<%= txtEndTimeDisplay.ClientID %>');
    
            if (ddlMovie) ddlMovie.selectedIndex = 0;
            if (txtStartTime) txtStartTime.value = '';
            if (txtPrice) txtPrice.value = '';
            if (txtEndTime) {
                txtEndTime.value = '';
                txtEndTime.style.backgroundColor = 'var(--darker-bg)';
                txtEndTime.style.borderColor = 'var(--border-color)';
                txtEndTime.style.color = 'var(--text-muted)';
                txtEndTime.style.fontWeight = 'normal';
            }
    
            document.getElementById('<%= hdnAssignHallID.ClientID %>').value = '';

            const conflictWarning = document.getElementById('timeConflictWarning');
            if (conflictWarning) conflictWarning.style.display = 'none';
        }


        // Check for time conflicts
        function checkTimeConflict() {
            const hallId = document.getElementById('<%= hdnAssignHallID.ClientID %>').value;
            const movieSelect = document.getElementById('<%= ddlMovieSelect.ClientID %>');
            const startTime = document.getElementById('<%= txtStartTime.ClientID %>').value;
            const conflictWarning = document.getElementById('timeConflictWarning');

            const selectedOption = movieSelect.options[movieSelect.selectedIndex];

            if (!hallId || !selectedOption.value || !startTime) {
                if (conflictWarning) conflictWarning.style.display = 'none';
                return;
            }

            const duration = parseInt(selectedOption.getAttribute('data-duration'));
            if (!duration) {
                if (conflictWarning) conflictWarning.style.display = 'none';
                return;
            }

            // Show loading state
            if (conflictWarning) {
                conflictWarning.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Checking for conflicts...';
                conflictWarning.style.display = 'block';
                conflictWarning.style.backgroundColor = 'rgba(255, 149, 0, 0.1)';
                conflictWarning.style.borderColor = 'rgba(255, 149, 0, 0.3)';
                conflictWarning.style.color = 'var(--primary-orange)';
            }

            // Make AJAX call to check conflict
            const xhr = new XMLHttpRequest();
            xhr.open('POST', 'Hall.aspx/CheckTimeConflict', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
    
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            const response = JSON.parse(xhr.responseText);
                            if (response.d && response.d.hasConflict && conflictWarning) {
                                conflictWarning.innerHTML = '<i class="fas fa-exclamation-triangle"></i> ' + response.d.message;
                                conflictWarning.style.display = 'block';
                                conflictWarning.style.backgroundColor = 'rgba(255, 91, 102, 0.1)';
                                conflictWarning.style.borderColor = 'rgba(255, 91, 102, 0.3)';
                                conflictWarning.style.color = 'var(--primary-red)';
                            } else if (conflictWarning) {
                                conflictWarning.style.display = 'none';
                            }
                        } catch (e) {
                            console.error('Error parsing conflict check response:', e);
                            if (conflictWarning) conflictWarning.style.display = 'none';
                        }
                    } else {
                        console.error('Error checking conflict:', xhr.status);
                        if (conflictWarning) conflictWarning.style.display = 'none';
                    }
                }
            };

            const data = JSON.stringify({
                hallId: hallId,
                startTime: startTime,
                duration: duration,
                selectedDate: '<%= SelectedDate.ToString("yyyy-MM-dd") %>'
            });

            xhr.send(data);
        }


        function updateShowtimeEndTime(startTimeInput) {
            const showtimeItem = startTimeInput.closest('.showtime-edit-item');
            const endTimeDisplay = showtimeItem.querySelector('.showtime-end-time');
            const duration = parseInt(startTimeInput.getAttribute('data-duration'));

            if (startTimeInput.value && duration) {
                const [hours, minutes] = startTimeInput.value.split(':').map(Number);
                const startDate = new Date();
                startDate.setHours(hours, minutes, 0, 0);

                const endDate = new Date(startDate.getTime() + duration * 60000);
                const endTimeString = endDate.toLocaleTimeString('en-US', {
                    hour: '2-digit',
                    minute: '2-digit',
                    hour12: true
                });

                endTimeDisplay.value = endTimeString;
                endTimeDisplay.style.color = 'var(--primary-mint)';
            } else {
                endTimeDisplay.value = '';
                endTimeDisplay.style.color = 'var(--text-muted)';
            }
        }

        function saveBtnClickHandler() {
            return true;
        }

        // Filter functionality - FIXED
        function initializeFilters() {
            const filterButtons = document.querySelectorAll('.filter-btn');
            filterButtons.forEach(btn => {
                // Remove any existing event listeners
                btn.replaceWith(btn.cloneNode(true));
            });

            // Re-attach event listeners to cloned buttons
            const newFilterButtons = document.querySelectorAll('.filter-btn');
            newFilterButtons.forEach(btn => {
                btn.addEventListener('click', function(e) {
                    e.preventDefault();
                    e.stopPropagation();

                    // Remove active class from all buttons
                    newFilterButtons.forEach(b => b.classList.remove('active'));
                    // Add active class to clicked button
                    this.classList.add('active');

                    const status = this.dataset.status;
                    const hallCards = document.querySelectorAll('.hall-card');

                    hallCards.forEach(card => {
                        if (status === 'all' || card.dataset.status === status) {
                            card.style.display = 'block';
                        } else {
                            card.style.display = 'none';
                        }
                    });
                });
            });
        }

        // Main initialization
        document.addEventListener('DOMContentLoaded', function() {
            console.log('DOM loaded - initializing event listeners');

            // Initialize filters
            initializeFilters();
            initializeShowtimeEndTimes();

            if (typeof (Sys) !== 'undefined') {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    setTimeout(function () {
                        initializeShowtimeEndTimes();
                    }, 100);
                });
            }

            const saveButton = document.getElementById('<%= btnSaveHall.ClientID %>');
            if (saveButton) {
                saveButton.addEventListener('click', function (e) {
                    // Validate and save showtime changes first
                    if (!saveShowtimeChanges()) {
                        e.preventDefault();
                        return false;
                    }
                    return true; // Allow normal form submission
                });
            }

            const movieSelect = document.getElementById('<%= ddlMovieSelect.ClientID %>');
            const startTimeInput = document.getElementById('<%= txtStartTime.ClientID %>');

            if (movieSelect) {
                movieSelect.addEventListener('change', calculateEndTime);
            }

            if (startTimeInput) {
                startTimeInput.addEventListener('change', calculateEndTime);
            }

            window.addEventListener('click', function (event) {
                if (event.target.id === 'hallModal') {
                    closeModal();
                }
                if (event.target.id === 'assignMovieModal') {
                    closeAssignModal();
                }
            });

            // Initialize Add Hall button - FIXED
            const addButtons = document.querySelectorAll('.add-hall-btn');
            addButtons.forEach(btn => {
                btn.addEventListener('click', function(e) {
                    e.preventDefault();
                    e.stopPropagation();
                    openAddModal();
                });
            });

            // Close modals when clicking outside
            window.addEventListener('click', function(event) {
                if (event.target.id === 'hallModal') {
                    closeModal();
                }
                if (event.target.id === 'assignMovieModal') {
                    closeAssignModal();
                }
            });

            // Close buttons
            const closeButtons = document.querySelectorAll('.close-modal');
            closeButtons.forEach(btn => {
                btn.addEventListener('click', function(e) {
                    e.preventDefault();
                    e.stopPropagation();
                    closeModal();
                    closeAssignModal();
                });
            });

            // Add hall card animations
            setTimeout(() => {
                document.querySelectorAll('.hall-card').forEach((card, index) => {
                    card.style.animationDelay = `${index * 0.1}s`;
                    card.style.opacity = '0';
                    card.style.transform = 'translateY(30px)';

                    setTimeout(() => {
                        card.style.transition = 'all 0.6s ease';
                        card.style.opacity = '1';
                        card.style.transform = 'translateY(0)';
                    }, index * 100);
                });
            }, 100);

            // Fix for ASP.NET postback issues
            if (typeof(Sys) !== 'undefined') {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function() {
                    console.log('Postback completed - reinitializing');
                    setTimeout(function() {
                        initializeAfterPostback();
                    }, 100);
                });
            }
        });

        function initializeAfterPostback() {
            // Reinitialize all event listeners after postback
            console.log('Reinitializing after postback');

            // Reinitialize filters
            initializeFilters();

            // Reinitialize Add Hall buttons
            const addButtons = document.querySelectorAll('.add-hall-btn');
            addButtons.forEach(btn => {
                btn.onclick = function(e) {
                    e.preventDefault();
                    e.stopPropagation();
                    openAddModal();
                    return false;
                };
            });

            // Reinitialize close buttons
            const closeButtons = document.querySelectorAll('.close-modal');
            closeButtons.forEach(btn => {
                btn.onclick = function(e) {
                    e.preventDefault();
                    closeModal();
                    closeAssignModal();
                    return false;
                };
            });
        }

        // Validation functions
        function validateHallName() {
            const hallName = document.getElementById('<%= txtHallName.ClientID %>').value.trim();
            if (!hallName) {
                showMessage('Hall name is required', 'error');
                return false;
            }
            if (!/^[a-zA-Z0-9\s\-]{1,50}$/.test(hallName)) {
                showMessage('Hall name can only contain letters, numbers, spaces, and hyphens', 'error');
                return false;
            }
            return true;
        }

        function validateAssignMovie() {
            const movie = document.getElementById('<%= ddlMovieSelect.ClientID %>').value;
            const startTime = document.getElementById('<%= txtStartTime.ClientID %>').value;
            const price = document.getElementById('<%= txtPrice.ClientID %>').value;
            const conflictWarning = document.getElementById('timeConflictWarning');

            if (!movie) {
                showMessage('Please select a movie', 'error');
                return false;
            }
            if (!startTime) {
                showMessage('Please enter start time', 'error');
                return false;
            }
            if (!price || parseFloat(price) <= 0 || parseFloat(price) > 999.99) {
                showMessage('Please enter a valid price between RM 0.01 and RM 999.99', 'error');
                return false;
            }
            if (conflictWarning && conflictWarning.style.display !== 'none') {
                showMessage('Please resolve time conflict before assigning movie', 'error');
                return false;
            }

            return true;
        }

        // Message display function
        function showMessage(message, type) {
            const messageType = type === 'error' ? 'Error' : 'Success';
            alert(messageType + ': ' + message);
        }

        // Form submission validation
        function validateFormBeforeSubmit(validationGroup) {
            if (validationGroup === 'HallValidation') {
                return validateHallName();
            } else if (validationGroup === 'AssignValidation') {
                return validateAssignMovie();
            }
            return true;
        }

        // Global function to ensure it's accessible from HTML
        window.openAddModal = openAddModal;
        window.openAssignModal = openAssignModal;
        window.handleEditClick = handleEditClick;
        window.closeModal = closeModal;
        window.closeAssignModal = closeAssignModal;
        window.calculateEndTime = calculateEndTime;
        window.updateShowtimeEndTime = updateShowtimeEndTime;
    </script>
</asp:Content>
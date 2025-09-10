<%@ Page Title="Page Not Found - CinemaHub" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="404page.aspx.cs" Inherits="MovieTicketingSystem._404page" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="<%= ResolveUrl("~/Styles/ErrorPages.css") %>" rel="stylesheet" />
    <style>
        /* Fallback inline styles for error pages */
        .error-container {
            min-height: 70vh;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            text-align: center;
            padding: 3rem 2rem;
            background: linear-gradient(135deg, #000000 0%, #0a0a0a 50%, #000000 100%);
            position: relative;
            overflow: hidden;
        }
        .error-icon {
            font-size: 8rem;
            margin-bottom: 2rem;
            background: linear-gradient(135deg, #ff4d4d, #d92626);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: pulse 2s infinite;
        }
        .error-title {
            font-family: 'Poppins', sans-serif;
            font-size: 3.5rem;
            font-weight: 800;
            color: #f8f9fa;
            margin-bottom: 1.5rem;
            text-shadow: 0 0 20px rgba(255, 77, 77, 0.2);
        }
        .error-subtitle {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            font-weight: 600;
            color: #ff4d4d;
            margin-bottom: 2rem;
        }
        .error-message {
            font-family: 'Poppins', sans-serif;
            font-size: 1.2rem;
            color: #adb5bd;
            margin-bottom: 3rem;
            max-width: 600px;
            line-height: 1.8;
        }
        .action-btn {
            display: inline-block;
            padding: 1rem 2.5rem;
            background: linear-gradient(135deg, #ff4d4d, #d92626);
            color: white;
            text-decoration: none;
            border-radius: 50px;
            font-family: 'Poppins', sans-serif;
            font-weight: 600;
            font-size: 1.1rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.4s ease;
            box-shadow: 0 8px 25px rgba(255, 77, 77, 0.3);
            margin: 0.5rem;
        }
        .action-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 35px rgba(255, 77, 77, 0.4);
            color: white;
            text-decoration: none;
        }
        .secondary-btn {
            display: inline-block;
            padding: 0.8rem 2rem;
            background: transparent;
            color: #f8f9fa;
            text-decoration: none;
            border: 2px solid #ff4d4d;
            border-radius: 50px;
            font-family: 'Poppins', sans-serif;
            font-weight: 600;
            font-size: 1rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            transition: all 0.3s ease;
            margin: 0.5rem;
        }
        .secondary-btn:hover {
            background: linear-gradient(135deg, #ff4d4d, #d92626);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(255, 77, 77, 0.3);
            text-decoration: none;
        }
        .error-code {
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            color: #adb5bd;
            margin-top: 2rem;
            padding: 0.5rem 1rem;
            background: rgba(255, 77, 77, 0.1);
            border: 1px solid rgba(255, 77, 77, 0.2);
            border-radius: 25px;
            font-weight: 500;
        }
        .floating-element {
            position: absolute;
            opacity: 0.1;
            animation: float 6s ease-in-out infinite;
            font-size: 2rem;
        }
        .floating-element:nth-child(1) { top: 20%; left: 10%; animation-delay: 0s; }
        .floating-element:nth-child(2) { top: 60%; right: 15%; animation-delay: 2s; }
        .floating-element:nth-child(3) { bottom: 30%; left: 20%; animation-delay: 4s; }
        @keyframes pulse { 0%, 100% { transform: scale(1); } 50% { transform: scale(1.05); } }
        @keyframes float { 0%, 100% { transform: translateY(0px) rotate(0deg); } 50% { transform: translateY(-20px) rotate(180deg); } }
        .error-404 .error-icon::before { content: '🎬'; }
        .error-404 .error-title { background: linear-gradient(135deg, #ff4d4d, #d92626); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text; }
        @media (max-width: 768px) {
            .error-container { padding: 2rem 1rem; }
            .error-icon { font-size: 6rem; }
            .error-title { font-size: 2.5rem; }
            .error-subtitle { font-size: 1.2rem; }
            .error-message { font-size: 1rem; }
            .action-btn, .secondary-btn { padding: 0.8rem 2rem; font-size: 1rem; }
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="error-container error-404">
        <!-- Floating decorative elements -->
        <div class="floating-element">🎭</div>
        <div class="floating-element">🎪</div>
        <div class="floating-element">🎨</div>
        
        <!-- Main error content -->
        <div class="error-icon"></div>
        <h1 class="error-title">404</h1>
        <h2 class="error-subtitle">Oops! Page Not Found</h2>
        <p class="error-message">
            The page you're looking for seems to have vanished into the cinematic void. 
            It might have been removed, renamed, or simply doesn't exist in our movie universe.
        </p>
        
        <!-- Action buttons -->
        <div class="action-buttons">
            <a class="action-btn" href="MovieList.aspx">
                🎬 Back to Movie Collection
            </a>
            <a class="secondary-btn" href="Home.aspx">
                🏠 Return Home
            </a>
        </div>
        
        <!-- Error code display -->
        <div class="error-code">
            Error Code: 404 - Page Not Found
        </div>
    </div>
</asp:Content>

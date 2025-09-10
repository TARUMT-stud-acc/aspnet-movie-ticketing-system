<%@ Page Title="Page Not Found - CinemaHub" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="404page.aspx.cs" Inherits="MovieTicketingSystem._404page" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="~/Styles/ErrorPages.css" rel="stylesheet" />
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

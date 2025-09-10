<%@ Page Title="Error - CinemaHub" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="error.aspx.cs" Inherits="MovieTicketingSystem.error" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="~/Styles/ErrorPages.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="error-container error-general">
        <!-- Floating decorative elements -->
        <div class="floating-element">⚡</div>
        <div class="floating-element">🔧</div>
        <div class="floating-element">🎯</div>
        
        <!-- Main error content -->
        <div class="error-icon"></div>
        <h1 class="error-title">Error</h1>
        <h2 class="error-subtitle">Something Went Wrong</h2>
        <p class="error-message">
            We're experiencing some technical difficulties in our cinema system. 
            Our team has been notified and is working to resolve this issue.
        </p>
        
        <!-- Error message display -->
        <div class="error-details">
            <asp:Label ID="lblError" runat="server" CssClass="error-detail-text"></asp:Label>
        </div>
        
        <!-- Action buttons -->
        <div class="action-buttons">
            <a class="action-btn" href="Home.aspx">
                🏠 Return to Home
            </a>
            <a class="secondary-btn" href="MovieList.aspx">
                🎬 Browse Movies
            </a>
        </div>
        
        <!-- Error code display -->
        <div class="error-code">
            Error Code: 500 - Internal Server Error
        </div>
    </div>
</asp:Content>

<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="404page.aspx.cs" Inherits="MovieTicketingSystem._404page" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="error-container">
        <h2>Oops! Page not found (404)</h2>
        <p>The page you are looking for might have been removed, renamed, or doesn’t exist.</p>
        <p>
            <a class="action-btn" href="MovieList.aspx">🎬 Back to Movie Collection</a>
        </p>
    </div>
</asp:Content>

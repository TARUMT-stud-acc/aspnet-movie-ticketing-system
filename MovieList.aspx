<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="MovieList.aspx.cs" Inherits="MovieTicketingSystem.MovieList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Movie Collection</title>
<link href="/Styles/StyleSheet1.css" rel="stylesheet" type="text/css" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Label ID="lblError" runat="server" ForeColor="Red" Visible="false"></asp:Label>
    <div class="title-head">
        <h1 class="page-title">Movie Collection</h1>
    </div>
    <!-- Main Content Container -->
    <div class="main-container">
        
        <!-- Left Sidebar Filter -->
        <div class="filter-sidebar">
            <h3 class="filter-title">Filter Movies</h3>
            
            <div class="filter-group">
                <label class="filter-label">Genre</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="filter-dropdown" AutoPostBack="true" OnSelectedIndexChanged="ddlCategory_SelectedIndexChanged">
                    <asp:ListItem Text="All Genres" Value="" />
                </asp:DropDownList>
            </div>
            
            <div class="filter-group">
                <label class="filter-label">Rating</label>
                <asp:DropDownList ID="ddlLanguage" runat="server" CssClass="filter-dropdown" AutoPostBack="true" OnSelectedIndexChanged="ddlLanguage_SelectedIndexChanged">
                    <asp:ListItem Text="All Ratings" Value="" />
                </asp:DropDownList>
            </div>
            
            <asp:Button ID="btnResetFilter" runat="server" Text="Reset All" CssClass="action-btn reset-btn" OnClick="btnResetFilter_Click" />
        </div>
        <!-- Movie Grid -->
        <div class="movie-grid">
            <asp:Repeater ID="rptMovies" runat="server" OnItemCommand="rptMovies_ItemCommand">
                <ItemTemplate>
                    <asp:LinkButton runat="server" CommandName="ViewDetails" CommandArgument='<%# Eval("MovieId") %>'>
                        <div class="movie-card">
                            <asp:Image ID="imgPoster" runat="server" ImageUrl='<%# Eval("PosterUrl") %>' CssClass="movie-poster" />
                            <div class="movie-info">
                                <h4 class ="movie-title"><%# Eval("Title") %></h4>
                                <p><%# Eval("Category") %> | <%# Eval("Duration") %> min</p>
                                <p>Rating: <%# Eval("Rating") %></p>
                            </div>
                        </div>
                    </asp:LinkButton>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>
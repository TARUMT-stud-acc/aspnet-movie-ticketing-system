<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="MovieList.aspx.cs" Inherits="MovieTicketingSystem.MovieList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title></title>

<link href="/Styles/StyleSheet1.css" rel="stylesheet" type="text/css" />

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    
    <div class="title-head">
        <h1 class="page-title">Movie Collection</h1>
    </div>

    <!-- Main Content Container -->
    <div class="main-container">
        
        <!-- Left Sidebar Filter -->
        <div class="filter-sidebar">
            <h3 class="filter-title">Filter Movies</h3>
            
            <div class="filter-group">
                <label class="filter-label">Category</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="filter-dropdown" AutoPostBack="true" OnSelectedIndexChanged="ddlCategory_SelectedIndexChanged">
                    <asp:ListItem Text="All Categories" Value="" />
                    <asp:ListItem Text="Action" />
                    <asp:ListItem Text="Comedy" />
                    <asp:ListItem Text="Drama" />
                </asp:DropDownList>
            </div>
            
            <div class="filter-group">
                <label class="filter-label">Language</label>
                <asp:DropDownList ID="ddlLanguage" runat="server" CssClass="filter-dropdown" AutoPostBack="true" OnSelectedIndexChanged="ddlLanguage_SelectedIndexChanged">
                    <asp:ListItem Text="All Languages" Value="" />
                    <asp:ListItem Text="English" />
                    <asp:ListItem Text="Malay" />
                    <asp:ListItem Text="Chinese" />
                    <asp:ListItem Text="Korean" />
                </asp:DropDownList>
            </div>
            
            <div class="filter-group">
                <label class="filter-label">Rating</label>
                <asp:DropDownList ID="ddlRating" runat="server" CssClass="filter-dropdown" AutoPostBack="true" OnSelectedIndexChanged="ddlRating_SelectedIndexChanged">
                    <asp:ListItem Text="All Ratings" Value="" />
                    <asp:ListItem Text="G" />
                    <asp:ListItem Text="PG" />
                    <asp:ListItem Text="PG-13" />
                    <asp:ListItem Text="R" />
                    <asp:ListItem Text="NC-17" />
                </asp:DropDownList>
            </div>
            
            <asp:Button ID="btnResetFilter" runat="server" Text="Reset All" CssClass="action-btn reset-btn" OnClick="btnResetFilter_Click" />
        </div>

        <!-- Movie Grid -->
        <div class="movie-grid">
            <asp:Repeater ID="rptMovies" runat="server" OnItemCommand="rptMovies_ItemCommand">
                <ItemTemplate>
                    <asp:LinkButton runat="server" CommandName="ViewDetails" CommandArgument='<%# Eval("MovieID") %>'>
                        <div class="movie-card">
                            <asp:Image ID="imgPoster" runat="server" ImageUrl='<%# Eval("PosterUrl") %>' CssClass="movie-poster" />
                            <div class="movie-info">
                                <h4><%# Eval("Title") %></h4>
                                <p><%# Eval("Category") %> | <%# Eval("Language") %></p>
                                <p><%# Eval("Rating") %></p>
                            </div>
                        </div>
                    </asp:LinkButton>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

</asp:Content>

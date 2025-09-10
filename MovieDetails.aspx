<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="MovieDetails.aspx.cs" Inherits="MovieTicketingSystem.WebForm2" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title></title>
<link href="/Styles/StyleSheet1.css" rel="stylesheet" type="text/css" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblError" runat="server" ForeColor="Red" Visible="false"></asp:Label>
    <div>
    <div id="bannerSection" runat="server" class="movie-banner">
        <div class="banner-overlay">
            <div class="banner-content">
                <div class="movie-details">
                    <div>
                        <asp:Image ID="detailsPos" runat="server" CssClass="movie-poster" />
                    </div>
                    <div class="text-section">
                        <asp:Label ID="lblBannerTitle" runat="server" CssClass="banner-title" />
                        <br />
                        <asp:Label ID="lblBannerCategory" runat="server" CssClass="banner-category" />
                        <span class="separator">| </span>
                        <asp:Label ID="lblBannerLang" runat="server" CssClass="banner-category" />
                        <br />
                        <asp:Label ID="lblDur" runat="server" CssClass="banner-category" />
                        <br />
                        <asp:Label ID="lblRating" runat="server" CssClass="banner-category" />
                        <br />
                        <asp:Label ID="lblDesc" runat="server" CssClass="banner-category" />
                        
                    </div>
                </div>

                <br />

            </div>
        </div>
    </div>

    <!-- Show Dates Section -->
    <div class="date-container">
        <div class="date-row">
            <asp:Repeater ID="rptShowDates" runat="server" OnItemCommand="rptShowDates_ItemCommand" OnItemDataBound="rptShowDates_ItemDataBound">
                <ItemTemplate>
                    <asp:LinkButton ID="btnDate" runat="server"
                        CssClass="date-item"
                        CommandName="SelectDate"
                        CommandArgument='<%# Eval("ShowDate") %>'>
                        <div class="date-day"><%# Eval("DayNumber") %></div>
                        <div class="date-month"><%# Eval("MonthName") %></div>
                    </asp:LinkButton>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

    <!-- Cinema and Showtime Selection Section -->
    <div class="selection-container" id="selectionSection" runat="server">
        <div class="selection-content">
            <!-- Cinema Selection (Left Side) -->
            <div class="cinema-section">
                <h3 class="section-title">Select Cinema</h3>
                <asp:Repeater ID="rptCinemas" runat="server" OnItemCommand="rptCinemas_ItemCommand">
                    <ItemTemplate>
                        <asp:LinkButton ID="btnCinema" runat="server"
                            CssClass="cinema-item"
                            CommandName="SelectCinema"
                            CommandArgument='<%# Eval("TheaterId") %>'>
                            <div class="cinema-name"><%# Eval("TheaterName") %></div>
                            <div class="cinema-location"><%# Eval("Location") %></div>
                        </asp:LinkButton>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <!-- Showtime Selection (Right Side) -->
            <div class="showtime-section">
                <h3 class="section-title">Select Showtime</h3>
                <div class="showtime-grid">
                    <asp:Repeater ID="rptShowtimes" runat="server" OnItemCommand="rptShowtimes_ItemCommand">
                        <ItemTemplate>
                            <asp:LinkButton ID="btnShowtime" runat="server"
                                CssClass="showtime-item"
                                CommandName="SelectShowtime"
                                CommandArgument='<%# Eval("ShowtimeId") %>'>
                                <div class="showtime-time"><%# Eval("ShowTime") %></div>
                                <div class="showtime-price">RM <%# Eval("Price") %></div>
                            </asp:LinkButton>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>
    </div>
</div>
</asp:Content>

<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="BookingHistory.aspx.cs" Inherits="MovieTicketingSystem.BookingHistory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Booking History - Cinema Booking</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link href="/Styles/BookingHistory.css" rel="stylesheet" type="text/css" />
    <script type="text/javascript">
        // Simple overlay click handler that triggers server control
        function handleOverlayClick(event) {
            if (event.target.classList.contains('modal-overlay')) {
                document.getElementById('<%= btnOverlayClose.ClientID %>').click();
            }
        }
    </script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="page-header">
            <h1>Booking History</h1>
            <p>View and manage your movie bookings</p>
        </div>

        <div class="booking-filters">
            <div class="filter-group">
                <label for="statusFilter">Status:</label>
                <asp:DropDownList ID="ddlStatusFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlStatusFilter_SelectedIndexChanged">
                    <asp:ListItem Text="All Bookings" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Confirmed" Value="Confirmed"></asp:ListItem>
                    <asp:ListItem Text="Completed" Value="Completed"></asp:ListItem>
                    <asp:ListItem Text="Cancelled" Value="Cancelled"></asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="filter-group">
                <label for="sortFilter">Sort by:</label>
                <asp:DropDownList ID="ddlSortFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSortFilter_SelectedIndexChanged">
                    <asp:ListItem Text="Newest First" Value="DateDesc"></asp:ListItem>
                    <asp:ListItem Text="Oldest First" Value="DateAsc"></asp:ListItem>
                    <asp:ListItem Text="Show Date" Value="ShowDate"></asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <!-- Repeater for Booking History -->
        <asp:Repeater ID="rptBookingHistory" runat="server" OnItemCommand="rptBookingHistory_ItemCommand">
            <ItemTemplate>
                <div class="booking-card">
                    <div class="booking-header">
                        <div class="movie-info">
                            <img src='<%# Eval("MoviePosterUrl") %>' class="movie-poster" alt='<%# Eval("MovieTitle") %>' />
                            <div class="movie-details">
                                <h3 class="movie-title"><%# Eval("MovieTitle") %></h3>
                                <span class="cinema-name"><%# Eval("CinemaName") %></span>
                                <br />
                                <span class="show-datetime"><%# ((DateTime)Eval("ShowDate")).ToString("dddd, dd MMMM yyyy") %> - <%# Eval("ShowTime") %></span>
                            </div>
                        </div>
                        <div class="booking-status">
                            <span class='status-badge status-<%# Eval("Status").ToString().ToLower() %>'><%# Eval("Status") %></span>
                            <br />
                            <span class="booking-id">Booking ID: <%# Eval("BookingId") %></span>
                        </div>
                    </div>
                    <div class="booking-details">
                        <div class="seats-info">
                            <span class="info-label">Seats:</span>
                            <%# MovieTicketingSystem.BookingHistory.FormatSeats(Eval("Seats")) %>
                            <br />
                            <span class="total-price">Total: RM <%# ((decimal)Eval("TotalPrice")).ToString("F2") %></span>
                            <br />
                            <span class="booking-date">Booked on: <%# ((DateTime)Eval("BookingDate")).ToString("dd MMM yyyy, HH:mm") %></span>
                        </div>

                        <asp:Panel runat="server" CssClass="booking-actions" Visible='<%# (string)Eval("Status") == "Confirmed" && ((DateTime)Eval("ShowDate")) > DateTime.Now %>'>
                            <asp:LinkButton runat="server" CommandName="ViewTicket" CommandArgument='<%# Eval("BookingId") %>' CssClass="action-btn view-ticket">View Ticket</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="CancelBooking" CommandArgument='<%# Eval("BookingId") %>' CssClass="action-btn cancel-booking" OnClientClick="if(!confirm('Are you sure you want to cancel this booking?')) return false;">Cancel Booking</asp:LinkButton>
                        </asp:Panel>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <!-- Ticket Modal -->
    <div id="ticketModal" class="modal-overlay" runat="server" onclick="handleOverlayClick(event)">
        <div class="ticket-modal" onclick="event.stopPropagation()">
            <asp:Panel ID="pnlTicketDetails" runat="server" Visible="false">
                <!-- Rest of your ticket content remains the same -->
                <div class="ticket-container">
                    <div class="ticket-header">
                        <div class="ticket-title">🎬 CINEMA TICKET</div>
                        <div class="booking-id-display">
                            <asp:Label ID="lblTicketBookingId" runat="server" Text="BK001"></asp:Label>
                        </div>
                    </div>

                    <!-- Arrival Time Reminder -->
                    <div class="arrival-reminder">
                        <div class="reminder-icon">⏰</div>
                        <div class="reminder-text">
                            <asp:Label ID="lblArrivalTime" runat="server" Text="Please arrive 15 minutes before showtime."></asp:Label>
                        </div>
                    </div>

                    <div class="ticket-content">
                        <div class="ticket-details">
                            <!-- Movie Info -->
                            <div class="detail-group">
                                <div class="detail-label">Movie:</div>
                                <div class="movie-section">

                                    <div class="movie-title-large">
                                        <asp:Label ID="lblTicketMovieTitle" runat="server" Text="Movie Title"></asp:Label>
                                    </div>
                                </div>
                            </div>

                            <!-- Cinema & Hall -->
                            <div class="detail-group">
                                <div class="detail-label">Cinema:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblTicketCinema" runat="server" Text="Cinema Name"></asp:Label>
                                </div>
                            </div>

                            <div class="detail-group">
                                <div class="detail-label">Hall:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblTicketHall" runat="server" Text="Hall 1"></asp:Label>
                                </div>
                            </div>

                            <!-- Date & Time -->
                            <div class="detail-group">
                                <div class="detail-label">Date:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblTicketDate" runat="server" Text="Date"></asp:Label>
                                </div>
                            </div>

                            <div class="detail-group">
                                <div class="detail-label">Time:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblTicketTime" runat="server" Text="Time"></asp:Label>
                                </div>
                            </div>

                            <div class="detail-group">
                                <div class="detail-label">Duration:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblDur" runat="server" Text="Time"></asp:Label>
                                </div>
                            </div>

                            <!-- Seats -->
                            <div class="detail-group">
                                <div class="detail-label">Seats:</div>
                                <div class="seats-display">
                                    <asp:Label ID="lblTicketSeats" runat="server" Text="Seats"></asp:Label>
                                </div>
                            </div>

                            <!-- Ticket Type -->
                            <div class="detail-group">
                                <div class="detail-label">Type:</div>
                                <div class="detail-value">
                                    <asp:Label ID="lblTicketType" runat="server" Text="Ticket Type"></asp:Label>
                                </div>
                            </div>
                        </div>

                        <!-- QR Code Section -->
                        <div class="qr-section">
                            <div class="qr-code">
                                <asp:Image ID="imgTicketQR" runat="server" AlternateText="Ticket QR Code" />
                            </div>
                            <div class="qr-label">Scan at entrance</div>
                        </div>
                    </div>

                    <div class="ticket-footer">
                        <div class="total-amount">
                            Total:
                        <asp:Label ID="lblTicketTotal" runat="server" Text="RM 0.00"></asp:Label>
                        </div>

                        <!-- Instructions -->
                        <div class="ticket-instructions">
                            <div class="instruction-item">
                                <div class="instruction-number">1</div>
                                <div>Present this QR code at the cinema entrance</div>
                            </div>
                            <div class="instruction-item">
                                <div class="instruction-number">2</div>
                                <div>Have a valid ID ready for verification</div>
                            </div>
                            <div class="instruction-item">
                                <div class="instruction-number">3</div>
                                <div>Mobile phones must be silenced during the show</div>
                            </div>
                            <div class="instruction-item">
                                <div class="instruction-number">4</div>
                                <div>Outside food and drinks are not allowed</div>
                            </div>
                        </div>

                        <asp:Button ID="btnCloseTicket" runat="server" Text="Close Ticket"
                            CssClass="close-btn" OnClick="btnCloseTicket_Click" CausesValidation="false" />
                    </div>
                </div>
            </asp:Panel>
        </div>
    </div>
    <asp:Button ID="btnOverlayClose" runat="server" OnClick="btnCloseTicket_Click"
        Style="display: none;" CausesValidation="false" />
</asp:Content>

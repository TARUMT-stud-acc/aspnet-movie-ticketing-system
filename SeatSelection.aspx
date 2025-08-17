<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="SeatSelection.aspx.cs" Inherits="MovieTicketingSystem.SeatSelection" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Seat Selection</title>
<link href="/Styles/StyleSheet2.css" rel="stylesheet" type="text/css" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
    <!-- Header with Movie Info -->
    <div class="header">
        <div class="movie-info">
            <asp:Image ID="imgMoviePoster" runat="server" CssClass="movie-poster" />
            <div class="movie-details">
                <h2>
                    <asp:Label ID="lblMovieTitle" runat="server" /></h2>
                <div class="booking-info">
                    <div><span>Cinema:</span>
                        <asp:Label ID="lblCinemaName" runat="server" /></div>
                    <div><span>Date:</span>
                        <asp:Label ID="lblShowDate" runat="server" /></div>
                    <div><span>Time:</span>
                        <asp:Label ID="lblShowTime" runat="server" /></div>
                    <div><span>Base price per seat:</span> RM
                        <asp:Label ID="lblTicketPrice" runat="server" /></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Cinema Layout -->
    <div class="cinema-container">
        <div class="screen"></div>

        <!-- Seat Grid (10 rows x 8 seats = 80 seats) -->
        <div class="seat-grid">
            <asp:PlaceHolder ID="phSeatGrid" runat="server"></asp:PlaceHolder>
        </div>

        <!-- Legend -->
        <div class="legend">
            <div class="legend-item">
                <div class="legend-seat available" style="background-color: #2d2d2d; border: 2px solid var(--border-color);"></div>
                <span>Available</span>
            </div>
            <div class="legend-item">
                <div class="legend-seat occupied" style="background-color: #666; border: 2px solid #666;"></div>
                <span>Occupied</span>
            </div>
            <div class="legend-item">
                <div class="legend-seat selected" style="background-color: #dc3545; border: 2px solid var(--primary-gradient);"></div>
                <span>Selected</span>
            </div>
        </div>
    </div>

    <!-- Enhanced Pricing Section -->
    <div class="pricing-section">
        <div class="pricing-header">
            <h3>Ticket Pricing</h3>
        </div>
        
        <!-- Static Pricing Rates -->
        <div class="pricing-rates">
            <div class="rate-item">Adult: RM <asp:Label ID="lblAdultPrice" runat="server" /> per seat</div>
            <div class="rate-item">Child/Elderly/Disabled: RM <asp:Label ID="lblChildElderlyPrice" runat="server" /> per seat</div>
        </div>

        <!-- No seats selected message -->
        <div id="divNoSeatsMessage" runat="server" class="no-seats-message">
            <p>Select seats to see detailed pricing breakdown</p>
        </div>

        <!-- Static Pricing Breakdown (Initially Hidden) -->
        <div id="divPricingBreakdown" runat="server" class="pricing-breakdown" visible="false">
            
            <!-- Regular Seats Section -->
            <div id="divRegularSeats" runat="server" class="regular-seats-section">
                <!-- Adult Seats -->
                <div class="pricing-row">
                    <span class="pricing-label-text">Adult (RM <asp:Label ID="lblAdultPriceDisplay" runat="server" /> each):</span>
                    <asp:DropDownList ID="ddlAdultSeats" runat="server" CssClass="pricing-dropdown" AutoPostBack="true" OnSelectedIndexChanged="DdlPricing_SelectedIndexChanged" EnableViewState="true" ViewStateMode="Enabled">
                    </asp:DropDownList>
                    <span class="pricing-amount-text">RM <asp:Label ID="lblAdultTotal" runat="server" Text="0.00" /></span>
                </div>

                <!-- Child/Elderly/Disabled Seats -->
                <div class="pricing-row">
                    <span class="pricing-label-text">Child/Elderly/Disabled (RM <asp:Label ID="lblChildElderlyPriceDisplay" runat="server" /> each):</span>
                    <asp:DropDownList ID="ddlChildElderlySeats" runat="server" CssClass="pricing-dropdown" AutoPostBack="true" OnSelectedIndexChanged="DdlPricing_SelectedIndexChanged" EnableViewState="true" ViewStateMode="Enabled">
                    </asp:DropDownList>
                    <span class="pricing-amount-text">RM <asp:Label ID="lblChildElderlyTotal" runat="server" Text="0.00" /></span>
                </div>

                <!-- Validation Message for Regular Seats -->
                <div id="divRegularSeatValidation" runat="server" class="validation-message" visible="false">
                    Please allocate all regular seats to pricing categories.
                </div>
            </div>

            <!-- Subtotal -->
            <div class="subtotal-row">
                <span class="subtotal-label">Subtotal:</span>
                <span class="subtotal-amount">RM <asp:Label ID="lblSubtotal" runat="server" Text="0.00" /></span>
            </div>
        </div>

        <!-- Voucher Section -->
        <div class="voucher-section">
            <h4>Voucher Code</h4>
            <div class="voucher-input-row">
                <asp:TextBox ID="txtVoucherCode" runat="server" CssClass="voucher-textbox" Placeholder="Enter voucher code"></asp:TextBox>
                <asp:Button ID="btnApplyVoucher" runat="server" Text="Apply" CssClass="voucher-apply-btn" OnClick="BtnApplyVoucher_Click" UseSubmitBehavior="false" />
                <asp:Button ID="btnRemoveVoucher" runat="server" Text="Remove" CssClass="voucher-remove-btn" OnClick="BtnRemoveVoucher_Click" UseSubmitBehavior="false" Visible="false" />
            </div>
            <asp:Label ID="lblVoucherMessage" runat="server" CssClass="voucher-message" Visible="false"></asp:Label>
        </div>
        
        <!-- Discount Row (Initially Hidden) -->
        <div id="divDiscountRow" runat="server" class="discount-row" visible="false">
            <span class="discount-label">Discount (<asp:Label ID="lblDiscountCode" runat="server" />):</span>
            <span class="discount-amount">-RM <asp:Label ID="lblDiscountAmount" runat="server" Text="0.00" /></span>
        </div>

        <!-- Final Total -->
        <div id="divFinalTotal" runat="server" class="total-row" visible="false">
            <span class="total-label">Total:</span>
            <span class="total-amount">RM <asp:Label ID="lblFinalTotal" runat="server" Text="0.00" /></span>
        </div>
    </div>

    <!-- Selection Summary -->
    <div class="selection-summary">
        <div class="summary-content">
            <div class="selected-seats">
                <h3>Selected Seats</h3>
                <div class="seat-list">
                    <asp:Label ID="lblSelectedSeats" runat="server" Text="No seats selected" />
                </div>
            </div>
            <div class="price-section">
                <div class="total-price">
                    <asp:Label ID="lblTotalPrice" runat="server" Text="RM 0.00" />
                </div>
                <asp:Button ID="btnContinue" runat="server" Text="Continue to Payment"
                    CssClass="continue-btn" OnClick="btnContinue_Click" Enabled="false" />
            </div>
        </div>
    </div>
</div>
</asp:Content>

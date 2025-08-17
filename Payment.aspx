<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Payment.aspx.cs" Inherits="MovieTicketingSystem.Payment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Payment - Cinema Booking</title>
    <link href="/Styles/Payment.css" rel="stylesheet" type="text/css" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div id="divMainContent" runat="server" class="container">
    <div class="header">
        <h1 style="color: var(--text-color);">Complete Your Payment</h1>
        <div class="countdown" style="color: var(--primary-red);">
            Time Remaining:
            <asp:Label ID="lblCountdown" runat="server" Text="05:00" style="color: var(--primary-red);"></asp:Label>
        </div>
        <asp:Button ID="btnTimeoutHidden" runat="server"
    OnClick="BtnTimeoutHidden_Click"
    Style="display: none;"
    CausesValidation="false" />
    </div>

    <div class="content">
        <!-- Booking Details Section -->
        <div class="booking-details">
            <div class="section-title" style="color: var(--text-color);">Booking Summary</div>

            <!-- Booking ID - First item -->
            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Booking ID:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblBookingId" runat="server" Text="BK20250806001" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Movie:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblMovieTitle" runat="server" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Cinema:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblCinemaName" runat="server" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Date:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblShowDate" runat="server" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Time:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblShowTime" runat="server" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <div class="detail-row">
                <span style="color: var(--text-color);"><strong>Seats:</strong></span>
                <span style="color: var(--text-color);">
                    <asp:Label ID="lblSelectedSeats" runat="server" style="color: var(--text-color);"></asp:Label></span>
            </div>

            <!-- Cancel Booking Button -->
            <div class="cancel-booking-section" style="margin-top: 15px; padding-top: 15px; border-top: 1px solid var(--border-color);">
                <asp:Button ID="btnCancelBooking" runat="server" Text="Cancel Booking"
                    CssClass="btn btn-cancel" OnClick="BtnCancelBooking_Click"
                    CausesValidation="false"
                    Style="background-color: transparent; color: var(--text-color); border: 2px solid var(--primary-red); padding: 8px 16px; border-radius: var(--border-radius); cursor: pointer; font-size: 14px;" />
            </div>

            <div style="margin-top: 20px;">
                <div class="section-title" style="color: var(--text-color);">Pricing Breakdown</div>

                <div id="divAdultTickets" runat="server" visible="false" class="ticket-row">
                    <div class="ticket-info">
                        <div class="ticket-type" style="color: var(--text-color);">Adult Tickets</div>
                        <div class="ticket-price" style="color: var(--text-color);">
                            <asp:Label ID="lblAdultQuantity" runat="server" style="color: var(--text-color);"></asp:Label>
                            × RM
                            <asp:Label ID="lblAdultPrice" runat="server" style="color: var(--text-color);"></asp:Label></div>
                    </div>
                    <div class="ticket-total" style="color: var(--text-color);">RM
                        <asp:Label ID="lblAdultTotal" runat="server" style="color: var(--text-color);"></asp:Label></div>
                </div>

                <div id="divChildElderlyTickets" runat="server" visible="false" class="ticket-row">
                    <div class="ticket-info">
                        <div class="ticket-type" style="color: var(--text-color);">Child/Elderly/Disabled Tickets</div>
                        <div class="ticket-price" style="color: var(--text-color);">
                            <asp:Label ID="lblChildElderlyQuantity" runat="server" style="color: var(--text-color);"></asp:Label>
                            × RM
                            <asp:Label ID="lblChildElderlyPrice" runat="server" style="color: var(--text-color);"></asp:Label></div>
                    </div>
                    <div class="ticket-total" style="color: var(--text-color);">RM
                        <asp:Label ID="lblChildElderlyTotal" runat="server" style="color: var(--text-color);"></asp:Label></div>
                </div>

                <div class="detail-row">
                    <span style="color: var(--text-color);"><strong>Subtotal:</strong></span>
                    <span style="color: var(--text-color);"><strong>RM
                        <asp:Label ID="lblSubtotal" runat="server" style="color: var(--text-color);"></asp:Label></strong></span>
                </div>

                <div id="divDiscount" runat="server" visible="false" class="detail-row" style="color: #28a745;">
                    <span style="color: var(--text-color);">Discount (<asp:Label ID="lblVoucherCode" runat="server" style="color: var(--text-color);"></asp:Label>):</span>
                    <span style="color: var(--text-color);">-RM
                        <asp:Label ID="lblDiscountAmount" runat="server" style="color: var(--text-color);"></asp:Label></span>
                </div>

                <div class="detail-row total">
                    <span style="color: var(--primary-red);">Total Amount:</span>
                    <span style="color: var(--primary-red);">RM
                        <asp:Label ID="lblFinalTotal" runat="server" style="color: var(--primary-red);"></asp:Label></span>
                </div>
            </div>
        </div>

        <!-- Payment Section -->
        <div class="payment-section">
            <div class="section-title" style="color: var(--text-color);">Select Payment Method</div>

            <div class="payment-methods">
                <asp:LinkButton ID="lnkEWallet" runat="server" CssClass="payment-option"
                    CommandArgument="ewallet" OnClick="PaymentMethod_Click" CausesValidation="false" style="color: var(--text-color);">
                    <span class="payment-icon">📱</span>
                    E-Wallet (Touch 'n Go, GrabPay, etc.)
                </asp:LinkButton>

                <asp:LinkButton ID="lnkOnlineBanking" runat="server" CssClass="payment-option"
                    CommandArgument="banking" OnClick="PaymentMethod_Click" CausesValidation="false" style="color: var(--text-color);">
                    <span class="payment-icon">🏦</span>
                    Online Banking (Maybank, CIMB, etc.)
                </asp:LinkButton>

                <asp:LinkButton ID="lnkCreditCard" runat="server" CssClass="payment-option"
                    CommandArgument="card" OnClick="PaymentMethod_Click" CausesValidation="false" style="color: var(--text-color);">
                    <span class="payment-icon">💳</span>
                    Credit/Debit Card
                </asp:LinkButton>
            </div>

            <!-- E-Wallet QR Code Section -->
            <div id="divEWalletQR" runat="server" visible="false" class="ewallet-qr">
                <div class="section-title" style="color: var(--text-color);">E-Wallet Payment</div>

                <div class="qr-code-container">
                    <asp:Image ID="imgQRCode" runat="server" AlternateText="QR Code for Payment" />
                </div>

                <div class="qr-instructions" style="color: var(--text-color);">
                    <asp:Label ID="lblQRInstructions" runat="server" Text="Scan this QR code with your e-wallet app" style="color: var(--text-color);"></asp:Label>
                </div>

                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">1</span>
                    Open your e-wallet app (Touch 'n Go eWallet, GrabPay, Boost, etc.)
                </div>
                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">2</span>
                    Scan the QR code above
                </div>
                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">3</span>
                    Confirm the payment amount and complete the transaction
                </div>
                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">4</span>
                    Click "Submit Payment" below after successful payment
                </div>
            </div>

            <!-- Bank Selection Section -->
            <div id="divBankSelection" runat="server" visible="false" class="bank-selection">
                <div class="section-title" style="color: var(--text-color);">Select Your Bank</div>

                <div class="bank-options">
                    <asp:RadioButtonList ID="rblBankOptions" runat="server" RepeatDirection="Vertical" RepeatLayout="UnorderedList">
                    </asp:RadioButtonList>
                </div>

                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">1</span>
                    Select your bank from the options above
                </div>
                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">2</span>
                    Click "Submit Payment" to proceed to your bank's login page
                </div>
                <div class="payment-step" style="color: var(--text-color);">
                    <span class="step-number">3</span>
                    Complete the payment through your bank's secure portal
                </div>
            </div>

            <!-- Card Details Section -->
            <div id="divCardDetails" runat="server" visible="false" class="card-details">
                <div class="section-title" style="color: var(--text-color);">Card Details</div>

                <div class="form-group">
                    <label for="txtCardNumber" style="color: var(--text-color);">Card Number</label>
                    <asp:TextBox ID="txtCardNumber" runat="server" CssClass="form-control"
                        placeholder="1234567890123456" MaxLength="16" style="color: var(--text-color);"></asp:TextBox>
                    <!-- Card Number Validation -->
                    <asp:RequiredFieldValidator ID="rfvCardNumber" runat="server"
                        ControlToValidate="txtCardNumber"
                        ErrorMessage="Card number is required."
                        CssClass="error-message"
                        Display="Dynamic"
                        ValidationGroup="CardValidation" />
                    <asp:RegularExpressionValidator ID="revCardNumber" runat="server"
                        ControlToValidate="txtCardNumber"
                        ValidationExpression="^\d{16}$"
                        ErrorMessage="Please enter a valid 16-digit card number."
                        CssClass="error-message"
                        Display="Dynamic"
                        ValidationGroup="CardValidation" />
                </div>

                <div class="form-group">
                    <label for="txtCardHolderName" style="color: var(--text-color);">Cardholder Name</label>
                    <asp:TextBox ID="txtCardHolderName" runat="server" CssClass="form-control"
                        placeholder="John Doe" style="color: var(--text-color);"></asp:TextBox>
                    <!-- Cardholder Name Validation -->
                    <asp:RequiredFieldValidator ID="rfvCardHolderName" runat="server"
                        ControlToValidate="txtCardHolderName"
                        ErrorMessage="Cardholder name is required."
                        CssClass="error-message"
                        Display="Dynamic"
                        ValidationGroup="CardValidation" />
                    <asp:RegularExpressionValidator ID="revCardHolderName" runat="server"
                        ControlToValidate="txtCardHolderName"
                        ValidationExpression="^[a-zA-Z\s]+$"
                        ErrorMessage="Please enter a valid name (letters and spaces only)."
                        CssClass="error-message"
                        Display="Dynamic"
                        ValidationGroup="CardValidation" />
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="txtExpiryDate" style="color: var(--text-color);">Expiry Date</label>
                        <asp:TextBox ID="txtExpiryDate" runat="server" CssClass="form-control"
                            placeholder="MM/YY" MaxLength="5" style="color: var(--text-color);"></asp:TextBox>
                        <!-- Expiry Date Validation -->
                        <asp:RequiredFieldValidator ID="rfvExpiryDate" runat="server"
                            ControlToValidate="txtExpiryDate"
                            ErrorMessage="Expiry date is required."
                            CssClass="error-message"
                            Display="Dynamic"
                            ValidationGroup="CardValidation" />
                        <asp:RegularExpressionValidator ID="revExpiryDate" runat="server"
                            ControlToValidate="txtExpiryDate"
                            ValidationExpression="^(0[1-9]|1[0-2])\/\d{2}$"
                            ErrorMessage="Please enter expiry date in MM/YY format."
                            CssClass="error-message"
                            Display="Dynamic"
                            ValidationGroup="CardValidation" />
                        <asp:CustomValidator ID="cvExpiryDate" runat="server"
                            ControlToValidate="txtExpiryDate"
                            ErrorMessage="Card has expired."
                            CssClass="error-message"
                            Display="Dynamic"
                            ValidationGroup="CardValidation"
                            OnServerValidate="cvExpiryDate_ServerValidate" />
                    </div>

                    <div class="form-group">
                        <label for="txtCVV" style="color: var(--text-color);">CVV</label>
                        <asp:TextBox ID="txtCVV" runat="server" CssClass="form-control"
                            placeholder="123" MaxLength="3" TextMode="Password" style="color: var(--text-color);"></asp:TextBox>
                        <!-- CVV Validation -->
                        <asp:RequiredFieldValidator ID="rfvCVV" runat="server"
                            ControlToValidate="txtCVV"
                            ErrorMessage="CVV is required."
                            CssClass="error-message"
                            Display="Dynamic"
                            ValidationGroup="CardValidation" />
                        <asp:RegularExpressionValidator ID="revCVV" runat="server"
                            ControlToValidate="txtCVV"
                            ValidationExpression="^\d{3}$"
                            ErrorMessage="Please enter a valid 3-digit CVV."
                            CssClass="error-message"
                            Display="Dynamic"
                            ValidationGroup="CardValidation" />
                    </div>
                </div>
            </div>

            <!-- Error Message -->
            <asp:Label ID="lblPaymentError" runat="server" CssClass="error-message"
                Visible="false" style="color: var(--text-color);"></asp:Label>

            <!-- Validation Summary -->
            <asp:ValidationSummary ID="vsCardValidation" runat="server"
                ValidationGroup="CardValidation"
                CssClass="error-message"
                HeaderText="Please correct the following errors:"
                DisplayMode="BulletList"
                ShowSummary="true" />

            <!-- Proceed Button -->
            <asp:Button ID="btnProceedPayment" runat="server" Text="Submit Payment"
                CssClass="btn btn-primary" OnClick="BtnProceedPayment_Click"
                Visible="false" Style="width: 100%; margin-top: 20px; color: var(--text-color);"
                ValidationGroup="CardValidation" />
        </div>
    </div>
</div>

<!-- Payment Result Modal (Server-controlled visibility) -->
<div id="divPaymentModal" runat="server" visible="false" class="modal-overlay">
    <div class="modal-container">
        <!-- Success Modal Content -->
        <div id="divSuccessModal" runat="server" visible="false">
            <div class="modal-icon success-icon"></div>
            <div class="modal-title" style="color: var(--text-color);">
                <asp:Label ID="lblSuccessTitle" runat="server" style="color: var(--text-color);"></asp:Label></div>
            <div class="modal-message">
                <p style="color: var(--text-color);"><strong>Booking ID:</strong>
                    <asp:Label ID="lblSuccessBookingId" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);"><strong>Payment Method:</strong>
                    <asp:Label ID="lblSuccessPaymentMethod" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);"><strong>Amount Paid:</strong>
                    <asp:Label ID="lblSuccessAmount" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);">
                    <asp:Label ID="lblSuccessMessage" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);"><em>
                    <asp:Label ID="lblSuccessNote" runat="server" style="color: var(--text-color);"></asp:Label></em></p>
            </div>
        </div>

        <!-- Failed Modal Content -->
        <div id="divFailedModal" runat="server" visible="false">
            <div class="modal-icon error-icon"></div>
            <div class="modal-title" style="color: var(--text-color);">
                <asp:Label ID="lblFailedTitle" runat="server" style="color: var(--text-color);"></asp:Label></div>
            <div class="modal-message">
                <p style="color: var(--text-color);">
                    <asp:Label ID="lblFailedMessage" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);"><strong>Booking ID:</strong>
                    <asp:Label ID="lblFailedBookingId" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);"><strong>Payment Method:</strong>
                    <asp:Label ID="lblFailedPaymentMethod" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);">
                    <asp:Label ID="lblFailedNote" runat="server" style="color: var(--text-color);"></asp:Label></p>
            </div>
        </div>

        <!-- Timeout Modal Content -->
        <div id="divTimeoutModal" runat="server" visible="false">
            <div class="modal-icon warning-icon"></div>
            <div class="modal-title" style="color: var(--text-color);">
                <asp:Label ID="lblTimeoutTitle" runat="server" style="color: var(--text-color);"></asp:Label></div>
            <div class="modal-message">
                <p style="color: var(--text-color);">
                    <asp:Label ID="lblTimeoutMessage" runat="server" style="color: var(--text-color);"></asp:Label></p>
                <p style="color: var(--text-color);">
                    <asp:Label ID="lblTimeoutNote" runat="server" style="color: var(--text-color);"></asp:Label></p>
            </div>
        </div>

        <!-- Modal Action Button -->
        <asp:Button ID="btnModalAction" runat="server" CssClass="modal-button"
            Text="OK" CausesValidation="false" OnClick="BtnModalAction_Click" style="color: var(--text-color);" />
    </div>
</div>
</asp:Content>
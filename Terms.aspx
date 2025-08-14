<%@ Page Title="Terms of Service" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Terms.aspx.cs" Inherits="MovieTicketingSystem.Terms" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Terms of Service - CinemaHub</title>
    <link href='<%= ResolveUrl("~/Styles/Terms.css") %>?v=1.0' rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card">
            <div class="card-header">
                <h1 class="card-title">Terms of Service</h1>
                <p class="text-secondary">Last updated: January 2025</p>
            </div>
            
            <div class="card-content">
                <section class="mb-4">
                    <h2 class="text-primary">1. Acceptance of Terms</h2>
                    <p>By accessing and using CinemaHub's movie ticketing system, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">2. Description of Service</h2>
                    <p>CinemaHub provides an online platform for booking movie tickets, managing user accounts, and accessing movie-related information. Our services include:</p>
                    <ul>
                        <li>Online movie ticket booking and reservation</li>
                        <li>User account management and profile creation</li>
                        <li>Movie information and showtime listings</li>
                        <li>Payment processing for ticket purchases</li>
                        <li>Customer support and assistance</li>
                        <li>Community forum and discussion features</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">3. User Accounts</h2>
                    <p>To access certain features of our service, you must create an account. You agree to:</p>
                    <ul>
                        <li>Provide accurate, current, and complete information during registration</li>
                        <li>Maintain and update your account information</li>
                        <li>Keep your password secure and confidential</li>
                        <li>Accept responsibility for all activities under your account</li>
                        <li>Notify us immediately of any unauthorized use of your account</li>
                        <li>Be at least 13 years old to create an account</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">4. Booking and Payment Terms</h2>
                    <p>When booking tickets through CinemaHub:</p>
                    <ul>
                        <li><strong>Booking Confirmation:</strong> Bookings are confirmed upon successful payment processing</li>
                        <li><strong>Payment Methods:</strong> We accept major credit cards, debit cards, and digital payment methods</li>
                        <li><strong>Pricing:</strong> All prices are displayed in local currency and include applicable taxes and fees</li>
                        <li><strong>Refunds:</strong> Refund policies are subject to individual theater policies and may vary</li>
                        <li><strong>Cancellations:</strong> Cancellation policies are determined by the specific theater and movie</li>
                        <li><strong>Service Fees:</strong> A nominal service fee may apply to online bookings</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">5. User Conduct</h2>
                    <p>You agree not to use the service to:</p>
                    <ul>
                        <li>Violate any applicable laws or regulations</li>
                        <li>Infringe upon the rights of others</li>
                        <li>Transmit harmful, offensive, or inappropriate content</li>
                        <li>Attempt to gain unauthorized access to our systems</li>
                        <li>Interfere with the proper functioning of the service</li>
                        <li>Use automated systems to access the service</li>
                        <li>Engage in fraudulent activities or ticket scalping</li>
                        <li>Harass, abuse, or harm other users</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">6. Intellectual Property</h2>
                    <p>The CinemaHub service and its original content, features, and functionality are owned by CinemaHub and are protected by international copyright, trademark, patent, trade secret, and other intellectual property laws.</p>
                    <p>You may not:</p>
                    <ul>
                        <li>Copy, modify, or distribute our content without permission</li>
                        <li>Use our trademarks or logos without authorization</li>
                        <li>Reverse engineer or attempt to extract source code</li>
                        <li>Remove or alter any copyright or proprietary notices</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">7. Privacy and Data Protection</h2>
                    <p>Your privacy is important to us. Our collection and use of personal information is governed by our Privacy Policy, which is incorporated into these Terms of Service by reference.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">8. Disclaimers and Limitations</h2>
                    <p><strong>Service Availability:</strong> We strive to maintain high availability but do not guarantee uninterrupted access to our services.</p>
                    <p><strong>Movie Information:</strong> While we endeavor to provide accurate movie information, we cannot guarantee the accuracy of showtimes, ratings, or other details.</p>
                    <p><strong>Third-Party Content:</strong> We are not responsible for content provided by third parties, including theaters and movie studios.</p>
                    <p><strong>Limitation of Liability:</strong> In no event shall CinemaHub be liable for any indirect, incidental, special, or consequential damages.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">9. Indemnification</h2>
                    <p>You agree to indemnify and hold harmless CinemaHub, its officers, directors, employees, and agents from any claims, damages, or expenses arising from your use of the service or violation of these terms.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">10. Termination</h2>
                    <p>We may terminate or suspend your account and access to our services at any time, with or without cause, with or without notice. Upon termination:</p>
                    <ul>
                        <li>Your right to use the service will cease immediately</li>
                        <li>We may delete your account and associated data</li>
                        <li>Any outstanding bookings will be handled according to theater policies</li>
                        <li>Provisions of these terms that should survive termination will remain in effect</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">11. Governing Law</h2>
                    <p>These Terms of Service shall be governed by and construed in accordance with the laws of the jurisdiction in which CinemaHub operates, without regard to its conflict of law provisions.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">12. Changes to Terms</h2>
                    <p>We reserve the right to modify these terms at any time. We will notify users of significant changes by posting the updated terms on our website. Your continued use of the service after such changes constitutes acceptance of the new terms.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">13. Contact Information</h2>
                    <p>If you have any questions about these Terms of Service, please contact us:</p>
                    <div class="contact-details">
                        <p><strong>Email:</strong> legal@cinemahub.com</p>
                        <p><strong>Phone:</strong> +1 (555) 123-4567</p>
                        <p><strong>Address:</strong> 123 Cinema Street, Movie City, MC 12345</p>
                    </div>
                </section>
            </div>
        </div>
    </div>
</asp:Content>
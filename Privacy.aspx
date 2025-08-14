<%@ Page Title="Privacy Policy" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="Privacy.aspx.cs" Inherits="MovieTicketingSystem.Privacy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Privacy Policy - CinemaHub</title>
    <link href='<%= ResolveUrl("~/Styles/Privacy.css") %>?v=1.0' rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card">
            <div class="card-header">
                <h1 class="card-title">Privacy Policy</h1>
                <p class="text-secondary">Last updated: January 2025</p>
            </div>
            
            <div class="card-content">
                <section class="mb-4">
                    <h2 class="text-primary">1. Information We Collect</h2>
                    <p>At CinemaHub, we collect information to provide better services to our users. The types of information we collect include:</p>
                    
                    <h3>Personal Information</h3>
                    <ul>
                        <li>Name and contact information (email address, phone number)</li>
                        <li>Billing and payment information</li>
                        <li>Account credentials and preferences</li>
                        <li>Booking history and movie preferences</li>
                    </ul>
                    
                    <h3>Technical Information</h3>
                    <ul>
                        <li>Device information and IP addresses</li>
                        <li>Browser type and version</li>
                        <li>Usage data and analytics</li>
                        <li>Cookies and similar technologies</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">2. How We Use Your Information</h2>
                    <p>We use the collected information for the following purposes:</p>
                    <ul>
                        <li>Process and manage your movie ticket bookings</li>
                        <li>Send booking confirmations and updates</li>
                        <li>Provide customer support and respond to inquiries</li>
                        <li>Improve our services and user experience</li>
                        <li>Send promotional offers and newsletters (with your consent)</li>
                        <li>Ensure security and prevent fraud</li>
                        <li>Comply with legal obligations</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">3. Information Sharing</h2>
                    <p>We do not sell, trade, or rent your personal information to third parties. We may share your information in the following circumstances:</p>
                    <ul>
                        <li><strong>Service Providers:</strong> With trusted third-party service providers who assist us in operating our website and providing services</li>
                        <li><strong>Legal Requirements:</strong> When required by law or to protect our rights and safety</li>
                        <li><strong>Business Transfers:</strong> In connection with a merger, acquisition, or sale of assets</li>
                        <li><strong>Consent:</strong> With your explicit consent for specific purposes</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">4. Data Security</h2>
                    <p>We implement appropriate security measures to protect your personal information:</p>
                    <ul>
                        <li>Encryption of sensitive data during transmission</li>
                        <li>Secure storage of personal information</li>
                        <li>Regular security assessments and updates</li>
                        <li>Access controls and authentication measures</li>
                        <li>Employee training on data protection</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">5. Your Rights</h2>
                    <p>You have the following rights regarding your personal information:</p>
                    <ul>
                        <li><strong>Access:</strong> Request access to your personal information</li>
                        <li><strong>Correction:</strong> Request correction of inaccurate information</li>
                        <li><strong>Deletion:</strong> Request deletion of your personal information</li>
                        <li><strong>Portability:</strong> Request a copy of your data in a portable format</li>
                        <li><strong>Opt-out:</strong> Unsubscribe from marketing communications</li>
                        <li><strong>Complaint:</strong> Lodge a complaint with relevant authorities</li>
                    </ul>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">6. Cookies and Tracking</h2>
                    <p>We use cookies and similar technologies to enhance your browsing experience:</p>
                    <ul>
                        <li><strong>Essential Cookies:</strong> Required for basic website functionality</li>
                        <li><strong>Analytics Cookies:</strong> Help us understand how users interact with our website</li>
                        <li><strong>Marketing Cookies:</strong> Used for targeted advertising (with consent)</li>
                        <li><strong>Preference Cookies:</strong> Remember your settings and preferences</li>
                    </ul>
                    <p>You can control cookie settings through your browser preferences.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">7. Children's Privacy</h2>
                    <p>Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13. If you believe we have collected information from a child under 13, please contact us immediately.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">8. International Data Transfers</h2>
                    <p>Your information may be transferred to and processed in countries other than your own. We ensure appropriate safeguards are in place to protect your information in accordance with this Privacy Policy.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">9. Changes to This Policy</h2>
                    <p>We may update this Privacy Policy from time to time. We will notify you of any material changes by posting the new policy on this page and updating the "Last updated" date. Your continued use of our services after such changes constitutes acceptance of the updated policy.</p>
                </section>

                <section class="mb-4">
                    <h2 class="text-primary">10. Contact Us</h2>
                    <p>If you have any questions about this Privacy Policy or our data practices, please contact us:</p>
                    <div class="contact-details">
                        <p><strong>Email:</strong> privacy@cinemahub.com</p>
                        <p><strong>Phone:</strong> +1 (555) 123-4567</p>
                        <p><strong>Address:</strong> 123 Cinema Street, Movie City, MC 12345</p>
                    </div>
                </section>
            </div>
        </div>
    </div>
</asp:Content>
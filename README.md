# CinemaHub - Movie Ticketing System

A comprehensive ASP.NET Web Forms (.NET Framework) movie ticketing system with user interface.

## 🏗️ Solution Structure

```
MovieTicketingSystem/
├── MasterPages/                    # Master page templates
│   ├── UserMaster.Master          # Customer interface master page
│   ├── UserMaster.Master.cs       # User master page code-behind
│   ├── UserMaster.Master.designer.cs
│   ├── BasicHeaderFooter.Master   # Basic template (legacy)
│   ├── BasicHeaderFooter.Master.cs
│   └── BasicHeaderFooter.Master.designer.cs
├── Styles/                        # CSS stylesheets
│   ├── UserMaster.css            # User interface styling
│   └── master.css                # Legacy styles
├── Images/                        # Image assets
├── Scripts/                       # JavaScript files
├── Properties/                    # Assembly information
├── Web.config                     # Web application configuration
├── packages.config               # NuGet packages
└── *.aspx files                  # Web forms
```

## 🎨 Master Page Overview

### UserMaster.Master - Customer Interface
**Features:**
- **Black background** with **Barlow font** family
- Responsive navigation header with cinema branding
- Navigation sections:
  - Home, Movies, My Bookings, Forum
  - Account dropdown (Profile, Booking History, Change Password, Delete Account, Logout)
- Authentication section (Login/Register for guests, Welcome message for logged-in users)
- Comprehensive footer with quick links and social media

**Key Navigation Features:**
- ✅ User Registration & Login support
- ✅ Movie browsing and search access
- ✅ Booking management
- ✅ Forum/Discussion posts
- ✅ Profile management
- ✅ Account deletion option

## 🚀 Getting Started

### Using UserMaster.Master for Your Pages

Create a new web form and set the master page reference:

```aspx
<%@ Page Title="Movies" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" 
    AutoEventWireup="true" CodeBehind="Movies.aspx.cs" Inherits="MovieTicketingSystem.Movies" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <!-- Additional CSS or meta tags for this specific page -->
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Your page content goes here -->
    <div class="container">
        <h1>Now Showing</h1>
        <!-- Movie listings, search forms, etc. -->
    </div>
</asp:Content>
```

### Session Management

The master page supports session-based authentication:

**For Users:**
```csharp
// Setting user session (in login page)
Session["UserID"] = userID;
Session["UserName"] = userName;
Session["UserEmail"] = userEmail;

// Check if user is authenticated
UserMaster master = (UserMaster)Page.Master;
if (master.IsUserAuthenticated)
{
    // User is logged in
    int? currentUserID = master.CurrentUserID;
    string currentUserName = master.CurrentUserName;
}
```

## 🎯 Key Features Implemented

### User Interface Features:
- ✅ Responsive design with black background
- ✅ Barlow font family throughout
- ✅ Modern hover effects and animations
- ✅ Mobile-responsive navigation
- ✅ Authentication state management
- ✅ Profile and booking access
- ✅ Forum integration ready

### Code-Behind Functionality:
- ✅ Session management
- ✅ Authentication checks
- ✅ Dynamic page titles
- ✅ User state tracking
- ✅ Logout functionality
- ✅ Error handling
- ✅ Security validation

## 📱 Responsive Design

Both master pages are fully responsive and work on:
- 📱 Mobile devices (phones)
- 📱 Tablets
- 💻 Desktop computers
- 🖥️ Large monitors

## 🎨 Styling

The project uses:
- **Font Family**: Barlow (Google Fonts)
- **Primary Color**: Black (#000000)
- **Accent Color**: Red (#ff6b6b)
- **Text Color**: White (#ffffff)
- **Modern CSS**: Flexbox, Grid, Animations

## 🔧 Technical Requirements

- ASP.NET Web Forms (.NET Framework 4.7.2+)
- Visual Studio 2019+ or Visual Studio Code
- IIS Express for development
- Modern web browser with CSS3 support

## 📂 File Organization

The solution is organized for maintainability:
- **MasterPages/**: All master page templates and code-behind files
- **Styles/**: CSS stylesheets with organized naming
- **Images/**: Image assets and media files
- **Scripts/**: JavaScript files and libraries
- **Properties/**: Assembly information and project metadata

## 🚀 Next Steps

1. Create your web forms using the appropriate master page
2. Implement your business logic in code-behind files
3. Add database connectivity for user management
4. Implement the movie booking system
5. Create the forum functionality
6. Add payment integration
7. Set up user authentication and authorization

---

**Created with ❤️ for CinemaHub Movie Ticketing System**
# CinemaHub Forum System

A comprehensive forum system for the CinemaHub Movie Ticketing System that allows users to discuss movies, share experiences, and engage with the community.

## 🎯 Features Implemented

### ✅ Movie Discussion Posts
- **Create Posts**: Users can create new discussion posts with titles, content, and optional images
- **Rich Content**: Support for text content and image attachments
- **User Attribution**: Each post shows the author's name and avatar
- **Timestamp Display**: Posts show when they were created with relative time formatting

### ✅ Engagement through Likes and Comments
- **Post Likes**: Users can like/unlike posts with visual feedback
- **Comment System**: Users can add comments to posts
- **Comment Actions**: Agree/disagree functionality for comments
- **Reply System**: Framework for replying to comments (extensible)
- **Real-time Counts**: Display like and comment counts on each post

### ✅ User Post Modification
- **Edit Posts**: Users can edit their own posts through a dedicated edit page
- **Image Management**: Update or remove images from posts
- **Hashtag Updates**: Modify hashtags associated with posts
- **Permission Control**: Only post authors can edit their posts

### ✅ Post Removal Option
- **Delete Posts**: Users can delete their own posts
- **Confirmation Dialog**: JavaScript confirmation before deletion
- **Cascade Cleanup**: Related data (comments, likes, hashtags) are automatically removed
- **Security**: Only post authors can delete their posts

### ✅ Content Tagging with Hashtags
- **Hashtag System**: Users can add hashtags to categorize their posts
- **Popular Topics**: Sidebar displays hashtags sorted by usage frequency
- **Filtering**: Click hashtags to filter posts by topic
- **Auto-completion**: Smart hashtag processing and storage

### ✅ Forum Search Functionality
- **Search Bar**: Prominent search bar at the top of the forum
- **Keyword Search**: Search through post titles and content
- **Real-time Results**: Search results update as you type
- **Multiple Terms**: Support for searching multiple keywords

## 🏗️ Technical Architecture

### Database Schema
```
Users (UserID, UserName, Email, Password, CreatedDate, IsActive)
Posts (PostID, Title, Content, ImagePath, AuthorID, CreatedDate, UpdatedDate, IsActive)
Hashtags (HashtagID, Hashtag, CreatedDate)
PostHashtags (PostHashtagID, PostID, HashtagID)
Comments (CommentID, PostID, AuthorID, Content, ParentCommentID, CreatedDate, IsActive)
PostLikes (LikeID, PostID, UserID, CreatedDate)
CommentLikes (CommentLikeID, CommentID, UserID, LikeType, CreatedDate)
```

### Key Features
- **Responsive Design**: Works on desktop, tablet, and mobile devices
- **AJAX Updates**: Smooth user experience with partial page updates
- **Security**: SQL injection prevention and user permission validation
- **Performance**: Optimized database queries with proper indexing
- **File Upload**: Secure image upload with validation

## 🚀 Getting Started

### 1. Database Setup
Run the `ForumDatabase.sql` script to create the necessary database tables:

```sql
-- Execute the SQL script in your database
-- This will create all tables and insert sample data
```

### 2. File Structure
```
Forum.aspx              # Main forum page
Forum.aspx.cs           # Forum page logic
Forum.aspx.designer.cs  # Designer file
EditPost.aspx           # Post editing page
EditPost.aspx.cs        # Edit page logic
EditPost.aspx.designer.cs # Edit page designer
ForumDatabase.sql       # Database schema
Uploads/Forum/          # Image upload directory
```

### 3. Configuration
Update the connection string in the code-behind files to match your database:

```csharp
private string connectionString = "Data Source=(LocalDB)\\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\\CinemaHub.mdf;Integrated Security=True";
```

## 📱 User Interface

### Forum Layout
- **Sidebar**: Popular hashtags with post counts
- **Main Content**: Search bar, new post form, and post listings
- **Responsive Grid**: Adapts to different screen sizes

### Post Display
- **Author Info**: Avatar with user initials and name
- **Content**: Title, text, and optional image
- **Hashtags**: Clickable tags for filtering
- **Actions**: Like, comment, edit, and delete buttons
- **Stats**: Like and comment counts

### Interactive Elements
- **Like Buttons**: Toggle between liked/unliked states
- **Comment Sections**: Expandable comment areas
- **Edit/Delete**: Context-sensitive action buttons
- **Search**: Real-time filtering of posts

## 🔧 Customization

### Styling
The forum uses CSS classes that can be customized:
- `.forum-container`: Main layout container
- `.post-item`: Individual post styling
- `.hashtag-link`: Hashtag button styling
- `.comment-item`: Comment styling

### Functionality
Key methods that can be extended:
- `ProcessHashtags()`: Custom hashtag processing
- `SaveImage()`: Image upload handling
- `TogglePostLike()`: Like functionality
- `AddComment()`: Comment system

## 🛡️ Security Features

### User Authentication
- Session-based user management
- Permission checks for edit/delete operations
- Secure file upload validation

### Data Protection
- SQL parameterized queries
- Input validation and sanitization
- File type restrictions for uploads

### Access Control
- Users can only edit/delete their own posts
- Guest users can view but not interact
- Proper error handling and user feedback

## 📊 Performance Optimizations

### Database
- Indexed foreign keys for fast joins
- Optimized queries with proper WHERE clauses
- Efficient hashtag processing

### Frontend
- AJAX updates for smooth interactions
- Lazy loading of comment sections
- Responsive image handling

## 🔄 Future Enhancements

### Planned Features
- **Nested Comments**: Full reply system for comments
- **User Profiles**: Enhanced user profile pages
- **Notifications**: Real-time notifications for interactions
- **Moderation**: Admin tools for content moderation
- **Rich Text**: Enhanced text editor with formatting
- **Media Gallery**: Better image and video support

### Extensibility
The forum system is designed to be easily extensible:
- Modular code structure
- Configurable database connections
- Pluggable authentication systems
- Customizable UI components

## 🐛 Troubleshooting

### Common Issues
1. **Database Connection**: Verify connection string and database exists
2. **File Uploads**: Check folder permissions for Uploads/Forum/
3. **Session Issues**: Ensure user authentication is working
4. **Styling**: Verify CSS files are properly linked

### Debug Mode
Enable debug mode in Web.config for detailed error messages:
```xml
<compilation debug="true" targetFramework="4.7.2" />
```

## 📞 Support

For issues or questions about the forum system:
- Check the main README.md for general project information
- Review the database schema in ForumDatabase.sql
- Test with the provided sample data

---

**Created for CinemaHub Movie Ticketing System** 🎬
-- Forum Database Schema for CinemaHub Movie Ticketing System
-- This script creates all necessary tables for the forum functionality

-- Users table (if not already exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Users' AND xtype='U')
BEGIN
    CREATE TABLE Users (
        UserID INT IDENTITY(1,1) PRIMARY KEY,
        UserName NVARCHAR(100) NOT NULL UNIQUE,
        Email NVARCHAR(255) NOT NULL UNIQUE,
        Password NVARCHAR(255) NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        IsActive BIT DEFAULT 1
    )
END

-- Posts table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Posts' AND xtype='U')
BEGIN
    CREATE TABLE Posts (
        PostID INT IDENTITY(1,1) PRIMARY KEY,
        Title NVARCHAR(255) NOT NULL,
        Content NTEXT NOT NULL,
        ImagePath NVARCHAR(500) NULL,
        AuthorID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        UpdatedDate DATETIME NULL,
        IsActive BIT DEFAULT 1,
        FOREIGN KEY (AuthorID) REFERENCES Users(UserID) ON DELETE CASCADE
    )
END

-- Hashtags table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Hashtags' AND xtype='U')
BEGIN
    CREATE TABLE Hashtags (
        HashtagID INT IDENTITY(1,1) PRIMARY KEY,
        Hashtag NVARCHAR(100) NOT NULL UNIQUE,
        CreatedDate DATETIME DEFAULT GETDATE()
    )
END

-- PostHashtags junction table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostHashtags' AND xtype='U')
BEGIN
    CREATE TABLE PostHashtags (
        PostHashtagID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        HashtagID INT NOT NULL,
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (HashtagID) REFERENCES Hashtags(HashtagID) ON DELETE CASCADE,
        UNIQUE(PostID, HashtagID)
    )
END

-- Comments table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Comments' AND xtype='U')
BEGIN
    CREATE TABLE Comments (
        CommentID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        AuthorID INT NOT NULL,
        Content NTEXT NOT NULL,
        ParentCommentID INT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        IsActive BIT DEFAULT 1,
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (AuthorID) REFERENCES Users(UserID) ON DELETE CASCADE,
        FOREIGN KEY (ParentCommentID) REFERENCES Comments(CommentID) ON DELETE CASCADE
    )
END

-- PostLikes table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostLikes' AND xtype='U')
BEGIN
    CREATE TABLE PostLikes (
        LikeID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        UserID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
        UNIQUE(PostID, UserID)
    )
END

-- CommentLikes table (for agree/disagree functionality)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='CommentLikes' AND xtype='U')
BEGIN
    CREATE TABLE CommentLikes (
        CommentLikeID INT IDENTITY(1,1) PRIMARY KEY,
        CommentID INT NOT NULL,
        UserID INT NOT NULL,
        LikeType NVARCHAR(10) NOT NULL CHECK (LikeType IN ('Agree', 'Disagree')),
        CreatedDate DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (CommentID) REFERENCES Comments(CommentID) ON DELETE CASCADE,
        FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
        UNIQUE(CommentID, UserID)
    )
END

-- Create indexes for better performance
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_Posts_AuthorID')
    CREATE INDEX IX_Posts_AuthorID ON Posts(AuthorID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_Posts_CreatedDate')
    CREATE INDEX IX_Posts_CreatedDate ON Posts(CreatedDate)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_Comments_PostID')
    CREATE INDEX IX_Comments_PostID ON Comments(PostID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_Comments_AuthorID')
    CREATE INDEX IX_Comments_AuthorID ON Comments(AuthorID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_PostLikes_PostID')
    CREATE INDEX IX_PostLikes_PostID ON PostLikes(PostID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_PostLikes_UserID')
    CREATE INDEX IX_PostLikes_UserID ON PostLikes(UserID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_PostHashtags_PostID')
    CREATE INDEX IX_PostHashtags_PostID ON PostHashtags(PostID)

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_PostHashtags_HashtagID')
    CREATE INDEX IX_PostHashtags_HashtagID ON PostHashtags(HashtagID)

-- Insert sample data for testing
-- Sample Users (if not exists)
IF NOT EXISTS (SELECT * FROM Users WHERE UserName = 'MovieFan')
BEGIN
    INSERT INTO Users (UserName, Email, Password) VALUES 
    ('MovieFan', 'moviefan@example.com', 'hashedpassword123'),
    ('CinemaLover', 'cinemalover@example.com', 'hashedpassword456'),
    ('FilmCritic', 'filmcritic@example.com', 'hashedpassword789')
END

-- Sample Posts
IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Best Action Movies of 2024')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID) VALUES 
    ('Best Action Movies of 2024', 'What are your favorite action movies this year? I loved the new Marvel movie!', 1),
    ('Cinema Experience Tips', 'Share your tips for the best movie theater experience. I always bring my own snacks!', 2),
    ('Classic Movies Discussion', 'Which classic movies do you think everyone should watch? I recommend Casablanca.', 3)
END

-- Sample Hashtags
IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'action')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES 
    ('action'),
    ('marvel'),
    ('cinema'),
    ('classic'),
    ('tips'),
    ('discussion')
END

-- Link posts to hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = 1 AND HashtagID = 1)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES 
    (1, 1), (1, 2),  -- Action movie post linked to #action and #marvel
    (2, 3), (2, 5),  -- Cinema tips post linked to #cinema and #tips
    (3, 4), (3, 6)   -- Classic movies post linked to #classic and #discussion
END

-- Sample Comments
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = 1)
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content) VALUES 
    (1, 2, 'I agree! The special effects were amazing.'),
    (1, 3, 'Have you seen the latest DC movie? It was also great!'),
    (2, 1, 'Great tips! I also recommend arriving early for the best seats.')
END

-- Sample Likes
IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = 1)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES 
    (1, 2), (1, 3),  -- Post 1 liked by users 2 and 3
    (2, 1), (2, 3),  -- Post 2 liked by users 1 and 3
    (3, 1), (3, 2)   -- Post 3 liked by users 1 and 2
END

PRINT 'Forum database schema created successfully!'
PRINT 'Sample data inserted for testing.'
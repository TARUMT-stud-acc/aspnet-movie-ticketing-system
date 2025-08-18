-- Forum Database Setup Script for MovieTicketingDB.mdf
-- This script creates the necessary tables for the forum functionality

-- Create Users table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Users' AND xtype='U')
BEGIN
    CREATE TABLE Users (
        UserID INT IDENTITY(1,1) PRIMARY KEY,
        UserName NVARCHAR(100) NOT NULL,
        Email NVARCHAR(255) NOT NULL,
        Password NVARCHAR(255) NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE()
    )
END

-- Create Posts table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Posts' AND xtype='U')
BEGIN
    CREATE TABLE Posts (
        PostID INT IDENTITY(1,1) PRIMARY KEY,
        Title NVARCHAR(255) NOT NULL,
        Content NVARCHAR(MAX) NOT NULL,
        ImagePath NVARCHAR(500),
        AuthorID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (AuthorID) REFERENCES Users(UserID)
    )
END

-- Create Comments table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Comments' AND xtype='U')
BEGIN
    CREATE TABLE Comments (
        CommentID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        AuthorID INT NOT NULL,
        Content NVARCHAR(MAX) NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (AuthorID) REFERENCES Users(UserID)
    )
END

-- Create Hashtags table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Hashtags' AND xtype='U')
BEGIN
    CREATE TABLE Hashtags (
        HashtagID INT IDENTITY(1,1) PRIMARY KEY,
        Hashtag NVARCHAR(100) NOT NULL UNIQUE
    )
END

-- Create PostHashtags junction table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostHashtags' AND xtype='U')
BEGIN
    CREATE TABLE PostHashtags (
        PostID INT NOT NULL,
        HashtagID INT NOT NULL,
        PRIMARY KEY (PostID, HashtagID),
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (HashtagID) REFERENCES Hashtags(HashtagID) ON DELETE CASCADE
    )
END

-- Create PostLikes table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostLikes' AND xtype='U')
BEGIN
    CREATE TABLE PostLikes (
        PostID INT NOT NULL,
        UserID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        PRIMARY KEY (PostID, UserID),
        FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
        FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
    )
END

-- Insert sample users if they don't exist
IF NOT EXISTS (SELECT * FROM Users WHERE UserName = 'MovieFan')
BEGIN
    INSERT INTO Users (UserName, Email, Password) VALUES ('MovieFan', 'moviefan@example.com', 'password123')
END

IF NOT EXISTS (SELECT * FROM Users WHERE UserName = 'CinemaLover')
BEGIN
    INSERT INTO Users (UserName, Email, Password) VALUES ('CinemaLover', 'cinemalover@example.com', 'password123')
END

IF NOT EXISTS (SELECT * FROM Users WHERE UserName = 'FilmCritic')
BEGIN
    INSERT INTO Users (UserName, Email, Password) VALUES ('FilmCritic', 'filmcritic@example.com', 'password123')
END

-- Insert sample posts if they don't exist
IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Best Action Movies of 2024')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Best Action Movies of 2024', 'What are your favorite action movies this year? I loved the new Marvel movie!', 
            (SELECT UserID FROM Users WHERE UserName = 'MovieFan'), 
            DATEADD(HOUR, -2, GETDATE()))
END

IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Cinema Experience Tips')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Cinema Experience Tips', 'Share your tips for the best movie theater experience. I always bring my own snacks!', 
            (SELECT UserID FROM Users WHERE UserName = 'CinemaLover'), 
            DATEADD(HOUR, -4, GETDATE()))
END

IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Classic Movies That Still Hold Up')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Classic Movies That Still Hold Up', 'Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged.', 
            (SELECT UserID FROM Users WHERE UserName = 'FilmCritic'), 
            DATEADD(HOUR, -6, GETDATE()))
END

-- Insert sample hashtags
IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'action')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('action')
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'marvel')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('marvel')
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'cinema')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('cinema')
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'classic')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('classic')
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'tips')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('tips')
END

-- Link posts to hashtags
DECLARE @Post1ID INT = (SELECT PostID FROM Posts WHERE Title = 'Best Action Movies of 2024')
DECLARE @Post2ID INT = (SELECT PostID FROM Posts WHERE Title = 'Cinema Experience Tips')
DECLARE @Post3ID INT = (SELECT PostID FROM Posts WHERE Title = 'Classic Movies That Still Hold Up')

DECLARE @ActionHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'action')
DECLARE @MarvelHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'marvel')
DECLARE @CinemaHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'cinema')
DECLARE @ClassicHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'classic')
DECLARE @TipsHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'tips')

-- Link Post 1 to action and marvel hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post1ID AND HashtagID = @ActionHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post1ID, @ActionHashtagID)
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post1ID AND HashtagID = @MarvelHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post1ID, @MarvelHashtagID)
END

-- Link Post 2 to cinema and tips hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @CinemaHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @CinemaHashtagID)
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @TipsHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @TipsHashtagID)
END

-- Link Post 3 to classic and cinema hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @ClassicHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @ClassicHashtagID)
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @CinemaHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @CinemaHashtagID)
END

-- Insert sample comments
DECLARE @MovieFanID INT = (SELECT UserID FROM Users WHERE UserName = 'MovieFan')
DECLARE @CinemaLoverID INT = (SELECT UserID FROM Users WHERE UserName = 'CinemaLover')
DECLARE @FilmCriticID INT = (SELECT UserID FROM Users WHERE UserName = 'FilmCritic')

-- Comments for Post 1
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post1ID AND Content = 'I agree! The special effects were amazing.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post1ID, @CinemaLoverID, 'I agree! The special effects were amazing.', DATEADD(HOUR, -1, GETDATE()))
END

IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post1ID AND Content = 'Have you seen the latest DC movie? It was also great!')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post1ID, @FilmCriticID, 'Have you seen the latest DC movie? It was also great!', DATEADD(MINUTE, -30, GETDATE()))
END

-- Comments for Post 2
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post2ID AND Content = 'Great tips! I also recommend arriving early for the best seats.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post2ID, @MovieFanID, 'Great tips! I also recommend arriving early for the best seats.', DATEADD(HOUR, -2, GETDATE()))
END

-- Comments for Post 3
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post3ID AND Content = 'Citizen Kane is still amazing!')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post3ID, @MovieFanID, 'Citizen Kane is still amazing!', DATEADD(HOUR, -5, GETDATE()))
END

IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post3ID AND Content = 'The Godfather trilogy never gets old.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post3ID, @CinemaLoverID, 'The Godfather trilogy never gets old.', DATEADD(HOUR, -4, GETDATE()))
END

-- Insert sample likes
IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post1ID AND UserID = @MovieFanID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post1ID, @MovieFanID)
END

IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post1ID AND UserID = @CinemaLoverID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post1ID, @CinemaLoverID)
END

IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post3ID AND UserID = @MovieFanID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post3ID, @MovieFanID)
END

IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post3ID AND UserID = @CinemaLoverID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post3ID, @CinemaLoverID)
END

IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post3ID AND UserID = @FilmCriticID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post3ID, @FilmCriticID)
END

PRINT 'Forum database setup completed successfully!'

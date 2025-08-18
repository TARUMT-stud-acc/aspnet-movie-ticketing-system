-- Forum Database Setup Script for Existing MovieTicketingDB.mdf
-- This script adds forum functionality to the existing database without modifying existing tables

-- First, let's check what columns exist in the Users table
DECLARE @UserIDColumn NVARCHAR(100)
DECLARE @UserNameColumn NVARCHAR(100)

-- Get the actual column names from the existing Users table
SELECT @UserIDColumn = COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Users' AND COLUMN_NAME LIKE '%ID%' AND COLUMN_NAME LIKE '%User%'

SELECT @UserNameColumn = COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Users' AND COLUMN_NAME LIKE '%Name%' AND COLUMN_NAME LIKE '%User%'

-- If we can't find the columns, use default names
IF @UserIDColumn IS NULL SET @UserIDColumn = 'UserID'
IF @UserNameColumn IS NULL SET @UserNameColumn = 'UserName'

PRINT 'Using User ID column: ' + @UserIDColumn
PRINT 'Using User Name column: ' + @UserNameColumn

-- Create Posts table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Posts' AND xtype='U')
BEGIN
    CREATE TABLE Posts (
        PostID INT IDENTITY(1,1) PRIMARY KEY,
        Title NVARCHAR(255) NOT NULL,
        Content NVARCHAR(MAX) NOT NULL,
        ImagePath NVARCHAR(500),
        AuthorID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE()
    )
    PRINT 'Posts table created successfully'
END
ELSE
BEGIN
    PRINT 'Posts table already exists'
END

-- Create Comments table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Comments' AND xtype='U')
BEGIN
    CREATE TABLE Comments (
        CommentID INT IDENTITY(1,1) PRIMARY KEY,
        PostID INT NOT NULL,
        AuthorID INT NOT NULL,
        Content NVARCHAR(MAX) NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE()
    )
    PRINT 'Comments table created successfully'
END
ELSE
BEGIN
    PRINT 'Comments table already exists'
END

-- Create Hashtags table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Hashtags' AND xtype='U')
BEGIN
    CREATE TABLE Hashtags (
        HashtagID INT IDENTITY(1,1) PRIMARY KEY,
        Hashtag NVARCHAR(100) NOT NULL UNIQUE
    )
    PRINT 'Hashtags table created successfully'
END
ELSE
BEGIN
    PRINT 'Hashtags table already exists'
END

-- Create PostHashtags junction table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostHashtags' AND xtype='U')
BEGIN
    CREATE TABLE PostHashtags (
        PostID INT NOT NULL,
        HashtagID INT NOT NULL,
        PRIMARY KEY (PostID, HashtagID)
    )
    PRINT 'PostHashtags table created successfully'
END
ELSE
BEGIN
    PRINT 'PostHashtags table already exists'
END

-- Create PostLikes table (if not exists)
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='PostLikes' AND xtype='U')
BEGIN
    CREATE TABLE PostLikes (
        PostID INT NOT NULL,
        UserID INT NOT NULL,
        CreatedDate DATETIME DEFAULT GETDATE(),
        PRIMARY KEY (PostID, UserID)
    )
    PRINT 'PostLikes table created successfully'
END
ELSE
BEGIN
    PRINT 'PostLikes table already exists'
END

-- Get the first user from the existing Users table to use as default author
DECLARE @DefaultUserID INT
DECLARE @DefaultUserName NVARCHAR(100)

-- Try to get the first user from the existing Users table
DECLARE @GetUserSQL NVARCHAR(500) = 'SELECT TOP 1 ' + @UserIDColumn + ', ' + @UserNameColumn + ' FROM Users'
EXEC sp_executesql @GetUserSQL, N'@UserID INT OUTPUT, @UserName NVARCHAR(100) OUTPUT', @DefaultUserID OUTPUT, @DefaultUserName OUTPUT

-- If no users exist, create a default user
IF @DefaultUserID IS NULL
BEGIN
    -- Create a default user with minimal required fields
    DECLARE @InsertUserSQL NVARCHAR(500)
    
    -- Check what columns exist in the Users table
    DECLARE @Columns NVARCHAR(MAX) = ''
    SELECT @Columns = @Columns + COLUMN_NAME + ', ' 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Users' AND COLUMN_NAME NOT LIKE '%ID%' AND IS_NULLABLE = 'YES'
    
    -- Remove trailing comma
    IF LEN(@Columns) > 0
        SET @Columns = LEFT(@Columns, LEN(@Columns) - 1)
    
    SET @InsertUserSQL = 'INSERT INTO Users (' + @UserNameColumn + ', ' + @Columns + ') VALUES (''ForumUser'', ' + 
                        REPLICATE('NULL, ', (LEN(@Columns) - LEN(REPLACE(@Columns, ',', '')))) + 'NULL)'
    
    EXEC sp_executesql @InsertUserSQL
    
    -- Get the newly created user ID
    SET @GetUserSQL = 'SELECT TOP 1 ' + @UserIDColumn + ', ' + @UserNameColumn + ' FROM Users'
    EXEC sp_executesql @GetUserSQL, N'@UserID INT OUTPUT, @UserName NVARCHAR(100) OUTPUT', @DefaultUserID OUTPUT, @DefaultUserName OUTPUT
    
    PRINT 'Created default user: ' + @DefaultUserName + ' (ID: ' + CAST(@DefaultUserID AS NVARCHAR(10)) + ')'
END
ELSE
BEGIN
    PRINT 'Using existing user: ' + @DefaultUserName + ' (ID: ' + CAST(@DefaultUserID AS NVARCHAR(10)) + ')'
END

-- Insert sample posts if they don't exist
IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Best Action Movies of 2024')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Best Action Movies of 2024', 'What are your favorite action movies this year? I loved the new Marvel movie!', 
            @DefaultUserID, DATEADD(HOUR, -2, GETDATE()))
    PRINT 'Created sample post: Best Action Movies of 2024'
END

IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Cinema Experience Tips')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Cinema Experience Tips', 'Share your tips for the best movie theater experience. I always bring my own snacks!', 
            @DefaultUserID, DATEADD(HOUR, -4, GETDATE()))
    PRINT 'Created sample post: Cinema Experience Tips'
END

IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Classic Movies That Still Hold Up')
BEGIN
    INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
    VALUES ('Classic Movies That Still Hold Up', 'Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged.', 
            @DefaultUserID, DATEADD(HOUR, -6, GETDATE()))
    PRINT 'Created sample post: Classic Movies That Still Hold Up'
END

-- Insert sample hashtags
IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'action')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('action')
    PRINT 'Created hashtag: action'
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'marvel')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('marvel')
    PRINT 'Created hashtag: marvel'
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'cinema')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('cinema')
    PRINT 'Created hashtag: cinema'
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'classic')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('classic')
    PRINT 'Created hashtag: classic'
END

IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'tips')
BEGIN
    INSERT INTO Hashtags (Hashtag) VALUES ('tips')
    PRINT 'Created hashtag: tips'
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
    PRINT 'Linked post 1 to action hashtag'
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post1ID AND HashtagID = @MarvelHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post1ID, @MarvelHashtagID)
    PRINT 'Linked post 1 to marvel hashtag'
END

-- Link Post 2 to cinema and tips hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @CinemaHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @CinemaHashtagID)
    PRINT 'Linked post 2 to cinema hashtag'
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @TipsHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @TipsHashtagID)
    PRINT 'Linked post 2 to tips hashtag'
END

-- Link Post 3 to classic and cinema hashtags
IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @ClassicHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @ClassicHashtagID)
    PRINT 'Linked post 3 to classic hashtag'
END

IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @CinemaHashtagID)
BEGIN
    INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @CinemaHashtagID)
    PRINT 'Linked post 3 to cinema hashtag'
END

-- Insert sample comments
-- Comments for Post 1
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post1ID AND Content = 'I agree! The special effects were amazing.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post1ID, @DefaultUserID, 'I agree! The special effects were amazing.', DATEADD(HOUR, -1, GETDATE()))
    PRINT 'Created comment for post 1'
END

IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post1ID AND Content = 'Have you seen the latest DC movie? It was also great!')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post1ID, @DefaultUserID, 'Have you seen the latest DC movie? It was also great!', DATEADD(MINUTE, -30, GETDATE()))
    PRINT 'Created second comment for post 1'
END

-- Comments for Post 2
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post2ID AND Content = 'Great tips! I also recommend arriving early for the best seats.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post2ID, @DefaultUserID, 'Great tips! I also recommend arriving early for the best seats.', DATEADD(HOUR, -2, GETDATE()))
    PRINT 'Created comment for post 2'
END

-- Comments for Post 3
IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post3ID AND Content = 'Citizen Kane is still amazing!')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post3ID, @DefaultUserID, 'Citizen Kane is still amazing!', DATEADD(HOUR, -5, GETDATE()))
    PRINT 'Created comment for post 3'
END

IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post3ID AND Content = 'The Godfather trilogy never gets old.')
BEGIN
    INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
    VALUES (@Post3ID, @DefaultUserID, 'The Godfather trilogy never gets old.', DATEADD(HOUR, -4, GETDATE()))
    PRINT 'Created second comment for post 3'
END

-- Insert sample likes
IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post1ID AND UserID = @DefaultUserID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post1ID, @DefaultUserID)
    PRINT 'Created like for post 1'
END

IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post3ID AND UserID = @DefaultUserID)
BEGIN
    INSERT INTO PostLikes (PostID, UserID) VALUES (@Post3ID, @DefaultUserID)
    PRINT 'Created like for post 3'
END

PRINT 'Forum database setup completed successfully!'
PRINT 'The forum is now ready to use with your existing MovieTicketingDB.mdf database.'

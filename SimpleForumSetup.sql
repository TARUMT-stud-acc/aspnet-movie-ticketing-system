-- Simple Forum Setup Script for Existing MovieTicketingDB.mdf
-- This script ONLY creates forum tables and uses existing users

PRINT 'Starting Simple Forum Setup...'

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

-- Check if we have any existing users
DECLARE @UserCount INT
SELECT @UserCount = COUNT(*) FROM Users

IF @UserCount > 0
BEGIN
    PRINT 'Found ' + CAST(@UserCount AS NVARCHAR(10)) + ' existing users'
    
    -- Get the first user ID to use for sample data
    DECLARE @FirstUserID INT
    SELECT TOP 1 @FirstUserID = UserID FROM Users
    
    PRINT 'Using User ID: ' + CAST(@FirstUserID AS NVARCHAR(10)) + ' for sample data'
    
    -- Insert sample posts only if they don't exist
    IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Best Action Movies of 2024')
    BEGIN
        INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
        VALUES ('Best Action Movies of 2024', 'What are your favorite action movies this year? I loved the new Marvel movie!', 
                @FirstUserID, DATEADD(HOUR, -2, GETDATE()))
        PRINT 'Created sample post: Best Action Movies of 2024'
    END

    IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Cinema Experience Tips')
    BEGIN
        INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
        VALUES ('Cinema Experience Tips', 'Share your tips for the best movie theater experience. I always bring my own snacks!', 
                @FirstUserID, DATEADD(HOUR, -4, GETDATE()))
        PRINT 'Created sample post: Cinema Experience Tips'
    END

    IF NOT EXISTS (SELECT * FROM Posts WHERE Title = 'Classic Movies That Still Hold Up')
    BEGIN
        INSERT INTO Posts (Title, Content, AuthorID, CreatedDate) 
        VALUES ('Classic Movies That Still Hold Up', 'Which classic movies do you think still hold up today? I recently rewatched some old films and was surprised by how well they aged.', 
                @FirstUserID, DATEADD(HOUR, -6, GETDATE()))
        PRINT 'Created sample post: Classic Movies That Still Hold Up'
    END

    -- Insert sample hashtags
    IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'action')
        INSERT INTO Hashtags (Hashtag) VALUES ('action')
    IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'marvel')
        INSERT INTO Hashtags (Hashtag) VALUES ('marvel')
    IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'cinema')
        INSERT INTO Hashtags (Hashtag) VALUES ('cinema')
    IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'classic')
        INSERT INTO Hashtags (Hashtag) VALUES ('classic')
    IF NOT EXISTS (SELECT * FROM Hashtags WHERE Hashtag = 'tips')
        INSERT INTO Hashtags (Hashtag) VALUES ('tips')

    PRINT 'Sample hashtags created'

    -- Link posts to hashtags
    DECLARE @Post1ID INT = (SELECT PostID FROM Posts WHERE Title = 'Best Action Movies of 2024')
    DECLARE @Post2ID INT = (SELECT PostID FROM Posts WHERE Title = 'Cinema Experience Tips')
    DECLARE @Post3ID INT = (SELECT PostID FROM Posts WHERE Title = 'Classic Movies That Still Hold Up')

    DECLARE @ActionHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'action')
    DECLARE @MarvelHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'marvel')
    DECLARE @CinemaHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'cinema')
    DECLARE @ClassicHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'classic')
    DECLARE @TipsHashtagID INT = (SELECT HashtagID FROM Hashtags WHERE Hashtag = 'tips')

    -- Link hashtags to posts
    IF @Post1ID IS NOT NULL AND @ActionHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post1ID AND HashtagID = @ActionHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post1ID, @ActionHashtagID)

    IF @Post1ID IS NOT NULL AND @MarvelHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post1ID AND HashtagID = @MarvelHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post1ID, @MarvelHashtagID)

    IF @Post2ID IS NOT NULL AND @CinemaHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @CinemaHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @CinemaHashtagID)

    IF @Post2ID IS NOT NULL AND @TipsHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post2ID AND HashtagID = @TipsHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post2ID, @TipsHashtagID)

    IF @Post3ID IS NOT NULL AND @ClassicHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @ClassicHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @ClassicHashtagID)

    IF @Post3ID IS NOT NULL AND @CinemaHashtagID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostHashtags WHERE PostID = @Post3ID AND HashtagID = @CinemaHashtagID)
            INSERT INTO PostHashtags (PostID, HashtagID) VALUES (@Post3ID, @CinemaHashtagID)

    PRINT 'Hashtags linked to posts'

    -- Add some sample comments
    IF @Post1ID IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post1ID AND Content = 'I agree! The special effects were amazing.')
            INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
            VALUES (@Post1ID, @FirstUserID, 'I agree! The special effects were amazing.', DATEADD(HOUR, -1, GETDATE()))
    END

    IF @Post2ID IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post2ID AND Content = 'Great tips! I also recommend arriving early for the best seats.')
            INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
            VALUES (@Post2ID, @FirstUserID, 'Great tips! I also recommend arriving early for the best seats.', DATEADD(HOUR, -2, GETDATE()))
    END

    IF @Post3ID IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT * FROM Comments WHERE PostID = @Post3ID AND Content = 'Citizen Kane is still amazing!')
            INSERT INTO Comments (PostID, AuthorID, Content, CreatedDate) 
            VALUES (@Post3ID, @FirstUserID, 'Citizen Kane is still amazing!', DATEADD(HOUR, -5, GETDATE()))
    END

    PRINT 'Sample comments created'

    -- Add some sample likes
    IF @Post1ID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post1ID AND UserID = @FirstUserID)
            INSERT INTO PostLikes (PostID, UserID) VALUES (@Post1ID, @FirstUserID)

    IF @Post3ID IS NOT NULL
        IF NOT EXISTS (SELECT * FROM PostLikes WHERE PostID = @Post3ID AND UserID = @FirstUserID)
            INSERT INTO PostLikes (PostID, UserID) VALUES (@Post3ID, @FirstUserID)

    PRINT 'Sample likes created'
END
ELSE
BEGIN
    PRINT 'WARNING: No users found in the Users table!'
    PRINT 'Please add at least one user to the Users table before creating forum posts.'
END

PRINT ''
PRINT '=== Forum Setup Summary ==='

-- Check if tables exist and print status
DECLARE @PostsTableExists BIT = 0
DECLARE @CommentsTableExists BIT = 0
DECLARE @HashtagsTableExists BIT = 0
DECLARE @PostHashtagsTableExists BIT = 0
DECLARE @PostLikesTableExists BIT = 0

IF EXISTS (SELECT * FROM sysobjects WHERE name='Posts' AND xtype='U')
    SET @PostsTableExists = 1
IF EXISTS (SELECT * FROM sysobjects WHERE name='Comments' AND xtype='U')
    SET @CommentsTableExists = 1
IF EXISTS (SELECT * FROM sysobjects WHERE name='Hashtags' AND xtype='U')
    SET @HashtagsTableExists = 1
IF EXISTS (SELECT * FROM sysobjects WHERE name='PostHashtags' AND xtype='U')
    SET @PostHashtagsTableExists = 1
IF EXISTS (SELECT * FROM sysobjects WHERE name='PostLikes' AND xtype='U')
    SET @PostLikesTableExists = 1

PRINT 'Posts table: ' + CASE WHEN @PostsTableExists = 1 THEN 'Created' ELSE 'Failed' END
PRINT 'Comments table: ' + CASE WHEN @CommentsTableExists = 1 THEN 'Created' ELSE 'Failed' END
PRINT 'Hashtags table: ' + CASE WHEN @HashtagsTableExists = 1 THEN 'Created' ELSE 'Failed' END
PRINT 'PostHashtags table: ' + CASE WHEN @PostHashtagsTableExists = 1 THEN 'Created' ELSE 'Failed' END
PRINT 'PostLikes table: ' + CASE WHEN @PostLikesTableExists = 1 THEN 'Created' ELSE 'Failed' END

-- Get counts
DECLARE @PostCount INT = 0
DECLARE @CommentCount INT = 0
DECLARE @HashtagCount INT = 0

IF @PostsTableExists = 1
    SELECT @PostCount = COUNT(*) FROM Posts
IF @CommentsTableExists = 1
    SELECT @CommentCount = COUNT(*) FROM Comments
IF @HashtagsTableExists = 1
    SELECT @HashtagCount = COUNT(*) FROM Hashtags

PRINT 'Total posts: ' + CAST(@PostCount AS NVARCHAR(10))
PRINT 'Total comments: ' + CAST(@CommentCount AS NVARCHAR(10))
PRINT 'Total hashtags: ' + CAST(@HashtagCount AS NVARCHAR(10))

PRINT ''
PRINT 'Forum setup completed!'
PRINT 'You can now use the forum functionality in your application.'

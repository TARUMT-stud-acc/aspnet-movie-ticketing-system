# Forum Database Setup Instructions

This document explains how to set up the forum functionality to work with the MovieTicketingDB.mdf database.

## Prerequisites

1. SQL Server LocalDB (usually comes with Visual Studio)
2. SQL Server Management Studio (SSMS) or sqlcmd utility
3. The MovieTicketingDB.mdf file should be in the App_Data folder

## Setup Steps

### Option 1: Using SQL Server Management Studio (Recommended)

1. **Open SQL Server Management Studio**
2. **Connect to LocalDB:**
   - Server name: `(LocalDB)\MSSQLLocalDB`
   - Authentication: Windows Authentication
3. **Attach the database:**
   - Right-click on "Databases" in Object Explorer
   - Select "Attach..."
   - Click "Add" and browse to your MovieTicketingDB.mdf file
   - Click "OK" to attach the database
4. **Run the setup script:**
   - Open the ForumDatabaseSetup.sql file
   - Make sure the MovieTicketingDB database is selected
   - Click "Execute" to run the script

### Option 2: Using sqlcmd utility

1. **Open Command Prompt**
2. **Navigate to your project directory**
3. **Run the following command:**
   ```cmd
   sqlcmd -S "(LocalDB)\MSSQLLocalDB" -d "MovieTicketingDB" -i ForumDatabaseSetup.sql
   ```

### Option 3: Using Visual Studio

1. **Open Visual Studio**
2. **Open Server Explorer**
3. **Connect to LocalDB**
4. **Right-click on the MovieTicketingDB connection**
5. **Select "New Query"**
6. **Copy and paste the contents of ForumDatabaseSetup.sql**
7. **Click "Execute"**

## What the Setup Script Does

The ForumDatabaseSetup.sql script creates the following tables:

1. **Users** - Stores user information
2. **Posts** - Stores forum posts
3. **Comments** - Stores comments on posts
4. **Hashtags** - Stores hashtags
5. **PostHashtags** - Links posts to hashtags (many-to-many relationship)
6. **PostLikes** - Stores post likes

The script also inserts sample data including:
- 3 sample users (MovieFan, CinemaLover, FilmCritic)
- 3 sample posts with different topics
- Sample hashtags (action, marvel, cinema, classic, tips)
- Sample comments on the posts
- Sample likes on posts

## Verification

After running the setup script, you should be able to:

1. **View the forum page** and see posts loaded from the database
2. **See hashtags** in the sidebar with post counts
3. **View comments** for each post
4. **Create new posts** using the CreatePost.aspx page

## Troubleshooting

### Common Issues:

1. **"Cannot attach database" error:**
   - Make sure the MovieTicketingDB.mdf file is not in use
   - Close any applications that might be using the database
   - Make sure you have write permissions to the file

2. **"Login failed" error:**
   - Make sure you're using Windows Authentication
   - Check that LocalDB is installed and running

3. **"Table already exists" errors:**
   - The script uses IF NOT EXISTS checks, so this shouldn't happen
   - If it does, the tables are already set up correctly

4. **Forum shows no posts:**
   - Check that the connection string in Forum.aspx.cs points to MovieTicketingDB.mdf
   - Verify that the Posts table has data
   - Check the browser's developer console for JavaScript errors

## Connection String

The connection string used in the application is:
```
Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\MovieTicketingDB.mdf;Integrated Security=True
```

Make sure this matches your database file location.

## Next Steps

After setting up the database:

1. **Test the forum functionality** by visiting Forum.aspx
2. **Create new posts** using CreatePost.aspx
3. **Test the like and comment functionality**
4. **Customize the forum** as needed for your application

## Support

If you encounter any issues, check:
1. The browser's developer console for JavaScript errors
2. The Visual Studio Output window for server-side errors
3. The SQL Server error logs for database-related issues

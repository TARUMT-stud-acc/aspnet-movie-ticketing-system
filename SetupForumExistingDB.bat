@echo off
echo Setting up Forum for Existing Database...
echo.
echo This script will help you set up the forum functionality for your existing MovieTicketingDB.mdf database.
echo.
echo Please make sure you have SQL Server LocalDB installed.
echo.
echo The database file should be located at: MovieTicketingDB.mdf
echo.
echo To set up the forum tables, you can:
echo 1. Open SQL Server Management Studio
echo 2. Connect to (LocalDB)\MSSQLLocalDB
echo 3. Attach the MovieTicketingDB.mdf file
echo 4. Run the ForumDatabaseSetup_ExistingDB.sql script
echo.
echo Or you can use the sqlcmd utility if available:
echo sqlcmd -S "(LocalDB)\MSSQLLocalDB" -d "MovieTicketingDB" -i ForumDatabaseSetup_ExistingDB.sql
echo.
echo This script will:
echo - Create forum tables (Posts, Comments, Hashtags, PostHashtags, PostLikes)
echo - Use existing users from your database
echo - Add sample forum data
echo - NOT modify your existing Users table structure
echo.
pause

@echo off
echo Setting up Forum Database...
echo.
echo This script will help you set up the forum database tables.
echo.
echo Please make sure you have SQL Server LocalDB installed.
echo.
echo The database file should be located at: MovieTicketingDB.mdf
echo.
echo To set up the database tables, you can:
echo 1. Open SQL Server Management Studio
echo 2. Connect to (LocalDB)\MSSQLLocalDB
echo 3. Attach the MovieTicketingDB.mdf file
echo 4. Run the ForumDatabaseSetup.sql script
echo.
echo Or you can use the sqlcmd utility if available:
echo sqlcmd -S "(LocalDB)\MSSQLLocalDB" -d "MovieTicketingDB" -i ForumDatabaseSetup.sql
echo.
pause

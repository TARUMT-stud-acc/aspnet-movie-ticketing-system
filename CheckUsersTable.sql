-- Script to check the structure of the existing Users table
-- Run this first to understand your database structure

PRINT '=== Users Table Structure ==='
SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Users'
ORDER BY ORDINAL_POSITION

PRINT ''
PRINT '=== Sample Users Data ==='
SELECT TOP 5 * FROM Users

PRINT ''
PRINT '=== Users Count ==='
SELECT COUNT(*) as UserCount FROM Users

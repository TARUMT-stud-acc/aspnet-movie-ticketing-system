using System;
using System.IO;
using System.Web;

namespace MovieTicketingSystem.Utilities
{
    public static class ErrorHandler
    {
        // Error codes to avoid exposing database information
        public enum ErrorCode
        {
            LoginFailed = 1001,
            RegistrationFailed = 1002,
            EmailNotFound = 1003,
            SecurityAnswerIncorrect = 1004,
            PasswordResetFailed = 1005,
            DatabaseConnectionError = 1006,
            InvalidInput = 1007,
            SessionExpired = 1008,
            AccessDenied = 1009,
            UnknownError = 9999
        }

        /// <summary>
        /// Logs error to file and returns user-friendly message
        /// </summary>
        /// <param name="ex">Exception to log</param>
        /// <param name="errorCode">Error code for categorization</param>
        /// <param name="userMessage">User-friendly message</param>
        /// <returns>Sanitized error message for display</returns>
        public static string HandleError(Exception ex, ErrorCode errorCode, string userMessage = "")
        {
            try
            {
                // Log the actual error for developers
                LogError(ex, errorCode);

                // Return user-friendly message (never expose system details)
                return GetUserMessage(errorCode, userMessage);
            }
            catch
            {
                // If logging fails, still return safe message
                return "A system error occurred. Please try again later.";
            }
        }

        /// <summary>
        /// Logs error information to file
        /// </summary>
        /// <param name="ex">Exception to log</param>
        /// <param name="errorCode">Error code</param>
        private static void LogError(Exception ex, ErrorCode errorCode)
        {
            try
            {
                string logPath = HttpContext.Current.Server.MapPath("~/App_Data/Logs/");

                // Create directory if it doesn't exist
                if (!Directory.Exists(logPath))
                {
                    Directory.CreateDirectory(logPath);
                }

                string logFile = Path.Combine(logPath, $"ErrorLog_{DateTime.Now:yyyyMMdd}.txt");

                string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] " +
                                 $"Error Code: {errorCode} | " +
                                 $"Message: {ex.Message} | " +
                                 $"Stack Trace: {ex.StackTrace} | " +
                                 $"Source: {ex.Source}" +
                                 Environment.NewLine + new string('-', 100) + Environment.NewLine;

                File.AppendAllText(logFile, logEntry);
            }
            catch
            {
                // Silent fail - don't expose logging errors to user
            }
        }

        /// <summary>
        /// Returns appropriate user message based on error code
        /// </summary>
        /// <param name="errorCode">Error code</param>
        /// <param name="customMessage">Custom message if provided</param>
        /// <returns>User-friendly error message</returns>
        private static string GetUserMessage(ErrorCode errorCode, string customMessage = "")
        {
            if (!string.IsNullOrEmpty(customMessage))
                return customMessage;

            switch (errorCode)
            {
                case ErrorCode.LoginFailed:
                    return "Invalid login credentials. Please check your email/ID and password.";

                case ErrorCode.RegistrationFailed:
                    return "Registration failed. The email address may already be registered.";

                case ErrorCode.EmailNotFound:
                    return "The email address is not registered in our system.";

                case ErrorCode.SecurityAnswerIncorrect:
                    return "The security answer provided is incorrect. Please try again.";

                case ErrorCode.PasswordResetFailed:
                    return "Password reset failed. Please try the process again.";

                case ErrorCode.DatabaseConnectionError:
                    return "Unable to connect to the system. Please try again later.";

                case ErrorCode.InvalidInput:
                    return "Please check your input and try again.";

                case ErrorCode.SessionExpired:
                    return "Your session has expired. Please login again.";

                case ErrorCode.AccessDenied:
                    return "Access denied. You don't have permission to perform this action.";

                default:
                    return "An unexpected error occurred. Please try again later.";
            }
        }

        /// <summary>
        /// Handles database-specific errors and returns appropriate error code
        /// </summary>
        /// <param name="ex">Database exception</param>
        /// <returns>Appropriate error code</returns>
        public static ErrorCode GetDatabaseErrorCode(Exception ex)
        {
            string message = ex.Message.ToLower();

            if (message.Contains("timeout") || message.Contains("connection"))
                return ErrorCode.DatabaseConnectionError;

            if (message.Contains("duplicate") || message.Contains("unique"))
                return ErrorCode.RegistrationFailed;

            if (message.Contains("login") || message.Contains("authentication"))
                return ErrorCode.LoginFailed;

            return ErrorCode.UnknownError;
        }

        /// <summary>
        /// Validates session and handles session-related errors
        /// </summary>
        /// <returns>True if session is valid</returns>
        public static bool ValidateSession()
        {
            try
            {
                if (!SessionManager.IsLoggedIn)
                {
                    HandleSessionError("Session expired or invalid");
                    return false;
                }

                return true;
            }
            catch (Exception ex)
            {
                HandleError(ex, ErrorCode.SessionExpired);
                return false;
            }
        }

        /// <summary>
        /// Handles session-specific errors
        /// </summary>
        /// <param name="message">Session error message</param>
        public static void HandleSessionError(string message)
        {
            SessionManager.ClearSession();

            // Log session error
            LogError(new Exception(message), ErrorCode.SessionExpired);

            // Redirect to login page
            HttpContext.Current.Response.Redirect("~/Login.aspx", false);
        }

        /// <summary>
        /// Sanitizes error messages for display (removes sensitive information)
        /// </summary>
        /// <param name="message">Original message</param>
        /// <returns>Sanitized message</returns>
        public static string SanitizeErrorMessage(string message)
        {
            if (string.IsNullOrEmpty(message))
                return "An error occurred.";

            // Remove sensitive keywords that might expose system information
            string[] sensitiveKeywords = {
                "sql", "database", "connection", "server", "table", "column",
                "procedure", "query", "select", "insert", "update", "delete",
                "exception", "stack trace", "inner exception", "system.data",
                "sqlclient", "timeout", "constraint", "foreign key", "primary key"
            };

            string sanitized = message.ToLower();

            foreach (string keyword in sensitiveKeywords)
            {
                if (sanitized.Contains(keyword))
                {
                    return "A system error occurred. Please contact support if the problem persists.";
                }
            }

            return message;
        }
    }
}
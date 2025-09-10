using System;
using System.Web;

namespace MovieTicketingSystem.Utilities
{
    public static class SessionManager
    {
        // User session keys
        private const string USER_ID = "UserID";
        private const string USER_NAME = "UserName";
        private const string EMAIL = "Email";
        private const string USER_TYPE = "UserType";
        private const string ADMIN_ID = "AdminID";
        private const string IS_LOGGED_IN = "IsLoggedIn";
        private const string SESSION_TOKEN = "SessionToken";
        private const string LOGIN_TIME = "LoginTime";

        // Properties for easy access to session data
        public static string UserID
        {
            get { return HttpContext.Current.Session[USER_ID]?.ToString(); }
            set { HttpContext.Current.Session[USER_ID] = value; }
        }

        public static string UserName
        {
            get { return HttpContext.Current.Session[USER_NAME]?.ToString(); }
            set { HttpContext.Current.Session[USER_NAME] = value; }
        }

        public static string Email
        {
            get { return HttpContext.Current.Session[EMAIL]?.ToString(); }
            set { HttpContext.Current.Session[EMAIL] = value; }
        }

        public static string UserType
        {
            get { return HttpContext.Current.Session[USER_TYPE]?.ToString(); }
            set { HttpContext.Current.Session[USER_TYPE] = value; }
        }

        public static string AdminID
        {
            get { return HttpContext.Current.Session[ADMIN_ID]?.ToString(); }
            set { HttpContext.Current.Session[ADMIN_ID] = value; }
        }

        public static string SessionToken
        {
            get { return HttpContext.Current.Session[SESSION_TOKEN]?.ToString(); }
            set { HttpContext.Current.Session[SESSION_TOKEN] = value; }
        }

        public static DateTime? LoginTime
        {
            get
            {
                var loginTime = HttpContext.Current.Session[LOGIN_TIME];
                return loginTime as DateTime?;
            }
            set { HttpContext.Current.Session[LOGIN_TIME] = value; }
        }

        public static bool IsLoggedIn
        {
            get
            {
                var session = HttpContext.Current.Session[IS_LOGGED_IN];
                bool loggedIn = session != null && (bool)session;

                // Additional security check - validate session token and timeout
                if (loggedIn)
                {
                    return ValidateSessionSecurity();
                }

                return false;
            }
            set { HttpContext.Current.Session[IS_LOGGED_IN] = value; }
        }

        // Helper methods
        public static bool IsCustomer
        {
            get { return UserType == "Customer" && IsLoggedIn; }
        }

        public static bool IsAdmin
        {
            get { return UserType == "Admin" && IsLoggedIn; }
        }

        public static void ClearSession()
        {
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }

        public static void SetUserSession(string userID, string userName, string email, string userType, string adminID = null)
        {
            UserID = userID;
            UserName = userName;
            Email = email;
            UserType = userType;
            AdminID = adminID;
            IsLoggedIn = true;

            // Generate and set session token for security
            SessionToken = SecurityHelper.GenerateSessionToken();

            // Set login time for session timeout validation
            LoginTime = DateTime.Now;

            // Set session timeout to 30 minutes
            HttpContext.Current.Session.Timeout = 30;
        }

        /// <summary>
        /// Validates session security including token and timeout
        /// </summary>
        /// <returns>True if session is valid and secure</returns>
        private static bool ValidateSessionSecurity()
        {
            try
            {
                // Check if session token exists and is valid format
                string token = SessionToken;
                if (string.IsNullOrEmpty(token) || !SecurityHelper.IsValidSessionToken(token))
                {
                    ClearSession();
                    return false;
                }

                // Check session timeout (30 minutes default)
                DateTime? loginTime = LoginTime;
                if (loginTime.HasValue)
                {
                    TimeSpan sessionAge = DateTime.Now - loginTime.Value;
                    if (sessionAge.TotalMinutes > 30) // 30 minutes timeout
                    {
                        ClearSession();
                        return false;
                    }
                }

                // Check if essential session data exists
                if (string.IsNullOrEmpty(UserID) || string.IsNullOrEmpty(UserType))
                {
                    ClearSession();
                    return false;
                }

                return true;
            }
            catch
            {
                ClearSession();
                return false;
            }
        }

        /// <summary>
        /// Updates session timeout - call this on user activity
        /// </summary>
        public static void RefreshSession()
        {
            if (IsLoggedIn)
            {
                LoginTime = DateTime.Now;
            }
        }

        /// <summary>
        /// Clears session safely for registration/login pages
        /// </summary>
        public static void ClearSessionForAuth()
        {
            try
            {
                if (HttpContext.Current?.Session != null)
                {
                    HttpContext.Current.Session.Clear();
                    HttpContext.Current.Session.Abandon();
                }
            }
            catch
            {
                // Silent fail for auth pages
            }
        }

        /// <summary>
        /// Check if session exists without validation (for registration pages)
        /// </summary>
        public static bool HasActiveSession
        {
            get
            {
                try
                {
                    return HttpContext.Current?.Session?[IS_LOGGED_IN] != null;
                }
                catch
                {
                    return false;
                }
            }
        }
    }
}
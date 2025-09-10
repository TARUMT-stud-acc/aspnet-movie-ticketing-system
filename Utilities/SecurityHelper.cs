using System;
using System.Security.Cryptography;
using System.Text;
using System.Web.Security;

namespace MovieTicketingSystem.Utilities
{
    public static class SecurityHelper
    {
        // Salt for password hashing (in production, use a configurable salt)
        private static readonly string PASSWORD_SALT = "CinemaHub2024!@#";

        /// <summary>
        /// Encrypts password using SHA256 with salt
        /// </summary>
        /// <param name="password">Plain text password</param>
        /// <returns>Encrypted password</returns>
        public static string EncryptPassword(string password)
        {
            if (string.IsNullOrEmpty(password))
                return string.Empty;

            // Combine password with salt
            string saltedPassword = password + PASSWORD_SALT;

            // Create SHA256 hash
            using (SHA256 sha256Hash = SHA256.Create())
            {
                byte[] bytes = sha256Hash.ComputeHash(Encoding.UTF8.GetBytes(saltedPassword));

                // Convert byte array to hex string
                StringBuilder builder = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    builder.Append(bytes[i].ToString("x2"));
                }
                return builder.ToString();
            }
        }

        /// <summary>
        /// Validates password by comparing encrypted versions
        /// </summary>
        /// <param name="inputPassword">User input password</param>
        /// <param name="storedPassword">Stored encrypted password</param>
        /// <returns>True if passwords match</returns>
        public static bool ValidatePassword(string inputPassword, string storedPassword)
        {
            if (string.IsNullOrEmpty(inputPassword) || string.IsNullOrEmpty(storedPassword))
                return false;

            string encryptedInput = EncryptPassword(inputPassword);
            return encryptedInput.Equals(storedPassword, StringComparison.OrdinalIgnoreCase);
        }

        /// <summary>
        /// Generates secure session token
        /// </summary>
        /// <returns>Secure session token</returns>
        public static string GenerateSessionToken()
        {
            using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
            {
                byte[] bytes = new byte[32];
                rng.GetBytes(bytes);
                return Convert.ToBase64String(bytes);
            }
        }

        /// <summary>
        /// Validates session token format
        /// </summary>
        /// <param name="token">Session token to validate</param>
        /// <returns>True if token format is valid</returns>
        public static bool IsValidSessionToken(string token)
        {
            if (string.IsNullOrEmpty(token))
                return false;

            try
            {
                byte[] bytes = Convert.FromBase64String(token);
                return bytes.Length == 32;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Sanitizes input to prevent SQL injection
        /// </summary>
        /// <param name="input">User input</param>
        /// <returns>Sanitized input</returns>
        public static string SanitizeInput(string input)
        {
            if (string.IsNullOrEmpty(input))
                return string.Empty;

            // Remove potentially dangerous characters
            return input.Replace("'", "''")
                       .Replace("--", "")
                       .Replace("/*", "")
                       .Replace("*/", "")
                       .Replace("xp_", "")
                       .Replace("sp_", "")
                       .Trim();
        }

        /// <summary>
        /// Validates email format
        /// </summary>
        /// <param name="email">Email to validate</param>
        /// <returns>True if email format is valid</returns>
        public static bool IsValidEmail(string email)
        {
            try
            {
                var addr = new System.Net.Mail.MailAddress(email);
                return addr.Address == email;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Checks password strength
        /// </summary>
        /// <param name="password">Password to check</param>
        /// <returns>Password strength message</returns>
        public static string CheckPasswordStrength(string password)
        {
            if (string.IsNullOrEmpty(password))
                return "Password cannot be empty";

            if (password.Length < 6)
                return "Password must be at least 6 characters long";

            bool hasUpper = false, hasLower = false, hasDigit = false, hasSpecial = false;

            foreach (char c in password)
            {
                if (char.IsUpper(c)) hasUpper = true;
                else if (char.IsLower(c)) hasLower = true;
                else if (char.IsDigit(c)) hasDigit = true;
                else if (!char.IsLetterOrDigit(c)) hasSpecial = true;
            }

            if (hasUpper && hasLower && hasDigit && hasSpecial)
                return "Strong";
            else if ((hasUpper || hasLower) && hasDigit)
                return "Medium";
            else
                return "Weak - Consider adding uppercase, lowercase, numbers, and special characters";
        }
    }
}
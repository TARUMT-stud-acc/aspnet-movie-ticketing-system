using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Script.Serialization;
using System.IO;

namespace MovieTicketingSystem
{
    public partial class TicketHistory : System.Web.UI.Page
    {
        private static readonly string connectionString = ConfigurationManager.ConnectionStrings["MovieTicketingDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    // Page initialization if needed
                }
            }
            catch (Exception ex)
            {
                LogError("Page_Load", ex);
                Session["ErrorMessage"] = "Sorry, we are unable to load the ticket history page right now. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        // Page-level error handling
        protected void Page_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();

            if (ex != null)
            {
                LogError("Page_Error", ex);

                // Clear the error
                Server.ClearError();

                // Set session error message and redirect to error page
                Session["ErrorMessage"] = "A system error occurred. Please try again later.";
                Response.Redirect("~/error.aspx");
            }
        }

        [WebMethod]
        public static string GetTicketHistory(int page = 1, int pageSize = 5, string dateFrom = "", string dateTo = "", string cinema = "all", string hall = "all", string status = "all")
        {
            try
            {
                List<TicketHistoryItem> tickets = new List<TicketHistoryItem>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"
                    SELECT 
                        t.TicketID,
                        m.Title as MovieTitle,
                        c.Name as CinemaName,
                        h.HallName as Hall,
                        ss.SeatNo as Seats,
                        t.Type as TicketType,
                        st.ShowtimeDate,
                        b.TotalPrice,
                        b.Status,
                        b.BookingDate,
                        ISNULL(p.PaymentMethod, 'Not Paid') as PaymentMethod
                    FROM Ticket t
                    INNER JOIN Bookings b ON t.BookingID = b.BookingID
                    INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                    INNER JOIN Movies m ON st.MovieID = m.MovieID
                    INNER JOIN Halls h ON st.HallID = h.HallID
                    INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                    LEFT JOIN Payment p ON b.BookingID = p.BookingID
                    INNER JOIN SeatSchedule ss ON t.SeatID = ss.seatID
                    WHERE 1=1";

                    List<SqlParameter> parameters = new List<SqlParameter>();

                    // Apply filters
                    if (!string.IsNullOrEmpty(dateFrom))
                    {
                        query += " AND CAST(st.ShowtimeDate AS DATE) >= @dateFrom";
                        parameters.Add(new SqlParameter("@dateFrom", DateTime.Parse(dateFrom)));
                    }

                    if (!string.IsNullOrEmpty(dateTo))
                    {
                        query += " AND CAST(st.ShowtimeDate AS DATE) <= @dateTo";
                        parameters.Add(new SqlParameter("@dateTo", DateTime.Parse(dateTo)));
                    }

                    if (cinema != "all")
                    {
                        query += " AND c.CinemaID = @cinema";
                        parameters.Add(new SqlParameter("@cinema", int.Parse(cinema)));
                    }

                    if (hall != "all")
                    {
                        query += " AND h.HallID = @hall";
                        parameters.Add(new SqlParameter("@hall", int.Parse(hall)));
                    }

                    if (status != "all")
                    {
                        query += " AND b.Status = @status";
                        parameters.Add(new SqlParameter("@status", status));
                    }

                    query += @"
                ORDER BY t.TicketID ASC
                OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY";

                    parameters.Add(new SqlParameter("@offset", (page - 1) * pageSize));
                    parameters.Add(new SqlParameter("@pageSize", pageSize));

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddRange(parameters.ToArray());

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                tickets.Add(new TicketHistoryItem
                                {
                                    TicketID = reader["TicketID"].ToString(),
                                    MovieTitle = reader["MovieTitle"].ToString(),
                                    CinemaName = reader["CinemaName"].ToString(),
                                    Hall = reader["Hall"].ToString(),
                                    Seats = reader["Seats"].ToString(),
                                    TicketType = reader["TicketType"].ToString(),
                                    ShowtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]),
                                    TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                    Status = reader["Status"].ToString(),
                                    BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                    PaymentMethod = reader["PaymentMethod"].ToString()
                                });
                            }
                        }
                    }

                    // Get total count
                    string countQuery = @"
                SELECT COUNT(DISTINCT t.TicketID)
                FROM Ticket t
                INNER JOIN Bookings b ON t.BookingID = b.BookingID
                INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                INNER JOIN Movies m ON st.MovieID = m.MovieID
                INNER JOIN Halls h ON st.HallID = h.HallID
                INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                WHERE 1=1";

                    List<SqlParameter> countParameters = new List<SqlParameter>();

                    if (!string.IsNullOrEmpty(dateFrom))
                    {
                        countQuery += " AND CAST(st.ShowtimeDate AS DATE) >= @dateFrom";
                        countParameters.Add(new SqlParameter("@dateFrom", DateTime.Parse(dateFrom)));
                    }

                    if (!string.IsNullOrEmpty(dateTo))
                    {
                        countQuery += " AND CAST(st.ShowtimeDate AS DATE) <= @dateTo";
                        countParameters.Add(new SqlParameter("@dateTo", DateTime.Parse(dateTo)));
                    }

                    if (cinema != "all")
                    {
                        countQuery += " AND c.CinemaID = @cinema";
                        countParameters.Add(new SqlParameter("@cinema", int.Parse(cinema)));
                    }

                    if (hall != "all")
                    {
                        countQuery += " AND h.HallID = @hall";
                        countParameters.Add(new SqlParameter("@hall", int.Parse(hall)));
                    }

                    if (status != "all")
                    {
                        countQuery += " AND b.Status = @status";
                        countParameters.Add(new SqlParameter("@status", status));
                    }

                    int totalCount = 0;
                    using (SqlCommand countCmd = new SqlCommand(countQuery, conn))
                    {
                        countCmd.Parameters.AddRange(countParameters.ToArray());
                        totalCount = Convert.ToInt32(countCmd.ExecuteScalar());
                    }

                    var result = new
                    {
                        tickets = tickets,
                        totalCount = totalCount,
                        totalPages = (int)Math.Ceiling((double)totalCount / pageSize)
                    };

                    JavaScriptSerializer serializer = new JavaScriptSerializer();
                    return serializer.Serialize(result);
                }
            }
            catch (Exception ex)
            {
                LogError("GetTicketHistory", ex);
                JavaScriptSerializer serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { error = "Sorry, we are unable to load ticket history right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetTicketDetails(string ticketId)
        {
            JavaScriptSerializer serializer = new JavaScriptSerializer();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    string query = @"
                    SELECT 
                        t.TicketID,
                        m.Title as MovieTitle,
                        c.Name as CinemaName,
                        h.HallName as Hall,
                        ss.SeatNo as Seats,
                        t.Type as TicketType,
                        st.ShowtimeDate,
                        b.TotalPrice,
                        b.Status,
                        b.BookingDate,
                        ISNULL(p.PaymentMethod, 'Not Paid') as PaymentMethod
                    FROM Ticket t
                    INNER JOIN Bookings b ON t.BookingID = b.BookingID
                    INNER JOIN Showtimes st ON b.ShowtimeID = st.ShowtimeID
                    INNER JOIN Movies m ON st.MovieID = m.MovieID
                    INNER JOIN Halls h ON st.HallID = h.HallID
                    INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID
                    LEFT JOIN Payment p ON b.BookingID = p.BookingID
                    INNER JOIN SeatSchedule ss ON t.SeatID = ss.seatID
                    WHERE t.TicketID = @ticketId";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@ticketId", ticketId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                var ticket = new TicketHistoryItem
                                {
                                    TicketID = reader["TicketID"].ToString(),
                                    MovieTitle = reader["MovieTitle"].ToString(),
                                    CinemaName = reader["CinemaName"].ToString(),
                                    Hall = reader["Hall"].ToString(),
                                    Seats = reader["Seats"].ToString(),
                                    TicketType = reader["TicketType"].ToString(),
                                    ShowtimeDate = Convert.ToDateTime(reader["ShowtimeDate"]),
                                    TotalPrice = Convert.ToDecimal(reader["TotalPrice"]),
                                    Status = reader["Status"].ToString(),
                                    BookingDate = Convert.ToDateTime(reader["BookingDate"]),
                                    PaymentMethod = reader["PaymentMethod"].ToString()
                                };

                                return serializer.Serialize(ticket);
                            }
                        }
                    }
                }

                return serializer.Serialize(new { error = "Ticket not found" });
            }
            catch (Exception ex)
            {
                LogError("GetTicketDetails", ex);
                return serializer.Serialize(new { error = "Sorry, we are unable to load ticket details right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetHallOptions()
        {
            try
            {
                List<HallOption> halls = new List<HallOption>();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"
                    SELECT h.HallID, h.HallName, c.Name as CinemaName 
                    FROM Halls h 
                    INNER JOIN Cinemas c ON h.CinemaID = c.CinemaID 
                    ORDER BY c.Name, h.HallName";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                halls.Add(new HallOption
                                {
                                    HallID = Convert.ToInt32(reader["HallID"]),
                                    HallName = reader["HallName"].ToString() + " (" + reader["CinemaName"].ToString() + ")"
                                });
                            }
                        }
                    }
                }

                JavaScriptSerializer serializer = new JavaScriptSerializer();
                return serializer.Serialize(halls);
            }
            catch (Exception ex)
            {
                LogError("GetHallOptions", ex);
                JavaScriptSerializer serializer = new JavaScriptSerializer();
                return serializer.Serialize(new { error = "Sorry, we are unable to load hall options right now. Please try again later." });
            }
        }

        [WebMethod]
        public static string GetCinemaOptions()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = "SELECT CinemaID, Name as CinemaName FROM Cinemas ORDER BY Name";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            string result = "[";
                            bool first = true;

                            while (reader.Read())
                            {
                                if (!first) result += ",";
                                result += "{";
                                result += "\"CinemaID\":" + reader["CinemaID"].ToString() + ",";
                                result += "\"CinemaName\":\"" + reader["CinemaName"].ToString().Replace("\"", "\\\"") + "\"";
                                result += "}";
                                first = false;
                            }

                            result += "]";
                            return result;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetCinemaOptions", ex);
                return "{\"error\":\"Sorry, we are unable to load cinema options right now. Please try again later.\"}";
            }
        }

        [WebMethod]
        public static string GetHallsByCinema(string cinemaId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = "SELECT HallID, HallName FROM Halls WHERE CinemaID = @cinemaId ORDER BY HallName";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@cinemaId", int.Parse(cinemaId));

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            string result = "[";
                            bool first = true;

                            while (reader.Read())
                            {
                                if (!first) result += ",";
                                result += "{";
                                result += "\"HallID\":" + reader["HallID"].ToString() + ",";
                                result += "\"HallName\":\"" + reader["HallName"].ToString().Replace("\"", "\\\"") + "\"";
                                result += "}";
                                first = false;
                            }

                            result += "]";
                            return result;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogError("GetHallsByCinema", ex);
                return "{\"error\":\"Sorry, we are unable to load halls for this cinema right now. Please try again later.\"}";
            }
        }

        public class TicketHistoryItem
        {
            public string TicketID { get; set; }
            public string MovieTitle { get; set; }
            public string CinemaName { get; set; }
            public string Hall { get; set; }
            public string Seats { get; set; }
            public string TicketType { get; set; }
            public DateTime ShowtimeDate { get; set; }
            public decimal TotalPrice { get; set; }
            public string Status { get; set; }
            public DateTime BookingDate { get; set; }
            public string PaymentMethod { get; set; }
        }

        public class CinemaOption
        {
            public int CinemaID { get; set; }
            public string CinemaName { get; set; }
        }

        public class HallOption
        {
            public int HallID { get; set; }
            public string HallName { get; set; }
        }

        public static void LogError(string method, Exception ex)
        {
            try
            {
                var logPath = HttpContext.Current?.Server?.MapPath("~/Logs/");
                if (!string.IsNullOrEmpty(logPath))
                {
                    if (!Directory.Exists(logPath))
                        Directory.CreateDirectory(logPath);

                    var errorFile = Path.Combine(logPath, $"tickethistory_errors_{DateTime.Now:yyyy-MM-dd}.log");
                    var errorMessage = $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} - ERROR in {method}: {ex.Message}";

                    if (ex.InnerException != null)
                        errorMessage += $" | Inner: {ex.InnerException.Message}";

                    errorMessage += $" | IP: {HttpContext.Current?.Request?.UserHostAddress}";

                    File.AppendAllText(errorFile, errorMessage + Environment.NewLine);
                }

                System.Diagnostics.Debug.WriteLine($"Error in {method}: {ex.Message}");
            }
            catch
            {
                System.Diagnostics.Debug.WriteLine($"Critical Error - Failed to log error in {method}: {ex.Message}");
            }
        }
    }
}
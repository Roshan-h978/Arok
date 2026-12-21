using System;
using System.Collections.Generic;
using System.Globalization;
using System.Web;
using System.Web.UI.WebControls;

/// <summary>Shared presentation helpers used by pages, user controls and data-binding expressions.</summary>
public static class Ui
{
    private static readonly CultureInfo Inv = CultureInfo.InvariantCulture;

    public static string Money(object value)
    {
        decimal amount = (value == null || value == DBNull.Value) ? 0m : Convert.ToDecimal(value);
        return "Rs " + amount.ToString("N2", Inv);
    }

    public static string Date(object value)
    {
        if (value == null || value == DBNull.Value) return string.Empty;
        return Convert.ToDateTime(value).ToString("dd MMM yyyy", Inv);
    }

    public static string DateTimeText(object value)
    {
        if (value == null || value == DBNull.Value) return string.Empty;
        return Convert.ToDateTime(value).ToString("dd MMM yyyy, h:mm tt", Inv);
    }

    /// <summary>Friendly text for the four order statuses stored in the database.</summary>
    public static string StatusText(object status)
    {
        switch (Convert.ToString(status))
        {
            case "Pending": return "Pending";
            case "Delivery": return "Out for delivery";
            case "Delivered": return "Delivered";
            case "Cancelled": return "Cancelled";
            default: return Convert.ToString(status);
        }
    }

    public static string StatusCss(object status)
    {
        return "badge badge-" + Convert.ToString(status).ToLowerInvariant();
    }

    /// <summary>Resolves a stored image path (e.g. images/products/x.jpg) to a URL.</summary>
    public static string Img(object path)
    {
        string p = Convert.ToString(path);
        if (string.IsNullOrEmpty(p)) p = "images/products/placeholder.jpg";
        if (p.StartsWith("http", StringComparison.OrdinalIgnoreCase)) return p;
        return VirtualPathUtility.ToAbsolute("~/" + p.TrimStart('~', '/'));
    }

    public static string ProductUrl(object productId)
    {
        return VirtualPathUtility.ToAbsolute("~/ProductDetails.aspx") + "?id=" + Convert.ToInt32(productId);
    }

    public static string Encode(object value)
    {
        return HttpUtility.HtmlEncode(Convert.ToString(value));
    }

    public static string Truncate(object value, int length)
    {
        string s = Convert.ToString(value);
        return s.Length <= length ? s : s.Substring(0, length).TrimEnd() + "...";
    }

    // ---------------- Shoe sizes ----------------

    public static int[] Sizes(string categoryName)
    {
        if (string.Equals(categoryName, "Kids", StringComparison.OrdinalIgnoreCase))
            return new int[] { 28, 29, 30, 31, 32, 33, 34, 35 };
        return new int[] { 38, 39, 40, 41, 42, 43, 44, 45 };
    }

    // ---------------- Loyalty badges (gamification) ----------------

    public static string BadgeName(int points)
    {
        if (points >= 150) return "Gold";
        if (points >= 50) return "Silver";
        return "Bronze";
    }

    /// <summary>Points needed for the next badge, or 0 when the member is already Gold.</summary>
    public static int PointsToNextBadge(int points)
    {
        if (points >= 150) return 0;
        if (points >= 50) return 150 - points;
        return 50 - points;
    }

    /// <summary>Progress (0-100) inside the current badge level.</summary>
    public static int BadgeProgress(int points)
    {
        if (points >= 150) return 100;
        if (points >= 50) return (points - 50) * 100 / 100;
        return points * 100 / 50;
    }

    // ---------------- Flash messages (shown once by Site.master) ----------------

    public static void Flash(string message, string type)
    {
        HttpContext.Current.Session["FlashMessage"] = message;
        HttpContext.Current.Session["FlashType"] = type; // success | error | info
    }

    public static string TakeFlash(out string type)
    {
        type = "info";
        if (HttpContext.Current.Session == null) return null;
        string message = HttpContext.Current.Session["FlashMessage"] as string;
        if (message != null)
        {
            type = (HttpContext.Current.Session["FlashType"] as string) ?? "info";
            HttpContext.Current.Session.Remove("FlashMessage");
            HttpContext.Current.Session.Remove("FlashType");
        }
        return message;
    }

    /// <summary>Message shown on the current response (no redirect).</summary>
    public static void Notify(string message, string type)
    {
        HttpContext.Current.Items["NoticeMessage"] = message;
        HttpContext.Current.Items["NoticeType"] = type;
    }

    public static string TakeNotice(out string type)
    {
        type = (HttpContext.Current.Items["NoticeType"] as string) ?? "info";
        return HttpContext.Current.Items["NoticeMessage"] as string;
    }

    /// <summary>Asks the page to play the (optional, off by default) add-to-cart sound.</summary>
    public static void PlayCartSound()
    {
        HttpContext.Current.Items["NoticeSound"] = "cart";
    }

    public static string TakeSound()
    {
        return (HttpContext.Current.Items["NoticeSound"] as string) ?? string.Empty;
    }

    // ---------------- Recently viewed products (cookie, personalisation) ----------------

    private const string RecentCookie = "arok_recent";

    public static void AddRecentlyViewed(int productId)
    {
        List<int> ids = GetRecentlyViewed();
        ids.Remove(productId);
        ids.Insert(0, productId);
        if (ids.Count > 8) ids.RemoveRange(8, ids.Count - 8);

        List<string> parts = new List<string>();
        foreach (int id in ids) parts.Add(id.ToString(Inv));
        HttpCookie cookie = new HttpCookie(RecentCookie, string.Join("-", parts.ToArray()));
        cookie.Expires = DateTime.Now.AddDays(30);
        cookie.HttpOnly = true;
        HttpContext.Current.Response.Cookies.Set(cookie);
    }

    public static List<int> GetRecentlyViewed()
    {
        List<int> ids = new List<int>();
        HttpCookie cookie = HttpContext.Current.Request.Cookies[RecentCookie];
        if (cookie == null || string.IsNullOrEmpty(cookie.Value)) return ids;
        foreach (string part in cookie.Value.Split('-'))
        {
            int id;
            if (int.TryParse(part, out id) && id > 0 && !ids.Contains(id)) ids.Add(id);
        }
        return ids;
    }

    /// <summary>The innermost exception message (ObjectDataSource wraps repository errors).</summary>
    public static string ErrorMessage(Exception ex)
    {
        while (ex.InnerException != null) ex = ex.InnerException;
        if (ex is System.Data.SqlClient.SqlException)
            return "The database rejected this change. Please check the values and try again.";
        return ex.Message;
    }

    // ---------------- GridView on small screens ----------------

    /// <summary>
    /// Adds a data-label attribute to every cell (taken from the header text) and a proper &lt;thead&gt;,
    /// so the CSS can show each row as a card on phones instead of a wide table.
    /// </summary>
    public static void MakeResponsive(GridView grid)
    {
        if (grid.HeaderRow == null) return;
        grid.HeaderRow.TableSection = TableRowSection.TableHeader;
        for (int i = 0; i < grid.Columns.Count; i++)
        {
            string label = grid.Columns[i].HeaderText;
            foreach (GridViewRow row in grid.Rows)
            {
                if (i < row.Cells.Count) row.Cells[i].Attributes["data-label"] = label;
            }
        }
    }
}

using System;
using System.Security.Cryptography;
using System.Security.Principal;
using System.Text;
using System.Web;
using System.Web.Security;

/// <summary>Salted SHA-256 password hashing. Plain-text passwords are never stored.</summary>
public static class PasswordHasher
{
    public static string CreateSalt()
    {
        byte[] bytes = new byte[16];
        using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
        {
            rng.GetBytes(bytes);
        }
        return Convert.ToBase64String(bytes);
    }

    public static string Hash(string password, string salt)
    {
        using (SHA256 sha = SHA256.Create())
        {
            byte[] hash = sha.ComputeHash(Encoding.UTF8.GetBytes(salt + password));
            return Convert.ToBase64String(hash);
        }
    }

    public static bool Verify(string password, string salt, string expectedHash)
    {
        string actual = Hash(password, salt);
        if (actual.Length != expectedHash.Length) return false;
        int diff = 0;
        for (int i = 0; i < actual.Length; i++) diff |= actual[i] ^ expectedHash[i]; // constant-time compare
        return diff == 0;
    }
}

/// <summary>
/// Forms authentication helper. The ticket's UserData holds "UserId|Role|FullName";
/// Global.asax turns it into a GenericPrincipal so User.IsInRole("Admin") and the
/// role rules in the folder Web.config files work.
/// </summary>
public static class Auth
{
    public static void SignIn(int userId, string email, string fullName, string role, bool remember)
    {
        DateTime now = DateTime.Now;
        DateTime expires = remember ? now.AddDays(7) : now.Add(FormsAuthentication.Timeout);
        FormsAuthenticationTicket ticket = new FormsAuthenticationTicket(
            1, email, now, expires, remember, userId + "|" + role + "|" + fullName, FormsAuthentication.FormsCookiePath);

        HttpCookie cookie = new HttpCookie(FormsAuthentication.FormsCookieName, FormsAuthentication.Encrypt(ticket));
        cookie.HttpOnly = true;
        cookie.Path = FormsAuthentication.FormsCookiePath;
        if (remember) cookie.Expires = expires;
        HttpContext.Current.Response.Cookies.Add(cookie);
    }

    /// <summary>Re-issues the ticket after the member changes their name, keeping "remember me".</summary>
    public static void Refresh(string fullName)
    {
        FormsIdentity identity = HttpContext.Current.User.Identity as FormsIdentity;
        if (identity == null) return;
        SignIn(UserId, Email, fullName, Part(identity.Ticket.UserData, 1), identity.Ticket.IsPersistent);
    }

    public static void SignOut()
    {
        FormsAuthentication.SignOut();
        if (HttpContext.Current.Session != null) HttpContext.Current.Session.Abandon();
    }

    /// <summary>Called from Global.asax on every authenticated request.</summary>
    public static void AttachRoles(HttpContext context)
    {
        if (context.User == null || !context.User.Identity.IsAuthenticated) return;
        FormsIdentity identity = context.User.Identity as FormsIdentity;
        if (identity == null) return;
        string role = Part(identity.Ticket.UserData, 1);
        context.User = new GenericPrincipal(identity, new string[] { role });
    }

    public static bool IsLoggedIn
    {
        get { return HttpContext.Current.User != null && HttpContext.Current.User.Identity.IsAuthenticated; }
    }

    public static bool IsAdmin
    {
        get { return IsLoggedIn && HttpContext.Current.User.IsInRole("Admin"); }
    }

    public static int UserId
    {
        get
        {
            int id;
            return int.TryParse(Part(UserData, 0), out id) ? id : 0;
        }
    }

    public static string FullName
    {
        get { return Part(UserData, 2); }
    }

    public static string Email
    {
        get { return IsLoggedIn ? HttpContext.Current.User.Identity.Name : string.Empty; }
    }

    private static string UserData
    {
        get
        {
            if (!IsLoggedIn) return string.Empty;
            FormsIdentity identity = HttpContext.Current.User.Identity as FormsIdentity;
            return identity == null ? string.Empty : identity.Ticket.UserData;
        }
    }

    private static string Part(string data, int index)
    {
        if (string.IsNullOrEmpty(data)) return string.Empty;
        string[] parts = data.Split(new char[] { '|' }, 3);
        return parts.Length > index ? parts[index] : string.Empty;
    }
}

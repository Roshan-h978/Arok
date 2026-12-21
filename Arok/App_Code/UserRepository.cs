using System;
using System.ComponentModel;
using System.Configuration;
using System.Data;
using System.Text.RegularExpressions;

/// <summary>Data access for Users: registration, login, profile and admin management.</summary>
[DataObject(true)]
public static class UserRepository
{
    public static DataRow GetByEmail(string email)
    {
        return Db.QueryRow("SELECT * FROM Users WHERE Email = @e", Db.P("@e", email.Trim()));
    }

    public static DataRow GetById(int userId)
    {
        return Db.QueryRow("SELECT * FROM Users WHERE UserId = @id", Db.P("@id", userId));
    }

    public static bool EmailExists(string email)
    {
        return Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Email = @e", Db.P("@e", email.Trim()))) > 0;
    }

    /// <summary>Creates a customer (Member) account and returns the new UserId.</summary>
    public static int Register(string fullName, string email, string phone, string address, string password)
    {
        string salt = PasswordHasher.CreateSalt();
        return Convert.ToInt32(Db.Scalar(
            "INSERT INTO Users (Email, FullName, PasswordHash, Salt, Phone, Address, Role, Points, IsActive) " +
            "VALUES (@e, @n, @h, @s, @p, @a, 'Member', 0, 1); SELECT CAST(SCOPE_IDENTITY() AS INT);",
            Db.P("@e", email.Trim()), Db.P("@n", fullName.Trim()), Db.P("@h", PasswordHasher.Hash(password, salt)),
            Db.P("@s", salt), Db.P("@p", phone.Trim()), Db.P("@a", address.Trim())));
    }

    /// <summary>
    /// Makes the AdminEmail account in Web.config the store administrator. It is created with
    /// AdminPassword if missing. If someone registered that e-mail as a normal account, it is turned
    /// into the Admin and its password is reset to AdminPassword, so they cannot keep using it.
    /// An account that is already the Admin keeps the password it has (it may have been changed).
    /// </summary>
    public static void EnsureAdmin()
    {
        string email = ConfigurationManager.AppSettings["AdminEmail"];
        string password = ConfigurationManager.AppSettings["AdminPassword"];
        string name = ConfigurationManager.AppSettings["AdminName"];
        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrEmpty(password)) return;
        if (string.IsNullOrWhiteSpace(name)) name = "Administrator";

        string salt = PasswordHasher.CreateSalt();
        Db.Execute(
            "IF NOT EXISTS (SELECT 1 FROM Users WITH (UPDLOCK, HOLDLOCK) WHERE Email = @e) " +
            "  INSERT INTO Users (Email, FullName, PasswordHash, Salt, Role, Points, IsActive) VALUES (@e, @n, @h, @s, 'Admin', 0, 1); " +
            "ELSE " +
            "  UPDATE Users SET Role = 'Admin', IsActive = 1, PasswordHash = @h, Salt = @s " +
            "  WHERE Email = @e AND (Role <> 'Admin' OR IsActive = 0);",
            Db.P("@e", email.Trim().ToLowerInvariant()), Db.P("@n", name.Trim()),
            Db.P("@h", PasswordHasher.Hash(password, salt)), Db.P("@s", salt));
    }

    public static void UpdateProfile(int userId, string fullName, string phone, string address)
    {
        Db.Execute("UPDATE Users SET FullName = @n, Phone = @p, Address = @a WHERE UserId = @id",
                   Db.P("@n", fullName.Trim()), Db.P("@p", phone.Trim()), Db.P("@a", address.Trim()), Db.P("@id", userId));
    }

    public static void ChangePassword(int userId, string newPassword)
    {
        string salt = PasswordHasher.CreateSalt();
        Db.Execute("UPDATE Users SET PasswordHash = @h, Salt = @s WHERE UserId = @id",
                   Db.P("@h", PasswordHasher.Hash(newPassword, salt)), Db.P("@s", salt), Db.P("@id", userId));
    }

    public static int CountMembers()
    {
        return Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Role = 'Member' AND IsActive = 1"));
    }

    // ---------------- Admin: Manage Users (Read / Update / Delete) ----------------

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetAll(string search)
    {
        string sql = "SELECT u.UserId, u.FullName, u.Email, u.Phone, u.Address, u.Role, u.Points, u.IsActive, u.CreatedAt, " +
                     "(SELECT COUNT(*) FROM Orders o WHERE o.UserId = u.UserId) AS OrderCount FROM Users u";
        if (!string.IsNullOrWhiteSpace(search))
            return Db.Query(sql + " WHERE u.FullName LIKE @s OR u.Email LIKE @s ORDER BY u.UserId", Db.P("@s", "%" + search.Trim() + "%"));
        return Db.Query(sql + " ORDER BY u.UserId");
    }

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetDetails(int userId)
    {
        return Db.Query("SELECT u.UserId, u.FullName, u.Email, u.Phone, u.Address, u.Role, u.Points, u.IsActive, u.CreatedAt, " +
                        "(SELECT COUNT(*) FROM Orders o WHERE o.UserId = u.UserId) AS OrderCount, " +
                        "(SELECT ISNULL(SUM(o.TotalAmount), 0) FROM Orders o WHERE o.UserId = u.UserId AND o.Status <> 'Cancelled') AS TotalSpent " +
                        "FROM Users u WHERE u.UserId = @id", Db.P("@id", userId));
    }

    [DataObjectMethod(DataObjectMethodType.Update)]
    public static void AdminUpdate(int UserId, string FullName, string Phone, string Role, int Points, bool IsActive)
    {
        string name = FullName == null ? string.Empty : FullName.Trim();
        string phone = Phone == null ? string.Empty : Phone.Trim();
        if (!Regex.IsMatch(name, @"^[A-Za-z][A-Za-z .'-]{1,99}$"))
            throw new ApplicationException("Enter a valid full name using 2 to 100 letters, spaces, dots, apostrophes or hyphens.");
        if (phone.Length > 0 && !Regex.IsMatch(phone, @"^\+?[0-9]{9,14}$"))
            throw new ApplicationException("Phone numbers must contain 9 to 14 digits, with an optional + at the start.");
        if (Role != "Admin" && Role != "Member") throw new ApplicationException("Role must be Admin or Member.");
        if (Points < 0 || Points > 1000000) throw new ApplicationException("Points must be between 0 and 1,000,000.");
        if (UserId == Auth.UserId && (!IsActive || Role != "Admin"))
            throw new ApplicationException("You cannot deactivate or demote your own admin account.");

        Db.Execute("UPDATE Users SET FullName = @n, Phone = @p, Role = @r, Points = @pts, IsActive = @act WHERE UserId = @id",
                   Db.P("@n", name), Db.P("@p", phone.Length == 0 ? null : phone), Db.P("@r", Role),
                   Db.P("@pts", Points), Db.P("@act", IsActive), Db.P("@id", UserId));
    }

    /// <summary>Users with orders or ratings are deactivated instead of deleted to keep sales history.
    /// Returns 1 = deleted, 2 = deactivated.</summary>
    [DataObjectMethod(DataObjectMethodType.Delete)]
    public static int AdminDelete(int UserId)
    {
        if (UserId == Auth.UserId) throw new ApplicationException("You cannot delete your own admin account.");

        int history = Convert.ToInt32(Db.Scalar(
            "SELECT (SELECT COUNT(*) FROM Orders WHERE UserId = @id) + (SELECT COUNT(*) FROM Ratings WHERE UserId = @id)",
            Db.P("@id", UserId)));
        if (history > 0)
        {
            Db.Execute("UPDATE Users SET IsActive = 0 WHERE UserId = @id", Db.P("@id", UserId));
            return 2;
        }
        Db.Execute("DELETE FROM Users WHERE UserId = @id", Db.P("@id", UserId)); // cart + wishlist cascade
        return 1;
    }
}

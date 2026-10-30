using System;
using System.ComponentModel;
using System.Data;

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

    /// <summary>
    /// Creates an account and returns the new UserId. While the store has no administrator yet
    /// (a brand-new database), the first account to register becomes the Admin; everyone after is a Member.
    /// </summary>
    public static int Register(string fullName, string email, string phone, string address, string password, out string role)
    {
        string salt = PasswordHasher.CreateSalt();
        DataRow row = Db.QueryRow(
            "DECLARE @role NVARCHAR(10) = CASE WHEN EXISTS (SELECT 1 FROM Users WITH (UPDLOCK, HOLDLOCK) WHERE Role = 'Admin') THEN 'Member' ELSE 'Admin' END; " +
            "INSERT INTO Users (Email, FullName, PasswordHash, Salt, Phone, Address, Role, Points, IsActive) " +
            "VALUES (@e, @n, @h, @s, @p, @a, @role, 0, 1); SELECT CAST(SCOPE_IDENTITY() AS INT) AS UserId, @role AS Role;",
            Db.P("@e", email.Trim()), Db.P("@n", fullName.Trim()), Db.P("@h", PasswordHasher.Hash(password, salt)),
            Db.P("@s", salt), Db.P("@p", phone.Trim()), Db.P("@a", address.Trim()));
        role = row["Role"].ToString();
        return Convert.ToInt32(row["UserId"]);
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
        if (Role != "Admin" && Role != "Member") throw new ApplicationException("Role must be Admin or Member.");
        if (Points < 0) throw new ApplicationException("Points cannot be negative.");
        if (UserId == Auth.UserId && (!IsActive || Role != "Admin"))
            throw new ApplicationException("You cannot deactivate or demote your own admin account.");

        Db.Execute("UPDATE Users SET FullName = @n, Phone = @p, Role = @r, Points = @pts, IsActive = @act WHERE UserId = @id",
                   Db.P("@n", FullName.Trim()), Db.P("@p", Phone == null ? null : Phone.Trim()), Db.P("@r", Role),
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

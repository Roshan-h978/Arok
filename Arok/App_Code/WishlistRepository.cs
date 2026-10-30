using System;
using System.Data;

/// <summary>Member wishlist (personalisation feature).</summary>
public static class WishlistRepository
{
    public static DataTable GetByUser(int userId)
    {
        return Db.Query(
            "SELECT w.WishlistId, w.AddedAt, p.ProductId, p.ProductName, p.Price, p.Stock, p.ImageUrl, p.Brand, c.CategoryName, " +
            "ISNULL((SELECT AVG(CAST(r.Stars AS DECIMAL(4,2))) FROM Ratings r WHERE r.ProductId = p.ProductId), 0) AS AvgRating, " +
            "(SELECT COUNT(*) FROM Ratings r WHERE r.ProductId = p.ProductId) AS RatingCount " +
            "FROM Wishlist w INNER JOIN Products p ON p.ProductId = w.ProductId INNER JOIN Categories c ON c.CategoryId = p.CategoryId " +
            "WHERE w.UserId = @u AND p.IsActive = 1 ORDER BY w.AddedAt DESC", Db.P("@u", userId));
    }

    public static bool Contains(int userId, int productId)
    {
        return Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Wishlist WHERE UserId = @u AND ProductId = @p",
                                         Db.P("@u", userId), Db.P("@p", productId))) > 0;
    }

    /// <summary>Adds or removes the product. Returns true when it is now in the wishlist.</summary>
    public static bool Toggle(int userId, int productId)
    {
        if (Contains(userId, productId))
        {
            Remove(userId, productId);
            return false;
        }
        Db.Execute("INSERT INTO Wishlist (UserId, ProductId) VALUES (@u, @p)", Db.P("@u", userId), Db.P("@p", productId));
        return true;
    }

    public static void Remove(int userId, int productId)
    {
        Db.Execute("DELETE FROM Wishlist WHERE UserId = @u AND ProductId = @p", Db.P("@u", userId), Db.P("@p", productId));
    }
}

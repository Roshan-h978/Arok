using System;
using System.ComponentModel;
using System.Data;

/// <summary>Customer ratings (1-5 stars) for products bought in delivered orders.</summary>
[DataObject(true)]
public static class RatingRepository
{
    public static DataTable GetByProduct(int productId)
    {
        return Db.Query(
            "SELECT r.Stars, r.Comment, r.CreatedAt, u.FullName FROM Ratings r INNER JOIN Users u ON u.UserId = r.UserId " +
            "WHERE r.ProductId = @p ORDER BY r.CreatedAt DESC", Db.P("@p", productId));
    }

    /// <summary>A member may rate a product once per delivered order that contains it.</summary>
    public static bool CanRate(int userId, int orderId, int productId, out string message)
    {
        DataRow row = Db.QueryRow(
            "SELECT o.Status, " +
            "(SELECT COUNT(*) FROM OrderItems oi WHERE oi.OrderId = o.OrderId AND oi.ProductId = @p) AS HasProduct, " +
            "(SELECT COUNT(*) FROM Ratings r WHERE r.OrderId = o.OrderId AND r.ProductId = @p AND r.UserId = @u) AS AlreadyRated " +
            "FROM Orders o WHERE o.OrderId = @o AND o.UserId = @u",
            Db.P("@p", productId), Db.P("@u", userId), Db.P("@o", orderId));

        if (row == null || Convert.ToInt32(row["HasProduct"]) == 0)
        {
            message = "This product is not part of one of your orders.";
            return false;
        }
        if (row["Status"].ToString() != OrderRepository.Delivered)
        {
            message = "You can rate this product once the order has been delivered.";
            return false;
        }
        if (Convert.ToInt32(row["AlreadyRated"]) > 0)
        {
            message = "You have already rated this product for this order. Thank you!";
            return false;
        }
        message = string.Empty;
        return true;
    }

    public static void Add(int userId, int orderId, int productId, int stars, string comment)
    {
        Db.Execute("INSERT INTO Ratings (UserId, ProductId, OrderId, Stars, Comment) VALUES (@u, @p, @o, @s, @c)",
                   Db.P("@u", userId), Db.P("@p", productId), Db.P("@o", orderId), Db.P("@s", stars),
                   Db.P("@c", string.IsNullOrWhiteSpace(comment) ? null : comment.Trim()));
    }

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetAll()
    {
        return Db.Query(
            "SELECT r.RatingId, r.OrderId, r.Stars, r.Comment, r.CreatedAt, p.ProductName, u.FullName " +
            "FROM Ratings r INNER JOIN Products p ON p.ProductId = r.ProductId INNER JOIN Users u ON u.UserId = r.UserId " +
            "ORDER BY r.CreatedAt DESC");
    }

    [DataObjectMethod(DataObjectMethodType.Delete)]
    public static void Delete(int RatingId)
    {
        Db.Execute("DELETE FROM Ratings WHERE RatingId = @id", Db.P("@id", RatingId));
    }

    public static decimal AverageAll()
    {
        object avg = Db.Scalar("SELECT AVG(CAST(Stars AS DECIMAL(4,2))) FROM Ratings");
        return avg == null ? 0m : Convert.ToDecimal(avg);
    }
}

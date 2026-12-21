using System;
using System.Data;

/// <summary>Shopping cart stored in the CartItems table (one row per product + size).</summary>
public static class CartRepository
{
    public const int MaxPerLine = 10;

    public static DataTable GetItems(int userId)
    {
        return Db.Query(
            "SELECT ci.CartItemId, ci.ProductId, ci.Size, ci.Quantity, p.ProductName, p.Brand, p.Price, p.ImageUrl, p.Stock, p.IsActive, " +
            "(p.Price * ci.Quantity) AS LineTotal " +
            "FROM CartItems ci INNER JOIN Products p ON p.ProductId = ci.ProductId " +
            "WHERE ci.UserId = @u ORDER BY ci.AddedAt", Db.P("@u", userId));
    }

    public static int Count(int userId)
    {
        object total = Db.Scalar("SELECT SUM(Quantity) FROM CartItems WHERE UserId = @u", Db.P("@u", userId));
        return total == null ? 0 : Convert.ToInt32(total);
    }

    public static decimal SubTotal(int userId)
    {
        object total = Db.Scalar("SELECT SUM(p.Price * ci.Quantity) FROM CartItems ci INNER JOIN Products p ON p.ProductId = ci.ProductId WHERE ci.UserId = @u",
                                 Db.P("@u", userId));
        return total == null ? 0m : Convert.ToDecimal(total);
    }

    /// <summary>Adds a product to the cart (or increases the quantity) after checking stock.</summary>
    public static bool Add(int userId, int productId, int size, int quantity, out string message)
    {
        if (quantity < 1 || quantity > MaxPerLine)
        {
            message = "Quantity must be between 1 and " + MaxPerLine + ".";
            return false;
        }
        if (size < 1)
        {
            message = "Please choose a valid shoe size.";
            return false;
        }

        DataRow product = Db.QueryRow("SELECT ProductName, Stock, IsActive FROM Products WHERE ProductId = @p", Db.P("@p", productId));
        if (product == null || !Convert.ToBoolean(product["IsActive"]))
        {
            message = "This product is no longer available.";
            return false;
        }

        int stock = Convert.ToInt32(product["Stock"]);
        int inCart = Convert.ToInt32(Db.Scalar("SELECT ISNULL(SUM(Quantity), 0) FROM CartItems WHERE UserId = @u AND ProductId = @p",
                                               Db.P("@u", userId), Db.P("@p", productId)));
        int sameLine = Convert.ToInt32(Db.Scalar("SELECT ISNULL(SUM(Quantity), 0) FROM CartItems WHERE UserId = @u AND ProductId = @p AND Size = @s",
                                                 Db.P("@u", userId), Db.P("@p", productId), Db.P("@s", size)));

        if (stock <= 0)
        {
            message = "Sorry, " + product["ProductName"] + " is out of stock.";
            return false;
        }
        if (inCart + quantity > stock)
        {
            message = "Only " + stock + " pair(s) in stock and you already have " + inCart + " in your cart.";
            return false;
        }
        if (sameLine + quantity > MaxPerLine)
        {
            message = "You can buy at most " + MaxPerLine + " pairs of the same size per order.";
            return false;
        }

        int updated = Db.Execute("UPDATE CartItems SET Quantity = Quantity + @q, AddedAt = GETDATE() WHERE UserId = @u AND ProductId = @p AND Size = @s",
                                 Db.P("@q", quantity), Db.P("@u", userId), Db.P("@p", productId), Db.P("@s", size));
        if (updated == 0)
        {
            Db.Execute("INSERT INTO CartItems (UserId, ProductId, Size, Quantity) VALUES (@u, @p, @s, @q)",
                       Db.P("@u", userId), Db.P("@p", productId), Db.P("@s", size), Db.P("@q", quantity));
        }
        message = product["ProductName"] + " (size " + size + ") was added to your cart.";
        return true;
    }

    /// <summary>Changes the quantity of one cart line, checking stock again.</summary>
    public static bool UpdateQuantity(int userId, int cartItemId, int quantity, out string message)
    {
        DataRow line = Db.QueryRow(
            "SELECT ci.ProductId, p.ProductName, p.Stock, p.IsActive, " +
            "(SELECT ISNULL(SUM(x.Quantity), 0) FROM CartItems x WHERE x.UserId = ci.UserId AND x.ProductId = ci.ProductId AND x.CartItemId <> ci.CartItemId) AS OtherQty " +
            "FROM CartItems ci INNER JOIN Products p ON p.ProductId = ci.ProductId WHERE ci.CartItemId = @id AND ci.UserId = @u",
            Db.P("@id", cartItemId), Db.P("@u", userId));

        if (line == null)
        {
            message = "That cart item was not found.";
            return false;
        }
        if (!Convert.ToBoolean(line["IsActive"]))
        {
            message = line["ProductName"] + " is no longer available. Remove it from your cart.";
            return false;
        }
        if (quantity < 1 || quantity > MaxPerLine)
        {
            message = "Quantity must be between 1 and " + MaxPerLine + ".";
            return false;
        }
        int available = Convert.ToInt32(line["Stock"]) - Convert.ToInt32(line["OtherQty"]);
        if (quantity > available)
        {
            message = "Only " + Math.Max(available, 0) + " more pair(s) of " + line["ProductName"] + " available.";
            return false;
        }

        Db.Execute("UPDATE CartItems SET Quantity = @q WHERE CartItemId = @id AND UserId = @u",
                   Db.P("@q", quantity), Db.P("@id", cartItemId), Db.P("@u", userId));
        message = "Cart updated.";
        return true;
    }

    public static void Remove(int userId, int cartItemId)
    {
        Db.Execute("DELETE FROM CartItems WHERE CartItemId = @id AND UserId = @u", Db.P("@id", cartItemId), Db.P("@u", userId));
    }
}

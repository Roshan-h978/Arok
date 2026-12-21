using System;
using System.Collections.Generic;
using System.Data;

/// <summary>Orders: checkout, purchase history, delivery status and admin reports.</summary>
public static class OrderRepository
{
    public const string Pending = "Pending";
    public const string Delivery = "Delivery";
    public const string Delivered = "Delivered";
    public const string Cancelled = "Cancelled";

    /// <summary>1 loyalty point for every Rs 10 spent.</summary>
    public static int PointsFor(decimal total)
    {
        return (int)Math.Floor(total / 10m);
    }

    /// <summary>
    /// Turns the member's cart into an order inside one transaction:
    /// create order, copy items with today's price, reduce stock, award points, clear cart.
    /// Returns the new OrderId, or 0 with an error message.
    /// </summary>
    public static int PlaceOrder(int userId, string recipient, string phone, string address,
                                 string paymentMethod, string couponCode, out string message)
    {
        message = string.Empty;
        int percent = 0;
        if (!string.IsNullOrEmpty(couponCode))
        {
            string couponMessage;
            percent = CouponRepository.Validate(couponCode, out couponMessage);
            if (percent == 0)
            {
                message = couponMessage;
                return 0;
            }
        }

        using (DbTransactionScope tx = Db.Begin())
        {
            DataTable items = tx.Query(
                "SELECT ci.ProductId, ci.Size, ci.Quantity, p.Price, p.Stock, p.ProductName, p.IsActive " +
                "FROM CartItems ci WITH (UPDLOCK, HOLDLOCK) INNER JOIN Products p ON p.ProductId = ci.ProductId WHERE ci.UserId = @u",
                Db.P("@u", userId));

            if (items.Rows.Count == 0)
            {
                message = "Your cart is empty.";
                return 0;
            }

            decimal subTotal = 0m;
            foreach (DataRow item in items.Rows)
            {
                if (!Convert.ToBoolean(item["IsActive"]))
                {
                    message = item["ProductName"] + " is no longer available. Please remove it from your cart.";
                    return 0;
                }
                subTotal += Convert.ToDecimal(item["Price"]) * Convert.ToInt32(item["Quantity"]);
            }

            decimal discount = CouponRepository.DiscountFor(subTotal, percent);
            decimal total = subTotal - discount;

            int orderId = Convert.ToInt32(tx.Scalar(
                "INSERT INTO Orders (UserId, SubTotal, Discount, TotalAmount, PaymentMethod, RecipientName, ContactPhone, ShippingAddress, CouponCode, Status) " +
                "VALUES (@u, @sub, @disc, @total, @pay, @name, @phone, @addr, @coupon, 'Pending'); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                Db.P("@u", userId), Db.P("@sub", subTotal), Db.P("@disc", discount), Db.P("@total", total),
                Db.P("@pay", paymentMethod), Db.P("@name", recipient.Trim()), Db.P("@phone", phone.Trim()),
                Db.P("@addr", address.Trim()), Db.P("@coupon", percent > 0 ? couponCode.Trim().ToUpperInvariant() : null)));

            foreach (DataRow item in items.Rows)
            {
                int qty = Convert.ToInt32(item["Quantity"]);
                // Conditional update: fails safely if someone else bought the last pairs meanwhile.
                int ok = tx.Execute("UPDATE Products SET Stock = Stock - @q WHERE ProductId = @p AND Stock >= @q",
                                    Db.P("@q", qty), Db.P("@p", item["ProductId"]));
                if (ok == 0)
                {
                    message = "Sorry, there is not enough stock left for " + item["ProductName"] + ". Please update your cart.";
                    tx.Rollback();
                    return 0;
                }
                tx.Execute("INSERT INTO OrderItems (OrderId, ProductId, Size, Quantity, UnitPrice) VALUES (@o, @p, @s, @q, @price)",
                           Db.P("@o", orderId), Db.P("@p", item["ProductId"]), Db.P("@s", item["Size"]),
                           Db.P("@q", qty), Db.P("@price", item["Price"]));
            }

            tx.Execute("UPDATE Users SET Points = Points + @pts WHERE UserId = @u", Db.P("@pts", PointsFor(total)), Db.P("@u", userId));
            tx.Execute("DELETE FROM CartItems WHERE UserId = @u", Db.P("@u", userId));
            tx.Commit();
            return orderId;
        }
    }

    public static DataTable GetByUser(int userId, string status)
    {
        string sql =
            "SELECT o.OrderId, o.OrderDate, o.TotalAmount, o.Status, o.StatusUpdatedAt, " +
            "(SELECT SUM(oi.Quantity) FROM OrderItems oi WHERE oi.OrderId = o.OrderId) AS ItemCount, " +
            "(SELECT TOP 1 p.ImageUrl FROM OrderItems oi INNER JOIN Products p ON p.ProductId = oi.ProductId WHERE oi.OrderId = o.OrderId ORDER BY oi.OrderItemId) AS FirstImage, " +
            "(SELECT TOP 1 p.ProductName FROM OrderItems oi INNER JOIN Products p ON p.ProductId = oi.ProductId WHERE oi.OrderId = o.OrderId ORDER BY oi.OrderItemId) AS FirstProduct " +
            "FROM Orders o WHERE o.UserId = @u";
        if (!string.IsNullOrEmpty(status))
            return Db.Query(sql + " AND o.Status = @s ORDER BY o.OrderDate DESC", Db.P("@u", userId), Db.P("@s", status));
        return Db.Query(sql + " ORDER BY o.OrderDate DESC", Db.P("@u", userId));
    }

    /// <summary>Single order with the customer's name and e-mail.</summary>
    public static DataRow GetById(int orderId)
    {
        return Db.QueryRow(
            "SELECT o.*, u.FullName, u.Email FROM Orders o INNER JOIN Users u ON u.UserId = o.UserId WHERE o.OrderId = @id",
            Db.P("@id", orderId));
    }

    public static DataTable GetItems(int orderId)
    {
        return Db.Query(
            "SELECT oi.OrderItemId, oi.OrderId, oi.ProductId, oi.Size, oi.Quantity, oi.UnitPrice, (oi.UnitPrice * oi.Quantity) AS LineTotal, " +
            "p.ProductName, p.ImageUrl, o.Status, " +
            "CASE WHEN EXISTS (SELECT 1 FROM Ratings r WHERE r.OrderId = oi.OrderId AND r.ProductId = oi.ProductId AND r.UserId = o.UserId) THEN 1 ELSE 0 END AS IsRated " +
            "FROM OrderItems oi INNER JOIN Products p ON p.ProductId = oi.ProductId INNER JOIN Orders o ON o.OrderId = oi.OrderId " +
            "WHERE oi.OrderId = @id ORDER BY oi.OrderItemId", Db.P("@id", orderId));
    }

    /// <summary>Status of one order for the live-tracking poller; null if the order is not the user's.</summary>
    public static string GetStatusForUser(int orderId, int userId)
    {
        object status = Db.Scalar("SELECT Status FROM Orders WHERE OrderId = @o AND UserId = @u", Db.P("@o", orderId), Db.P("@u", userId));
        return status == null ? null : status.ToString();
    }

    /// <summary>
    /// Cancels a Pending order, puts the shoes back in stock and removes the points earned.
    /// Pass the member's id to make sure members can only cancel their own orders; pass 0 for admin.
    /// </summary>
    public static bool Cancel(int orderId, int memberUserId, out string message)
    {
        using (DbTransactionScope tx = Db.Begin())
        {
            DataTable rows = tx.Query("SELECT UserId, Status, TotalAmount FROM Orders WHERE OrderId = @id", Db.P("@id", orderId));
            if (rows.Rows.Count == 0 || (memberUserId > 0 && Convert.ToInt32(rows.Rows[0]["UserId"]) != memberUserId))
            {
                message = "Order not found.";
                return false;
            }
            DataRow order = rows.Rows[0];
            if (order["Status"].ToString() != Pending)
            {
                message = "Only pending orders can be cancelled. This order is " + Ui.StatusText(order["Status"]) + ".";
                return false;
            }

            int changed = tx.Execute("UPDATE Orders SET Status = 'Cancelled', StatusUpdatedAt = GETDATE() WHERE OrderId = @id AND Status = 'Pending'",
                                     Db.P("@id", orderId));
            if (changed == 0)
            {
                message = "This order was changed by someone else. Refresh the page and try again.";
                tx.Rollback();
                return false;
            }

            DataTable items = tx.Query("SELECT ProductId, Quantity FROM OrderItems WHERE OrderId = @id", Db.P("@id", orderId));
            foreach (DataRow item in items.Rows)
            {
                tx.Execute("UPDATE Products SET Stock = Stock + @q WHERE ProductId = @p", Db.P("@q", item["Quantity"]), Db.P("@p", item["ProductId"]));
            }

            int points = PointsFor(Convert.ToDecimal(order["TotalAmount"]));
            tx.Execute("UPDATE Users SET Points = CASE WHEN Points >= @pts THEN Points - @pts ELSE 0 END WHERE UserId = @u",
                       Db.P("@pts", points), Db.P("@u", order["UserId"]));
            tx.Commit();
        }
        message = "Order #" + orderId + " has been cancelled and the items were returned to stock.";
        return true;
    }

    /// <summary>Admin moves an order forward: Pending -> Delivery -> Delivered.</summary>
    public static bool Advance(int orderId, out string newStatus, out string message)
    {
        newStatus = null;
        DataRow order = Db.QueryRow("SELECT Status FROM Orders WHERE OrderId = @id", Db.P("@id", orderId));
        if (order == null)
        {
            message = "Order not found.";
            return false;
        }

        string current = order["Status"].ToString();
        if (current == Pending) newStatus = Delivery;
        else if (current == Delivery) newStatus = Delivered;
        else
        {
            message = "Order #" + orderId + " is already " + Ui.StatusText(current) + ".";
            return false;
        }

        int changed = Db.Execute("UPDATE Orders SET Status = @new, StatusUpdatedAt = GETDATE() WHERE OrderId = @id AND Status = @old",
                                 Db.P("@new", newStatus), Db.P("@id", orderId), Db.P("@old", current));
        if (changed == 0)
        {
            message = "The order was changed by someone else. Please refresh.";
            return false;
        }
        message = "Order #" + orderId + " is now " + Ui.StatusText(newStatus) + ".";
        return true;
    }

    // ---------------- Admin ----------------

    public static DataTable GetAll(string status, string search)
    {
        List<System.Data.SqlClient.SqlParameter> ps = new List<System.Data.SqlClient.SqlParameter>();
        string sql =
            "SELECT o.OrderId, o.OrderDate, o.TotalAmount, o.Status, o.StatusUpdatedAt, o.PaymentMethod, u.FullName, u.Email, " +
            "(SELECT SUM(oi.Quantity) FROM OrderItems oi WHERE oi.OrderId = o.OrderId) AS ItemCount " +
            "FROM Orders o INNER JOIN Users u ON u.UserId = o.UserId WHERE 1 = 1";
        if (!string.IsNullOrEmpty(status))
        {
            sql += " AND o.Status = @s";
            ps.Add(Db.P("@s", status));
        }
        if (!string.IsNullOrWhiteSpace(search))
        {
            int id;
            if (int.TryParse(search.Trim().TrimStart('#'), out id))
            {
                sql += " AND o.OrderId = @id";
                ps.Add(Db.P("@id", id));
            }
            else
            {
                sql += " AND (u.FullName LIKE @q OR u.Email LIKE @q)";
                ps.Add(Db.P("@q", "%" + search.Trim() + "%"));
            }
        }
        return Db.Query(sql + " ORDER BY o.OrderDate DESC", ps.ToArray());
    }

    public static Dictionary<string, int> CountByStatus()
    {
        Dictionary<string, int> counts = new Dictionary<string, int>();
        counts[Pending] = 0; counts[Delivery] = 0; counts[Delivered] = 0; counts[Cancelled] = 0;
        foreach (DataRow row in Db.Query("SELECT Status, COUNT(*) AS Total FROM Orders GROUP BY Status").Rows)
        {
            counts[row["Status"].ToString()] = Convert.ToInt32(row["Total"]);
        }
        return counts;
    }

    public static decimal TotalSales()
    {
        object total = Db.Scalar("SELECT SUM(TotalAmount) FROM Orders WHERE Status <> 'Cancelled'");
        return total == null ? 0m : Convert.ToDecimal(total);
    }

    /// <summary>Sales for each of the last 7 days (including days with no sales).</summary>
    public static DataTable SalesLast7Days()
    {
        DataTable raw = Db.Query(
            "SELECT CAST(OrderDate AS DATE) AS SaleDay, SUM(TotalAmount) AS Total, COUNT(*) AS Orders FROM Orders " +
            "WHERE Status <> 'Cancelled' AND OrderDate >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)) " +
            "GROUP BY CAST(OrderDate AS DATE)");

        DataTable result = new DataTable();
        result.Columns.Add("Label", typeof(string));
        result.Columns.Add("Total", typeof(decimal));
        for (int i = 6; i >= 0; i--)
        {
            DateTime day = DateTime.Today.AddDays(-i);
            decimal total = 0m;
            foreach (DataRow row in raw.Rows)
            {
                if (Convert.ToDateTime(row["SaleDay"]).Date == day) total = Convert.ToDecimal(row["Total"]);
            }
            result.Rows.Add(day.ToString("ddd dd"), total);
        }
        return result;
    }

    public static DataTable SalesByCategory()
    {
        return Db.Query(
            "SELECT c.CategoryName, SUM(oi.UnitPrice * oi.Quantity) AS Total, SUM(oi.Quantity) AS Pairs " +
            "FROM OrderItems oi INNER JOIN Orders o ON o.OrderId = oi.OrderId " +
            "INNER JOIN Products p ON p.ProductId = oi.ProductId INNER JOIN Categories c ON c.CategoryId = p.CategoryId " +
            "WHERE o.Status <> 'Cancelled' GROUP BY c.CategoryName ORDER BY Total DESC");
    }

    public static DataTable Recent(int count)
    {
        return Db.Query(
            "SELECT TOP " + count + " o.OrderId, o.OrderDate, o.TotalAmount, o.Status, u.FullName " +
            "FROM Orders o INNER JOIN Users u ON u.UserId = o.UserId ORDER BY o.OrderDate DESC");
    }
}

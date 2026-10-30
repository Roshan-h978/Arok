using System;
using System.Data;

/// <summary>Discount coupons (customer retention feature).</summary>
public static class CouponRepository
{
    /// <summary>Checks a coupon code. Returns the discount percent, or 0 with a message when invalid.</summary>
    public static int Validate(string code, out string message)
    {
        message = string.Empty;
        if (string.IsNullOrWhiteSpace(code))
        {
            message = "Please enter a coupon code.";
            return 0;
        }

        DataRow row = Db.QueryRow("SELECT Code, DiscountPercent, ExpiryDate, IsActive FROM Coupons WHERE Code = @c",
                                  Db.P("@c", code.Trim().ToUpperInvariant()));
        if (row == null || !Convert.ToBoolean(row["IsActive"]))
        {
            message = "That coupon code is not valid.";
            return 0;
        }
        if (Convert.ToDateTime(row["ExpiryDate"]).Date < DateTime.Today)
        {
            message = "That coupon expired on " + Convert.ToDateTime(row["ExpiryDate"]).ToString("dd MMM yyyy") + ".";
            return 0;
        }

        int percent = Convert.ToInt32(row["DiscountPercent"]);
        message = row["Code"] + " applied: " + percent + "% off your order.";
        return percent;
    }

    public static decimal DiscountFor(decimal subTotal, int percent)
    {
        return Math.Round(subTotal * percent / 100m, 2, MidpointRounding.AwayFromZero);
    }
}

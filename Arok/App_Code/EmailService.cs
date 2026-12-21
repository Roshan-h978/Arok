using System;
using System.Configuration;
using System.Data;
using System.IO;
using System.Net.Mail;
using System.Text;
using System.Web;
using System.Web.Hosting;

/// <summary>
/// Sends order confirmation and delivery status e-mails (Payment Support module).
/// MailMode "Pickup" (default) saves each e-mail as an .eml file in App_Data\Emails so it works
/// on any PC without an SMTP account. MailMode "Smtp" sends through the &lt;smtp&gt; settings in Web.config.
/// Sending never stops checkout: failures are caught and reported as false.
/// </summary>
public static class EmailService
{
    public static bool Send(string to, string subject, string htmlBody)
    {
        try
        {
            string from = ConfigurationManager.AppSettings["MailFrom"] ?? "noreply@arok.com";
            using (MailMessage mail = new MailMessage())
            {
                mail.From = new MailAddress(from, "Arok Shoe Store");
                mail.To.Add(to);
                mail.Subject = subject;
                mail.IsBodyHtml = true;
                mail.Body = Layout(subject, htmlBody);

                using (SmtpClient client = new SmtpClient())
                {
                    if (!string.Equals(ConfigurationManager.AppSettings["MailMode"], "Smtp", StringComparison.OrdinalIgnoreCase))
                    {
                        string folder = HostingEnvironment.MapPath("~/App_Data/Emails");
                        Directory.CreateDirectory(folder);
                        client.DeliveryMethod = SmtpDeliveryMethod.SpecifiedPickupDirectory;
                        client.PickupDirectoryLocation = folder;
                        client.EnableSsl = false; // the Gmail <smtp> settings enable SSL, which pickup delivery rejects
                    }
                    client.Send(mail);
                }
            }
            return true;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Trace.WriteLine("Arok e-mail failed: " + ex.Message);
            return false;
        }
    }

    public static bool SendOrderConfirmation(int orderId)
    {
        DataRow order = OrderRepository.GetById(orderId);
        if (order == null) return false;

        StringBuilder sb = new StringBuilder();
        sb.Append("<p>Hi " + Enc(order["FullName"]) + ",</p>");
        bool cash = Convert.ToString(order["PaymentMethod"]).IndexOf("Cash", StringComparison.OrdinalIgnoreCase) >= 0;
        sb.Append("<p>Thank you for shopping with Arok. " + (cash ? "Please have the payment ready when your parcel arrives. Your" : "We have received your payment and your") +
                  " order <b>#" + orderId + "</b> is now <b>Pending</b>.</p>");
        sb.Append(ItemsTable(orderId, order));
        sb.Append("<p><b>Payment method:</b> " + Enc(order["PaymentMethod"]) + "<br/><b>Deliver to:</b> " + Enc(order["RecipientName"]) +
                  ", " + Enc(order["ContactPhone"]) + "<br/>" + Enc(order["ShippingAddress"]) + "</p>");
        sb.Append("<p>You earned <b>" + OrderRepository.PointsFor(Convert.ToDecimal(order["TotalAmount"])) + " loyalty points</b> with this order.</p>");
        sb.Append("<p>You can track your delivery any time from <i>My Orders</i>.</p>");
        return Send(order["Email"].ToString(), "Arok order #" + orderId + " confirmed", sb.ToString());
    }

    public static bool SendStatusUpdate(int orderId)
    {
        DataRow order = OrderRepository.GetById(orderId);
        if (order == null) return false;

        string status = order["Status"].ToString();
        string line;
        if (status == OrderRepository.Delivery) line = "Good news! Your order has been <b>sent out for delivery</b> and should arrive soon.";
        else if (status == OrderRepository.Delivered) line = "Your order has been <b>delivered</b>. We hope you love your new shoes. You can now rate them from <i>My Orders</i>.";
        else if (status == OrderRepository.Cancelled) line = "Your order has been <b>cancelled</b>. Any items have been returned to stock and no charge applies.";
        else line = "Your order status is now <b>" + Ui.StatusText(status) + "</b>.";

        string body = "<p>Hi " + Enc(order["FullName"]) + ",</p><p>" + line + "</p>" + ItemsTable(orderId, order);
        return Send(order["Email"].ToString(), "Arok order #" + orderId + ": " + Ui.StatusText(status), body);
    }

    public static bool SendWelcome(string email, string fullName)
    {
        return Send(email, "Welcome to Arok",
            "<p>Hi " + Enc(fullName) + ",</p><p>Your Arok account is ready. Sign in any time to browse the latest products and track your orders.</p>");
    }

    private static string ItemsTable(int orderId, DataRow order)
    {
        StringBuilder sb = new StringBuilder();
        sb.Append("<table cellpadding='6' cellspacing='0' style='border-collapse:collapse;width:100%;font-size:14px'>");
        sb.Append("<tr style='background:#f1f1f1'><th align='left'>Item</th><th>Size</th><th>Qty</th><th align='right'>Amount</th></tr>");
        foreach (DataRow item in OrderRepository.GetItems(orderId).Rows)
        {
            sb.Append("<tr style='border-bottom:1px solid #eee'><td>" + Enc(item["ProductName"]) + "</td><td align='center'>" + item["Size"] +
                      "</td><td align='center'>" + item["Quantity"] + "</td><td align='right'>" + Ui.Money(item["LineTotal"]) + "</td></tr>");
        }
        sb.Append("<tr><td colspan='3' align='right'>Subtotal</td><td align='right'>" + Ui.Money(order["SubTotal"]) + "</td></tr>");
        if (Convert.ToDecimal(order["Discount"]) > 0)
            sb.Append("<tr><td colspan='3' align='right'>Discount (" + Enc(order["CouponCode"]) + ")</td><td align='right'>- " + Ui.Money(order["Discount"]) + "</td></tr>");
        sb.Append("<tr><td colspan='3' align='right'><b>Total paid</b></td><td align='right'><b>" + Ui.Money(order["TotalAmount"]) + "</b></td></tr></table>");
        return sb.ToString();
    }

    private static string Layout(string title, string content)
    {
        return "<div style='font-family:Arial,sans-serif;max-width:560px;margin:auto;color:#15171c'>" +
               "<h2 style='background:#15171c;color:#fff;padding:14px 18px;margin:0'>AROK</h2>" +
               "<div style='padding:18px;border:1px solid #eee'><h3 style='margin-top:0'>" + Enc(title) + "</h3>" + content + "</div>" +
               "<p style='font-size:12px;color:#888;text-align:center'>Arok Shoe Store &middot; This is an automated message.</p></div>";
    }

    private static string Enc(object value)
    {
        return HttpUtility.HtmlEncode(value == null ? string.Empty : value.ToString());
    }
}

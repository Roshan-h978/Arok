using System;
using System.Data;
using System.Web.UI;

/// <summary>Payment confirmation page with the e-mail / notification status.</summary>
public partial class Member_OrderConfirmation : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        int orderId;
        int.TryParse(Request.QueryString["id"], out orderId);
        DataRow order = orderId > 0 ? OrderRepository.GetById(orderId) : null;

        if (order == null || Convert.ToInt32(order["UserId"]) != Auth.UserId)
        {
            pnlOrder.Visible = false;
            pnlNotFound.Visible = true;
            return;
        }

        decimal total = Convert.ToDecimal(order["TotalAmount"]);
        litOrderId.Text = orderId.ToString();
        litTotal.Text = Ui.Money(total);
        litPayment.Text = Ui.Encode(order["PaymentMethod"]);
        if (IsCashOnDelivery(order))
        {
            litHeading.Text = "Order placed";
            litAmountLabel.Text = "Pay on delivery";
        }
        litAddress.Text = Ui.Encode(order["RecipientName"]) + "<br/>" + Ui.Encode(order["ShippingAddress"]);
        litPoints.Text = OrderRepository.PointsFor(total).ToString();
        lnkTrack.NavigateUrl = "~/Member/TrackOrder.aspx?id=" + orderId;

        object emailed = Session["OrderEmailed_" + orderId];
        if (emailed == null || (bool)emailed)
            litMail.Text = "A confirmation e-mail has been sent to <strong>" + Ui.Encode(order["Email"]) + "</strong>.";
        else
            litMail.Text = "Your order is confirmed. (The confirmation e-mail could not be sent right now.)";
    }

    private static bool IsCashOnDelivery(DataRow order)
    {
        return Convert.ToString(order["PaymentMethod"]).IndexOf("Cash", StringComparison.OrdinalIgnoreCase) >= 0;
    }
}

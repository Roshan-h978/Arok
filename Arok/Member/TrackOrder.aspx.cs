using System;
using System.Data;
using System.Web.UI;

/// <summary>Product Delivery: order details, delivery timeline (live), cancel pending order, rate delivered items.</summary>
public partial class Member_TrackOrder : Page
{
    private int _orderId;
    protected string LiveUrl = string.Empty;
    protected string CurrentStatus = string.Empty;

    protected void Page_Load(object sender, EventArgs e)
    {
        int.TryParse(Request.QueryString["id"], out _orderId);
        DataRow order = _orderId > 0 ? OrderRepository.GetById(_orderId) : null;
        if (order == null || Convert.ToInt32(order["UserId"]) != Auth.UserId)
        {
            pnlOrder.Visible = false;
            pnlNotFound.Visible = true;
            return;
        }

        string status = order["Status"].ToString();
        CurrentStatus = status;
        LiveUrl = ResolveUrl("~/Member/OrderStatus.ashx") + "?id=" + _orderId;

        Page.Title = "Order #" + _orderId;
        litOrderId.Text = _orderId.ToString();
        litDate.Text = Ui.DateTimeText(order["OrderDate"]);
        lblStatus.Text = Ui.StatusText(status);
        lblStatus.CssClass = Ui.StatusCss(status);

        timeline.Status = status;
        timeline.OrderDate = Convert.ToDateTime(order["OrderDate"]);
        timeline.StatusUpdatedAt = Convert.ToDateTime(order["StatusUpdatedAt"]);
        pnlCancel.Visible = status == OrderRepository.Pending;

        DataTable items = OrderRepository.GetItems(_orderId);
        rptItems.DataSource = items;
        rptItems.DataBind();

        litSubtotal.Text = Ui.Money(order["SubTotal"]);
        pnlDiscount.Visible = Convert.ToDecimal(order["Discount"]) > 0;
        litCoupon.Text = Ui.Encode(order["CouponCode"]);
        litDiscount.Text = Ui.Money(order["Discount"]);
        litTotal.Text = Ui.Money(order["TotalAmount"]);
        litPayment.Text = Ui.Encode(order["PaymentMethod"]);
        litShipTo.Text = Ui.Encode(order["RecipientName"]) + "<br/>" + Ui.Encode(order["ContactPhone"]) + "<br/>" + Ui.Encode(order["ShippingAddress"]);
    }

    protected void btnCancel_Click(object sender, EventArgs e)
    {
        string message;
        if (OrderRepository.Cancel(_orderId, Auth.UserId, out message))
        {
            EmailService.SendStatusUpdate(_orderId);
            Ui.Flash(message, "success");
        }
        else
        {
            Ui.Flash(message, "error");
        }
        Response.Redirect("~/Member/TrackOrder.aspx?id=" + _orderId);
    }
}

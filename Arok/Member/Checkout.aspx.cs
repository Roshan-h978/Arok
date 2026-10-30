using System;
using System.Data;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Checkout and payment: shipping details, payment method, place order, confirmation e-mail.</summary>
public partial class Member_Checkout : Page
{
    private const string CardPayment = "Credit / Debit Card";

    protected void Page_Load(object sender, EventArgs e)
    {
        DataTable items = CartRepository.GetItems(Auth.UserId);
        if (items.Rows.Count == 0)
        {
            Ui.Flash("Your cart is empty. Add some shoes before checking out.", "info");
            Response.Redirect("~/Member/Cart.aspx");
            return;
        }

        rptItems.DataSource = items;
        rptItems.DataBind();
        ShowTotals(items);

        if (!IsPostBack)
        {
            DataRow user = UserRepository.GetById(Auth.UserId);
            txtName.Text = user["FullName"].ToString();
            txtPhone.Text = Convert.ToString(user["Phone"]);
            txtAddress.Text = Convert.ToString(user["Address"]);
        }
    }

    private void ShowTotals(DataTable items)
    {
        decimal subTotal = 0m;
        foreach (DataRow row in items.Rows) subTotal += Convert.ToDecimal(row["LineTotal"]);

        int percent = 0;
        string code = Session["CouponCode"] as string;
        if (!string.IsNullOrEmpty(code))
        {
            string message;
            percent = CouponRepository.Validate(code, out message);
            if (percent == 0) Session.Remove("CouponCode");
        }
        decimal discount = CouponRepository.DiscountFor(subTotal, percent);

        litSubtotal.Text = Ui.Money(subTotal);
        pnlDiscount.Visible = discount > 0;
        litCoupon.Text = Ui.Encode(code);
        litDiscount.Text = Ui.Money(discount);
        litTotal.Text = Ui.Money(subTotal - discount);
    }

    private bool IsCard
    {
        get { return rblPayment.SelectedValue == CardPayment; }
    }

    protected void cvCardNumber_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = !IsCard || Regex.IsMatch(args.Value.Trim(), @"^(\d{4} ?){3}\d{4}$");
    }

    protected void cvExpiry_ServerValidate(object source, ServerValidateEventArgs args)
    {
        if (!IsCard) { args.IsValid = true; return; }
        Match m = Regex.Match(args.Value.Trim(), @"^(0[1-9]|1[0-2])/(\d{2})$");
        if (!m.Success) { args.IsValid = false; return; }
        int month = int.Parse(m.Groups[1].Value, CultureInfo.InvariantCulture);
        int year = 2000 + int.Parse(m.Groups[2].Value, CultureInfo.InvariantCulture);
        DateTime lastDay = new DateTime(year, month, 1).AddMonths(1).AddDays(-1);
        args.IsValid = lastDay >= DateTime.Today;
    }

    protected void cvCvv_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = !IsCard || Regex.IsMatch(args.Value.Trim(), @"^\d{3,4}$");
    }

    protected void btnPlaceOrder_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string message;
        int orderId = OrderRepository.PlaceOrder(Auth.UserId, txtName.Text, txtPhone.Text, txtAddress.Text,
                                                 rblPayment.SelectedValue, Session["CouponCode"] as string, out message);
        if (orderId == 0)
        {
            lblError.Text = Ui.Encode(message);
            lblError.Visible = true;
            return;
        }

        Session.Remove("CouponCode");
        bool emailed = EmailService.SendOrderConfirmation(orderId);
        Session["OrderEmailed_" + orderId] = emailed;
        Response.Redirect("~/Member/OrderConfirmation.aspx?id=" + orderId);
    }
}

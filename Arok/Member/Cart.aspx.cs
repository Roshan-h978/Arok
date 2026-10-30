using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Current shopping cart: update quantities, remove items, apply a coupon.</summary>
public partial class Member_Cart : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindCart();
    }

    private void BindCart()
    {
        DataTable items = CartRepository.GetItems(Auth.UserId);
        rptCart.DataSource = items;
        rptCart.DataBind();

        bool empty = items.Rows.Count == 0;
        pnlEmpty.Visible = empty;
        pnlCart.Visible = !empty;
        if (empty)
        {
            litSummary.Text = "Nothing here yet.";
            return;
        }

        int pairs = 0;
        decimal subTotal = 0m;
        bool stockProblem = false;
        foreach (DataRow row in items.Rows)
        {
            int qty = Convert.ToInt32(row["Quantity"]);
            pairs += qty;
            subTotal += Convert.ToDecimal(row["LineTotal"]);
            if (qty > Convert.ToInt32(row["Stock"]) || !Convert.ToBoolean(row["IsActive"])) stockProblem = true;
        }
        litSummary.Text = pairs + (pairs == 1 ? " pair" : " pairs") + " in your cart";

        // Coupon kept in Session until checkout
        int percent = 0;
        string code = Session["CouponCode"] as string;
        if (!string.IsNullOrEmpty(code))
        {
            string message;
            percent = CouponRepository.Validate(code, out message);
            if (percent == 0)
            {
                Session.Remove("CouponCode");
                ShowCouponMessage(message, false);
            }
            else
            {
                ShowCouponMessage(message, true);
            }
        }

        decimal discount = CouponRepository.DiscountFor(subTotal, percent);
        decimal total = subTotal - discount;
        litSubtotal.Text = Ui.Money(subTotal);
        pnlDiscount.Visible = discount > 0;
        litCouponCode.Text = percent > 0 ? "(" + Ui.Encode(code) + ")" : string.Empty;
        litDiscount.Text = Ui.Money(discount);
        litTotal.Text = Ui.Money(total);
        litPoints.Text = OrderRepository.PointsFor(total).ToString();
        btnRemoveCoupon.Visible = percent > 0;

        lblStockWarning.Visible = stockProblem;
        lnkCheckout.Enabled = !stockProblem;
        if (stockProblem) lnkCheckout.CssClass = "btn btn-accent btn-block aspNetDisabled";
    }

    private void ShowCouponMessage(string message, bool ok)
    {
        lblCoupon.Text = Ui.Encode(message);
        lblCoupon.CssClass = ok ? "alert alert-success" : "alert alert-error";
        lblCoupon.Visible = true;
    }

    protected void rptCart_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int cartItemId = Convert.ToInt32(e.CommandArgument);
        if (e.CommandName == "Remove")
        {
            CartRepository.Remove(Auth.UserId, cartItemId);
            Ui.Notify("Item removed from your cart.", "success");
        }
        else if (e.CommandName == "Update")
        {
            TextBox qtyBox = (TextBox)e.Item.FindControl("txtQty");
            int qty;
            string message;
            if (!int.TryParse(qtyBox.Text, out qty))
                Ui.Notify("Please enter a whole number for the quantity.", "error");
            else if (CartRepository.UpdateQuantity(Auth.UserId, cartItemId, qty, out message))
                Ui.Notify(message, "success");
            else
                Ui.Notify(message, "error");
        }
        BindCart();
    }

    protected void btnApply_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        string message;
        string code = txtCoupon.Text.Trim().ToUpperInvariant();
        if (CouponRepository.Validate(code, out message) > 0)
        {
            Session["CouponCode"] = code;
            txtCoupon.Text = string.Empty;
            BindCart();
        }
        else
        {
            BindCart();
            ShowCouponMessage(message, false);
        }
    }

    protected void btnRemoveCoupon_Click(object sender, EventArgs e)
    {
        Session.Remove("CouponCode");
        BindCart();
        lblCoupon.Visible = false;
    }
}

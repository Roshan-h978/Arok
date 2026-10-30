using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Customer Feedback: give a 1-5 star rating to a product from a delivered order.</summary>
public partial class Member_RateProduct : Page
{
    private int _orderId;
    private int _productId;

    protected void Page_Load(object sender, EventArgs e)
    {
        int.TryParse(Request.QueryString["order"], out _orderId);
        int.TryParse(Request.QueryString["product"], out _productId);

        string message;
        if (!RatingRepository.CanRate(Auth.UserId, _orderId, _productId, out message))
        {
            pnlForm.Visible = false;
            pnlBlocked.Visible = true;
            litBlocked.Text = Ui.Encode(message);
            return;
        }

        DataRow product = ProductRepository.GetById(_productId);
        litProduct.Text = Ui.Encode(product["ProductName"]);
        litOrder.Text = _orderId.ToString();
        imgProduct.ImageUrl = Ui.Img(product["ImageUrl"]);
        imgProduct.AlternateText = product["ProductName"].ToString();

        if (!IsPostBack)
        {
            // Items are added 5..1 so the CSS (row-reverse) can highlight stars to the left on hover.
            // The star is written as its code (0x2605) so this file stays plain ASCII for the old C# compiler.
            for (int i = 5; i >= 1; i--)
            {
                rblStars.Items.Add(new ListItem(((char)0x2605).ToString(), i.ToString()));
            }
        }
    }

    protected void btnSubmit_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        int stars;
        if (!int.TryParse(rblStars.SelectedValue, out stars) || stars < 1 || stars > 5) return;

        RatingRepository.Add(Auth.UserId, _orderId, _productId, stars, txtComment.Text);
        Ui.Flash("Thanks for rating! Your review is now on the product page.", "success");
        Response.Redirect("~/Member/TrackOrder.aspx?id=" + _orderId);
    }
}

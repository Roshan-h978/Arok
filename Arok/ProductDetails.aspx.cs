using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Product details: gallery, sizes, add to cart (member only), wishlist, reviews and related products.</summary>
public partial class ProductDetailsPage : Page
{
    private int _productId;
    private DataRow _product;

    protected void Page_Load(object sender, EventArgs e)
    {
        int.TryParse(Request.QueryString["id"], out _productId);
        _product = _productId > 0 ? ProductRepository.GetById(_productId) : null;

        if (_product == null || !Convert.ToBoolean(_product["IsActive"]))
        {
            pnlProduct.Visible = false;
            pnlNotFound.Visible = true;
            Response.StatusCode = 404;
            return;
        }

        ShowProduct();
        if (!IsPostBack)
        {
            BindSizes();
            Ui.AddRecentlyViewed(_productId);
        }
    }

    private void ShowProduct()
    {
        string name = _product["ProductName"].ToString();
        int stock = Convert.ToInt32(_product["Stock"]);

        Page.Title = name;
        litBrand.Text = Ui.Encode(_product["Brand"]) + " &middot; " + Ui.Encode(_product["CategoryName"]);
        litName.Text = Ui.Encode(name);
        litPrice.Text = Ui.Money(_product["Price"]);
        litDescription.Text = Ui.Encode(_product["Description"]);
        galleryMain.ImageUrl = Ui.Img(_product["ImageUrl"]);
        galleryMain.AlternateText = name;

        if (stock <= 0) { lblStock.Text = "Out of stock"; lblStock.CssClass = "stock-out"; }
        else if (stock <= 5) { lblStock.Text = "Only " + stock + " left"; lblStock.CssClass = "stock-low"; }
        else { lblStock.Text = "In stock"; lblStock.CssClass = "stock-ok"; }

        pnlBuy.Visible = stock > 0;
        pnlSoldOut.Visible = stock <= 0;
        rvQty.MaximumValue = Math.Min(CartRepository.MaxPerLine, Math.Max(stock, 1)).ToString();
        rvQty.ErrorMessage = "Choose between 1 and " + rvQty.MaximumValue + ".";
        txtQty.Attributes["max"] = rvQty.MaximumValue;

        decimal avg = Convert.ToDecimal(_product["AvgRating"]);
        int count = Convert.ToInt32(_product["RatingCount"]);
        ratingSummary.Value = avg; ratingSummary.Count = count;
        ratingReviews.Value = avg; ratingReviews.Count = count;

        // Gallery: main image plus optional extra angles saved as name-2.jpg, name-3.jpg
        List<string> images = new List<string>();
        string main = Convert.ToString(_product["ImageUrl"]);
        images.Add(Ui.Img(main));
        string ext = Path.GetExtension(main);
        if (ext.Length > 0)
        {
            for (int i = 2; i <= 3; i++)
            {
                string extra = main.Substring(0, main.Length - ext.Length) + "-" + i + ext;
                if (File.Exists(Server.MapPath("~/" + extra))) images.Add(Ui.Img(extra));
            }
        }
        rptThumbs.DataSource = images;
        rptThumbs.DataBind();
        rptThumbs.Visible = images.Count > 1;

        DataTable reviews = RatingRepository.GetByProduct(_productId);
        rptReviews.DataSource = reviews;
        rptReviews.DataBind();
        pnlNoReviews.Visible = reviews.Rows.Count == 0;

        DataTable related = ProductRepository.GetRelated(_productId, Convert.ToInt32(_product["CategoryId"]), 4);
        rptRelated.DataSource = related;
        rptRelated.DataBind();
        pnlRelated.Visible = related.Rows.Count > 0;

        recent.ExcludeProductId = _productId;
        UpdateWishlistButtons();
    }

    private void BindSizes()
    {
        rblSize.Items.Clear();
        foreach (int size in Ui.Sizes(_product["CategoryName"].ToString()))
        {
            rblSize.Items.Add(new ListItem(size.ToString(), size.ToString()));
        }
    }

    private void UpdateWishlistButtons()
    {
        bool saved = Auth.IsLoggedIn && WishlistRepository.Contains(Auth.UserId, _productId);
        string text = saved ? "&#9829; Saved" : "&#9825; Wishlist";
        btnWishlist.Text = text;
        btnWishlistSoldOut.Text = text;
        btnWishlist.CssClass = saved ? "btn btn-outline wish-btn on" : "btn btn-outline wish-btn";
        btnWishlistSoldOut.CssClass = saved ? "btn btn-outline btn-block wish-btn on" : "btn btn-outline btn-block wish-btn";
    }

    private void RequireLogin()
    {
        Response.Redirect("~/Login.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
    }

    protected void btnAddToCart_Click(object sender, EventArgs e)
    {
        if (!Auth.IsLoggedIn) { RequireLogin(); return; }
        Page.Validate("buy");
        if (!Page.IsValid) return;

        int size, qty;
        if (!int.TryParse(rblSize.SelectedValue, out size) || !int.TryParse(txtQty.Text, out qty))
        {
            Ui.Notify("Please choose a size and quantity.", "error");
            return;
        }

        string message;
        if (CartRepository.Add(Auth.UserId, _productId, size, qty, out message))
        {
            Ui.Notify(message, "success");
            Ui.PlayCartSound();
            txtQty.Text = "1";
        }
        else
        {
            Ui.Notify(message, "error");
        }
    }

    protected void btnWishlist_Click(object sender, EventArgs e)
    {
        if (!Auth.IsLoggedIn) { RequireLogin(); return; }
        bool added = WishlistRepository.Toggle(Auth.UserId, _productId);
        Ui.Notify(added ? "Saved to your wishlist." : "Removed from your wishlist.", "success");
        UpdateWishlistButtons();
    }
}

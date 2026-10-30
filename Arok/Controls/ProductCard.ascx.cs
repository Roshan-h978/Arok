using System;
using System.Web.UI;

/// <summary>Reusable product card (image, brand, name, rating, price, stock tag) used in the catalogue,
/// home page, related products and wishlist. Properties are set with data-binding expressions.</summary>
public partial class Controls_ProductCard : UserControl
{
    public int ProductId { get; set; }
    public string Name { get; set; }
    public string Brand { get; set; }
    public string ImageUrl { get; set; }
    public decimal Price { get; set; }
    public int Stock { get; set; }
    public decimal Rating { get; set; }
    public int RatingCount { get; set; }

    /// <summary>Convenience setter: pass a whole data row with Data='&lt;%# Container.DataItem %&gt;'.</summary>
    public object Data
    {
        set
        {
            if (value == null) return;
            ProductId = Convert.ToInt32(DataBinder.Eval(value, "ProductId"));
            Name = Convert.ToString(DataBinder.Eval(value, "ProductName"));
            Brand = Convert.ToString(DataBinder.Eval(value, "Brand"));
            ImageUrl = Convert.ToString(DataBinder.Eval(value, "ImageUrl"));
            Price = Convert.ToDecimal(DataBinder.Eval(value, "Price"));
            Stock = Convert.ToInt32(DataBinder.Eval(value, "Stock"));
            Rating = Convert.ToDecimal(DataBinder.Eval(value, "AvgRating"));
            RatingCount = Convert.ToInt32(DataBinder.Eval(value, "RatingCount"));
        }
    }

    protected void Page_PreRender(object sender, EventArgs e)
    {
        stars.Value = Rating;
        stars.Count = RatingCount;
    }
}

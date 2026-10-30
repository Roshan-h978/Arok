using System;
using System.Web.UI;

/// <summary>Home page: hero video, search, categories, top-rated and new products.</summary>
public partial class _Default : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        dlCategories.DataSource = CategoryRepository.GetAll();
        dlCategories.DataBind();

        rptFeatured.DataSource = ProductRepository.GetFeatured(4);
        rptFeatured.DataBind();

        rptNew.DataSource = ProductRepository.GetNewArrivals(4);
        rptNew.DataBind();
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        Response.Redirect("~/Products.aspx?q=" + Server.UrlEncode(txtSearch.Text.Trim()));
    }
}

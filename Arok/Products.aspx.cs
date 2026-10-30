using System;
using System.Data;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Product catalogue: keyword search, category filter, sorting and paging (8 per page).</summary>
public partial class ProductsPage : Page
{
    private const int PageSize = 8;

    protected string Keyword;
    protected int CategoryId;
    protected string Sort;
    protected int CurrentPage;

    protected void Page_Load(object sender, EventArgs e)
    {
        Keyword = (Request.QueryString["q"] ?? string.Empty).Trim();
        if (Keyword.Length > 60) Keyword = Keyword.Substring(0, 60);
        int.TryParse(Request.QueryString["cat"], out CategoryId);
        Sort = Request.QueryString["sort"] ?? "new";
        if (!int.TryParse(Request.QueryString["page"], out CurrentPage) || CurrentPage < 1) CurrentPage = 1;

        if (!IsPostBack)
        {
            txtSearch.Text = Keyword;
            ListItem item = ddlSort.Items.FindByValue(Sort);
            if (item != null) ddlSort.SelectedValue = Sort;
        }

        BindCategories();
        BindProducts();
    }

    private void BindCategories()
    {
        lnkAll.NavigateUrl = BuildUrl(0, null, 1);
        lnkAll.CssClass = CategoryId == 0 ? "chip active" : "chip";
        rptCategories.DataSource = CategoryRepository.GetAll();
        rptCategories.DataBind();
    }

    private void BindProducts()
    {
        DataTable products = ProductRepository.Search(Keyword, CategoryId, Sort);

        if (CategoryId > 0)
        {
            string name = CategoryRepository.GetName(CategoryId);
            if (name.Length > 0) litHeading.Text = Ui.Encode(name);
        }

        int total = products.Rows.Count;
        litCount.Text = total + (total == 1 ? " shoe" : " shoes") +
                        (Keyword.Length > 0 ? " for &ldquo;" + Ui.Encode(Keyword) + "&rdquo;" : string.Empty);

        // PagedDataSource gives simple paging for the Repeater
        PagedDataSource paged = new PagedDataSource();
        paged.DataSource = products.DefaultView;
        paged.AllowPaging = true;
        paged.PageSize = PageSize;
        int pages = Math.Max(1, (int)Math.Ceiling(total / (double)PageSize));
        if (CurrentPage > pages) CurrentPage = pages;
        paged.CurrentPageIndex = CurrentPage - 1;

        rptProducts.DataSource = paged;
        rptProducts.DataBind();
        pnlEmpty.Visible = total == 0;
        litPager.Text = pages > 1 ? BuildPager(pages) : string.Empty;
    }

    private string BuildPager(int pages)
    {
        StringBuilder sb = new StringBuilder();
        sb.Append(CurrentPage > 1
            ? "<a href=\"" + Ui.Encode(BuildUrl(CategoryId, Sort, CurrentPage - 1)) + "\" aria-label=\"Previous page\">&lsaquo;</a>"
            : "<span class=\"disabled\">&lsaquo;</span>");
        for (int i = 1; i <= pages; i++)
        {
            if (i == CurrentPage) sb.Append("<span class=\"current\" aria-current=\"page\">" + i + "</span>");
            else sb.Append("<a href=\"" + Ui.Encode(BuildUrl(CategoryId, Sort, i)) + "\">" + i + "</a>");
        }
        sb.Append(CurrentPage < pages
            ? "<a href=\"" + Ui.Encode(BuildUrl(CategoryId, Sort, CurrentPage + 1)) + "\" aria-label=\"Next page\">&rsaquo;</a>"
            : "<span class=\"disabled\">&rsaquo;</span>");
        return sb.ToString();
    }

    /// <summary>Builds a catalogue URL keeping the current keyword and sort (raw; HTML-encode before writing into markup).</summary>
    protected string BuildUrl(int categoryId, string sort, int page)
    {
        StringBuilder url = new StringBuilder(ResolveUrl("~/Products.aspx") + "?");
        if (Keyword.Length > 0) url.Append("q=" + Server.UrlEncode(Keyword) + "&");
        if (categoryId > 0) url.Append("cat=" + categoryId + "&");
        string s = sort ?? Sort;
        if (!string.IsNullOrEmpty(s) && s != "new") url.Append("sort=" + Server.UrlEncode(s) + "&");
        if (page > 1) url.Append("page=" + page + "&");
        string result = url.ToString();
        if (result.EndsWith("&")) result = result.Substring(0, result.Length - 1);
        return result.TrimEnd('?');
    }

    protected string CategoryCss(object categoryId)
    {
        return Convert.ToInt32(categoryId) == CategoryId ? "chip active" : "chip";
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        Keyword = txtSearch.Text.Trim();
        Response.Redirect(BuildUrl(CategoryId, ddlSort.SelectedValue, 1));
    }

    protected void ddlSort_SelectedIndexChanged(object sender, EventArgs e)
    {
        Response.Redirect(BuildUrl(CategoryId, ddlSort.SelectedValue, 1));
    }
}

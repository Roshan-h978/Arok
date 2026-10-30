using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;

/// <summary>"Recently viewed" strip (personalisation feature). Product ids are kept in a cookie.</summary>
public partial class Controls_RecentlyViewed : UserControl
{
    private string _title = "Recently viewed";
    public string Title
    {
        get { return _title; }
        set { _title = value; }
    }

    /// <summary>Product to leave out (the one currently being viewed).</summary>
    public int ExcludeProductId { get; set; }

    protected void Page_PreRender(object sender, EventArgs e)
    {
        List<int> ids = Ui.GetRecentlyViewed();
        ids.Remove(ExcludeProductId);
        if (ids.Count > 6) ids.RemoveRange(6, ids.Count - 6);

        DataTable products = ProductRepository.GetByIds(ids);
        pnlRecent.Visible = products.Rows.Count > 0;
        rptRecent.DataSource = products;
        rptRecent.DataBind();
    }
}

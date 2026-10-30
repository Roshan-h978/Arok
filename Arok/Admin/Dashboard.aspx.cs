using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Admin sales dashboard: KPIs, 7-day sales chart, sales by category, stock alerts, recent orders.</summary>
public partial class Admin_Dashboard : Page
{
    protected string ChartLabels = "[]";
    protected string ChartValues = "[]";
    private decimal _maxCategory = 1m;

    protected void Page_Load(object sender, EventArgs e)
    {
        Dictionary<string, int> counts = OrderRepository.CountByStatus();
        int totalOrders = 0;
        foreach (int c in counts.Values) totalOrders += c;

        litSales.Text = Ui.Money(OrderRepository.TotalSales());
        litOrders.Text = totalOrders.ToString();
        litDelivered.Text = counts[OrderRepository.Delivered].ToString();
        litPending.Text = counts[OrderRepository.Pending].ToString();
        litDelivery.Text = counts[OrderRepository.Delivery].ToString();
        litMembers.Text = UserRepository.CountMembers().ToString();
        litRating.Text = RatingRepository.AverageAll().ToString("0.0", CultureInfo.InvariantCulture);

        // Chart data for the canvas (drawn by Scripts/site.js)
        DataTable days = OrderRepository.SalesLast7Days();
        List<string> labels = new List<string>();
        List<string> values = new List<string>();
        foreach (DataRow row in days.Rows)
        {
            labels.Add("\"" + HttpUtility.JavaScriptStringEncode(row["Label"].ToString()) + "\"");
            values.Add(Convert.ToDecimal(row["Total"]).ToString("0.##", CultureInfo.InvariantCulture));
        }
        ChartLabels = HttpUtility.HtmlAttributeEncode("[" + string.Join(",", labels.ToArray()) + "]");
        ChartValues = "[" + string.Join(",", values.ToArray()) + "]";

        DataTable categories = OrderRepository.SalesByCategory();
        foreach (DataRow row in categories.Rows) _maxCategory = Math.Max(_maxCategory, Convert.ToDecimal(row["Total"]));
        rptCategories.DataSource = categories;
        rptCategories.DataBind();
        pnlNoSales.Visible = categories.Rows.Count == 0;

        int threshold;
        if (!int.TryParse(ConfigurationManager.AppSettings["LowStockThreshold"], out threshold)) threshold = 5;
        DataTable low = ProductRepository.GetLowStock(threshold);
        rptLowStock.DataSource = low;
        rptLowStock.DataBind();
        rptLowStock.Visible = low.Rows.Count > 0;
        pnlNoAlerts.Visible = low.Rows.Count == 0;
        litLowCount.Text = low.Rows.Count.ToString();

        gvRecent.DataSource = OrderRepository.Recent(5);
        gvRecent.DataBind();
    }

    protected string BarWidth(object total)
    {
        decimal value = Convert.ToDecimal(total);
        return Math.Round(value / _maxCategory * 100m).ToString(CultureInfo.InvariantCulture);
    }

    protected void Grid_PreRender(object sender, EventArgs e)
    {
        Ui.MakeResponsive((GridView)sender);
    }
}

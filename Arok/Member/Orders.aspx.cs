using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;

/// <summary>History of purchases with status filters (Pending, Out for delivery, Delivered, Cancelled).</summary>
public partial class Member_Orders : Page
{
    public class Tab
    {
        public string Text { get; set; }
        public string Url { get; set; }
        public string Css { get; set; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        string status = Request.QueryString["status"];
        string[] valid = { OrderRepository.Pending, OrderRepository.Delivery, OrderRepository.Delivered, OrderRepository.Cancelled };
        if (Array.IndexOf(valid, status) < 0) status = null;

        List<Tab> tabs = new List<Tab>();
        string baseUrl = ResolveUrl("~/Member/Orders.aspx");
        tabs.Add(new Tab { Text = "All", Url = baseUrl, Css = status == null ? "chip active" : "chip" });
        foreach (string s in valid)
            tabs.Add(new Tab { Text = Ui.StatusText(s), Url = baseUrl + "?status=" + s, Css = status == s ? "chip active" : "chip" });
        rptTabs.DataSource = tabs;
        rptTabs.DataBind();

        DataTable orders = OrderRepository.GetByUser(Auth.UserId, status);
        rptOrders.DataSource = orders;
        rptOrders.DataBind();
        pnlEmpty.Visible = orders.Rows.Count == 0;
    }
}

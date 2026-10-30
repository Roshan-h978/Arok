using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Manage Orders: filter by Pending / Delivery / Delivered / Cancelled, change status, view details.</summary>
public partial class Admin_ManageOrders : Page
{
    public class Tab
    {
        public string Text { get; set; }
        public string Url { get; set; }
        public string Css { get; set; }
    }

    private string _status;

    protected void Page_Load(object sender, EventArgs e)
    {
        _status = Request.QueryString["status"];
        string[] valid = { OrderRepository.Pending, OrderRepository.Delivery, OrderRepository.Delivered, OrderRepository.Cancelled };
        if (Array.IndexOf(valid, _status) < 0) _status = null;

        BindTabs(valid);
        if (IsPostBack && ViewState["DetailId"] != null) ShowDetails((int)ViewState["DetailId"]);
        if (!IsPostBack)
        {
            BindOrders();
            int id;
            if (int.TryParse(Request.QueryString["id"], out id) && id > 0) ShowDetails(id);
        }
    }

    private void BindTabs(string[] statuses)
    {
        Dictionary<string, int> counts = OrderRepository.CountByStatus();
        int all = 0;
        foreach (int c in counts.Values) all += c;

        string baseUrl = ResolveUrl("~/Admin/ManageOrders.aspx");
        List<Tab> tabs = new List<Tab>();
        tabs.Add(new Tab { Text = "All (" + all + ")", Url = baseUrl, Css = _status == null ? "chip active" : "chip" });
        foreach (string s in statuses)
            tabs.Add(new Tab { Text = Ui.StatusText(s) + " (" + counts[s] + ")", Url = baseUrl + "?status=" + s, Css = _status == s ? "chip active" : "chip" });
        rptTabs.DataSource = tabs;
        rptTabs.DataBind();
    }

    private void BindOrders()
    {
        gvOrders.DataSource = OrderRepository.GetAll(_status, txtSearch.Text);
        gvOrders.DataBind();
    }

    private void ShowDetails(int orderId)
    {
        DataRow order = OrderRepository.GetById(orderId);
        if (order == null) { pnlDetails.Visible = false; return; }

        DataTable single = order.Table.Clone();
        single.ImportRow(order);
        dvOrder.DataSource = single;
        dvOrder.DataBind();

        litOrderId.Text = orderId.ToString();
        timeline.Status = order["Status"].ToString();
        timeline.OrderDate = Convert.ToDateTime(order["OrderDate"]);
        timeline.StatusUpdatedAt = Convert.ToDateTime(order["StatusUpdatedAt"]);
        rptItems.DataSource = OrderRepository.GetItems(orderId);
        rptItems.DataBind();
        pnlDetails.Visible = true;
        ViewState["DetailId"] = orderId;
    }

    protected void gvOrders_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName != "ViewOrder" && e.CommandName != "Advance" && e.CommandName != "CancelOrder") return;
        int orderId = Convert.ToInt32(e.CommandArgument);
        string message;

        if (e.CommandName == "Advance")
        {
            string newStatus;
            bool ok = OrderRepository.Advance(orderId, out newStatus, out message);
            if (ok && EmailService.SendStatusUpdate(orderId)) message += " The customer has been notified by e-mail.";
            ShowMessage(message, ok);
        }
        else if (e.CommandName == "CancelOrder")
        {
            bool ok = OrderRepository.Cancel(orderId, 0, out message);
            if (ok && EmailService.SendStatusUpdate(orderId)) message += " The customer has been notified by e-mail.";
            ShowMessage(message, ok);
        }

        BindTabs(new string[] { OrderRepository.Pending, OrderRepository.Delivery, OrderRepository.Delivered, OrderRepository.Cancelled });
        BindOrders();
        ShowDetails(orderId);
    }

    protected void gvOrders_PageIndexChanging(object sender, GridViewPageEventArgs e)
    {
        gvOrders.PageIndex = e.NewPageIndex;
        BindOrders();
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        gvOrders.PageIndex = 0;
        BindOrders();
    }

    protected void btnCloseDetails_Click(object sender, EventArgs e)
    {
        pnlDetails.Visible = false;
        ViewState.Remove("DetailId");
    }

    private void ShowMessage(string text, bool ok)
    {
        lblMessage.Text = Ui.Encode(text);
        lblMessage.CssClass = ok ? "alert alert-success" : "alert alert-error";
        lblMessage.Visible = true;
    }

    protected void Grid_PreRender(object sender, EventArgs e)
    {
        Ui.MakeResponsive((GridView)sender);
    }
}

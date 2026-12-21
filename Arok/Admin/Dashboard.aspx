<%@ Page Title="Admin dashboard" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="Admin_Dashboard" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="dashboard-head">
        <div class="page-head">
            <span class="eyebrow">Store overview</span>
            <h1>Dashboard</h1>
            <p>Live sales, order activity and inventory health.</p>
        </div>
        <nav class="dashboard-actions" aria-label="Dashboard shortcuts">
            <a runat="server" href="~/Admin/ManageProducts.aspx" class="btn btn-accent">Manage products</a>
            <a runat="server" href="~/Admin/ManageOrders.aspx" class="btn btn-ghost">View orders</a>
        </nav>
    </div>

    <div class="kpis">
        <div class="kpi kpi-accent"><span>Lifetime sales</span><strong><asp:Literal ID="litSales" runat="server" /></strong><small>Cancelled orders excluded</small></div>
        <div class="kpi"><span>All orders</span><strong><asp:Literal ID="litOrders" runat="server" /></strong><small><asp:Literal ID="litDelivered" runat="server" /> delivered</small></div>
        <div class="kpi"><span>Orders in progress</span><strong><asp:Literal ID="litPending" runat="server" /></strong><small><asp:Literal ID="litDelivery" runat="server" /> out for delivery</small></div>
        <div class="kpi"><span>Members</span><strong><asp:Literal ID="litMembers" runat="server" /></strong><small>Active accounts</small></div>
    </div>

    <div class="grid-2 section">
        <section class="card">
            <div class="card-title"><div><span class="eyebrow">Revenue trend</span><h2>Sales over the last 7 days</h2></div><small>Rs</small></div>
            <div class="chart-box">
                <canvas id="salesChart" role="img" aria-label="Bar chart of daily sales for the last 7 days"
                    data-labels='<%= ChartLabels %>' data-values='<%= ChartValues %>'></canvas>
            </div>
        </section>

        <section class="card">
            <div class="card-title"><div><span class="eyebrow">Product performance</span><h2>Sales by category</h2></div></div>
            <div class="bar-list">
                <asp:Repeater ID="rptCategories" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <div class="bar-item">
                            <span><%# Ui.Encode(Eval("CategoryName")) %></span>
                            <div class="bar-track"><span style='width:<%# BarWidth(Eval("Total")) %>%'></span></div>
                            <b><%# Ui.Money(Eval("Total")) %></b>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
            <asp:Panel ID="pnlNoSales" runat="server" Visible="false"><p class="muted">No sales yet. Totals per category appear here after the first order.</p></asp:Panel>
        </section>
    </div>

    <div class="grid-2">
        <section class="card">
            <div class="card-title">
                <div><span class="eyebrow">Inventory</span><h2>Stock alerts</h2></div>
                <span class="badge badge-pending"><asp:Literal ID="litLowCount" runat="server" /> low</span>
            </div>
            <asp:Repeater ID="rptLowStock" runat="server" EnableViewState="false">
                <HeaderTemplate><ul class="alert-list"></HeaderTemplate>
                <ItemTemplate>
                    <li>
                        <img src='<%# Ui.Img(Eval("ImageUrl")) %>' alt="" width="44" height="44" />
                        <span class="grow"><strong><%# Ui.Encode(Eval("ProductName")) %></strong><br />
                            <small class='<%# Convert.ToInt32(Eval("Stock")) == 0 ? "stock-out" : "stock-low" %>'><%# Convert.ToInt32(Eval("Stock")) == 0 ? "Out of stock" : Eval("Stock") + " left" %></small></span>
                        <a class="btn btn-ghost btn-xs" href='<%# ResolveUrl("~/Admin/ManageProducts.aspx") + "?edit=" + Eval("ProductId") %>'>Restock</a>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ul></FooterTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnlNoAlerts" runat="server" Visible="false"><p class="muted">All products are well stocked.</p></asp:Panel>
        </section>

        <section class="card">
            <div class="card-title">
                <div><span class="eyebrow">Latest activity</span><h2>Recent orders</h2></div>
                <a runat="server" href="~/Admin/ManageOrders.aspx">Manage</a>
            </div>
            <asp:GridView ID="gvRecent" runat="server" AutoGenerateColumns="false" CssClass="table responsive" GridLines="None"
                OnPreRender="Grid_PreRender" EnableViewState="false" EmptyDataText="No orders have been placed yet.">
                <Columns>
                    <asp:TemplateField HeaderText="Order">
                        <ItemTemplate><a href='<%# ResolveUrl("~/Admin/ManageOrders.aspx") + "?id=" + Eval("OrderId") %>'>#<%# Eval("OrderId") %></a></ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="FullName" HeaderText="Customer" />
                    <asp:TemplateField HeaderText="Total">
                        <ItemTemplate><%# Ui.Money(Eval("TotalAmount")) %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate><span class='<%# Ui.StatusCss(Eval("Status")) %>'><%# Ui.StatusText(Eval("Status")) %></span></ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </section>
    </div>
</asp:Content>

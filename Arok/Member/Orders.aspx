<%@ Page Title="My orders" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Orders.aspx.cs" Inherits="Member_Orders" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <h1>My orders</h1>
        <p>Your purchase history and delivery status.</p>
    </div>

    <nav class="status-tabs" aria-label="Filter orders">
        <asp:Repeater ID="rptTabs" runat="server" EnableViewState="false">
            <ItemTemplate>
                <a class='<%# Eval("Css") %>' href='<%# Eval("Url") %>'><%# Eval("Text") %></a>
            </ItemTemplate>
        </asp:Repeater>
    </nav>

    <asp:Panel ID="pnlEmpty" runat="server" CssClass="card empty" Visible="false">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16v13H4zM8 7V5a4 4 0 0 1 8 0v2" /></svg>
        <h2>No orders here yet</h2>
        <p class="muted">When you buy something it will appear here so you can track it.</p>
        <a runat="server" href="~/Products.aspx" class="btn btn-dark">Shop now</a>
    </asp:Panel>

    <div class="stack">
        <asp:Repeater ID="rptOrders" runat="server" EnableViewState="false">
            <ItemTemplate>
                <a class="card order-card" href='<%# ResolveUrl("~/Member/TrackOrder.aspx") + "?id=" + Eval("OrderId") %>'>
                    <img src='<%# Ui.Img(Eval("FirstImage")) %>' alt="" width="64" height="64" />
                    <div>
                        <div class="line-top">
                            <h3>Order #<%# Eval("OrderId") %></h3>
                            <span class='<%# Ui.StatusCss(Eval("Status")) %>'><%# Ui.StatusText(Eval("Status")) %></span>
                        </div>
                        <div class="line-meta"><%# Ui.Encode(Eval("FirstProduct")) %><%# Convert.ToInt32(Eval("ItemCount")) > 1 ? " + more" : "" %></div>
                        <div class="line-meta"><%# Ui.Date(Eval("OrderDate")) %> &middot; <%# Eval("ItemCount") %> pair(s) &middot; <strong><%# Ui.Money(Eval("TotalAmount")) %></strong></div>
                    </div>
                </a>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>

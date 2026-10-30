<%@ Page Title="Manage orders" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="ManageOrders.aspx.cs" Inherits="Admin_ManageOrders" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="page-head">
        <span class="eyebrow">Website management</span>
        <h1>Orders &amp; delivery</h1>
        <p>Move orders from Pending to Out for delivery to Delivered, or cancel them. Customers are e-mailed on every change.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" Visible="false" role="status" />

    <nav class="status-tabs" aria-label="Filter by status">
        <asp:Repeater ID="rptTabs" runat="server" EnableViewState="false">
            <ItemTemplate><a class='<%# Eval("Css") %>' href='<%# Eval("Url") %>'><%# Eval("Text") %></a></ItemTemplate>
        </asp:Repeater>
    </nav>

    <asp:Panel ID="pnlSearch" runat="server" CssClass="toolbar-admin" DefaultButton="btnSearch">
        <label for="<%= txtSearch.ClientID %>" class="sr-only">Search orders</label>
        <asp:TextBox ID="txtSearch" runat="server" CssClass="input" placeholder="Order # or customer name / email" MaxLength="60" />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-ghost" OnClick="btnSearch_Click" CausesValidation="false" />
    </asp:Panel>

    <!-- Selected order details (DetailsView + items + timeline) -->
    <asp:Panel ID="pnlDetails" runat="server" CssClass="card section" Visible="false">
        <div class="card-title">
            <h2>Order #<asp:Literal ID="litOrderId" runat="server" /></h2>
            <asp:LinkButton ID="btnCloseDetails" runat="server" CssClass="btn btn-ghost btn-xs" OnClick="btnCloseDetails_Click" CausesValidation="false">Close</asp:LinkButton>
        </div>
        <div class="grid-2">
            <asp:DetailsView ID="dvOrder" runat="server" AutoGenerateRows="false" CssClass="details" GridLines="None">
                <Fields>
                    <asp:BoundField DataField="OrderDate" HeaderText="Placed" DataFormatString="{0:dd MMM yyyy, h:mm tt}" />
                    <asp:BoundField DataField="FullName" HeaderText="Customer" />
                    <asp:BoundField DataField="Email" HeaderText="Email" />
                    <asp:BoundField DataField="RecipientName" HeaderText="Recipient" />
                    <asp:BoundField DataField="ContactPhone" HeaderText="Phone" />
                    <asp:BoundField DataField="ShippingAddress" HeaderText="Address" />
                    <asp:BoundField DataField="PaymentMethod" HeaderText="Payment" />
                    <asp:BoundField DataField="CouponCode" HeaderText="Coupon" NullDisplayText="-" />
                    <asp:TemplateField HeaderText="Total">
                        <ItemTemplate><strong><%# Ui.Money(Eval("TotalAmount")) %></strong> <small>(discount <%# Ui.Money(Eval("Discount")) %>)</small></ItemTemplate>
                    </asp:TemplateField>
                </Fields>
            </asp:DetailsView>
            <div>
                <h3>Delivery status</h3>
                <arok:OrderTimeline ID="timeline" runat="server" />
                <h3 style="margin-top:18px">Items</h3>
                <asp:Repeater ID="rptItems" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <div class="summary-row"><span><%# Ui.Encode(Eval("ProductName")) %> &middot; size <%# Eval("Size") %> &times; <%# Eval("Quantity") %></span><strong><%# Ui.Money(Eval("LineTotal")) %></strong></div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </asp:Panel>

    <!-- Orders list -->
    <div class="table-wrap">
        <asp:GridView ID="gvOrders" runat="server" AutoGenerateColumns="false" DataKeyNames="OrderId" CssClass="table responsive" GridLines="None"
            AllowPaging="true" PageSize="10" OnPageIndexChanging="gvOrders_PageIndexChanging" OnRowCommand="gvOrders_RowCommand"
            OnPreRender="Grid_PreRender" EmptyDataText="No orders match this filter.">
            <PagerStyle CssClass="pager-row" />
            <Columns>
                <asp:TemplateField HeaderText="Order">
                    <ItemTemplate><strong>#<%# Eval("OrderId") %></strong><br /><small><%# Ui.Date(Eval("OrderDate")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Customer">
                    <ItemTemplate><%# Ui.Encode(Eval("FullName")) %><br /><small><%# Ui.Encode(Eval("Email")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="ItemCount" HeaderText="Pairs" />
                <asp:TemplateField HeaderText="Total">
                    <ItemTemplate><%# Ui.Money(Eval("TotalAmount")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><span class='<%# Ui.StatusCss(Eval("Status")) %>'><%# Ui.StatusText(Eval("Status")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <div class="actions">
                            <asp:LinkButton runat="server" CommandName="ViewOrder" CommandArgument='<%# Eval("OrderId") %>' CssClass="btn btn-ghost btn-xs" CausesValidation="false">View</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Advance" CommandArgument='<%# Eval("OrderId") %>' CssClass="btn btn-dark btn-xs" CausesValidation="false"
                                Visible='<%# Eval("Status").ToString() == "Pending" %>'>Send out for delivery</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Advance" CommandArgument='<%# Eval("OrderId") %>' CssClass="btn btn-success btn-xs" CausesValidation="false"
                                Visible='<%# Eval("Status").ToString() == "Delivery" %>'>Mark delivered</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="CancelOrder" CommandArgument='<%# Eval("OrderId") %>' CssClass="btn btn-danger btn-xs" CausesValidation="false"
                                Visible='<%# Eval("Status").ToString() == "Pending" %>' OnClientClick="return confirm('Cancel this order and return the items to stock?');">Cancel</asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>

<%@ Page Title="Track order" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="TrackOrder.aspx.cs" Inherits="Member_TrackOrder" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlNotFound" runat="server" CssClass="card empty" Visible="false">
        <h2>Order not found</h2>
        <a runat="server" href="~/Member/Orders.aspx" class="btn btn-dark">My orders</a>
    </asp:Panel>

    <asp:Panel ID="pnlOrder" runat="server">
        <div class="page-head">
            <div class="line-top" style="align-items:center">
                <h1>Order #<asp:Literal ID="litOrderId" runat="server" /></h1>
                <asp:Label ID="lblStatus" runat="server" />
            </div>
            <p>Placed on <asp:Literal ID="litDate" runat="server" /></p>
        </div>

        <div class="layout-aside">
            <div class="stack">
                <!-- Delivery tracking (user control). #liveTrack makes the page refresh when the admin changes the status. -->
                <section class="card" id="liveTrack" data-url='<%= LiveUrl %>' data-status='<%= CurrentStatus %>'>
                    <div class="card-title">
                        <h2>Delivery status</h2>
                        <small>Updates live</small>
                    </div>
                    <arok:OrderTimeline ID="timeline" runat="server" />
                    <asp:Panel ID="pnlCancel" runat="server" Visible="false" style="margin-top:16px">
                        <asp:Button ID="btnCancel" runat="server" Text="Cancel order" CssClass="btn btn-danger btn-block" OnClick="btnCancel_Click"
                            CausesValidation="false" OnClientClick="return confirm('Cancel this order? The items will be returned to stock.');" />
                        <small>Orders can be cancelled while they are still pending.</small>
                    </asp:Panel>
                </section>

                <section class="card">
                    <h2>Items</h2>
                    <asp:Repeater ID="rptItems" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <div class="line-item">
                                <a href='<%# Ui.ProductUrl(Eval("ProductId")) %>'><img src='<%# Ui.Img(Eval("ImageUrl")) %>' alt='<%# Ui.Encode(Eval("ProductName")) %>' width="76" height="76" /></a>
                                <div>
                                    <div class="line-top"><h3><%# Ui.Encode(Eval("ProductName")) %></h3><strong><%# Ui.Money(Eval("LineTotal")) %></strong></div>
                                    <div class="line-meta">Size <%# Eval("Size") %> &middot; Qty <%# Eval("Quantity") %> &middot; <%# Ui.Money(Eval("UnitPrice")) %> each</div>
                                    <div class="line-actions">
                                        <asp:HyperLink runat="server" CssClass="btn btn-dark btn-xs"
                                            Visible='<%# Eval("Status").ToString() == "Delivered" && Convert.ToInt32(Eval("IsRated")) == 0 %>'
                                            NavigateUrl='<%# "~/Member/RateProduct.aspx?order=" + Eval("OrderId") + "&product=" + Eval("ProductId") %>'>&#9733; Rate this product</asp:HyperLink>
                                        <asp:Label runat="server" CssClass="badge badge-delivered" Visible='<%# Convert.ToInt32(Eval("IsRated")) == 1 %>'>Rated - thank you</asp:Label>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </section>
            </div>

            <aside class="card">
                <h2>Payment</h2>
                <div class="summary-row"><span>Subtotal</span><span><asp:Literal ID="litSubtotal" runat="server" /></span></div>
                <asp:Panel ID="pnlDiscount" runat="server" CssClass="summary-row" Visible="false">
                    <span>Discount (<asp:Literal ID="litCoupon" runat="server" />)</span><span class="discount">- <asp:Literal ID="litDiscount" runat="server" /></span>
                </asp:Panel>
                <div class="summary-row"><span>Delivery</span><span>Free</span></div>
                <div class="summary-row total"><span>Total paid</span><span><asp:Literal ID="litTotal" runat="server" /></span></div>
                <p class="muted" style="margin:10px 0 4px"><strong>Method:</strong> <asp:Literal ID="litPayment" runat="server" /></p>
                <h3 style="margin-top:16px">Deliver to</h3>
                <p><asp:Literal ID="litShipTo" runat="server" /></p>
                <a runat="server" href="~/Member/Orders.aspx" class="btn btn-ghost btn-block">All orders</a>
            </aside>
        </div>
    </asp:Panel>
</asp:Content>

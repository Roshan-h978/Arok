<%@ Page Title="Cart" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Cart.aspx.cs" Inherits="Member_Cart" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <h1>My cart</h1>
        <p><asp:Literal ID="litSummary" runat="server" /></p>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" CssClass="card empty" Visible="false">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 7h12l-1 13H7L6 7z" /><path d="M9 7a3 3 0 0 1 6 0" /></svg>
        <h2>Your cart is empty</h2>
        <p class="muted">Find your next favourite pair in the shop.</p>
        <a runat="server" href="~/Products.aspx" class="btn btn-dark">Start shopping</a>
    </asp:Panel>

    <asp:Panel ID="pnlCart" runat="server" CssClass="layout-aside">
        <div class="card">
            <asp:Repeater ID="rptCart" runat="server" OnItemCommand="rptCart_ItemCommand">
                <ItemTemplate>
                    <div class="line-item">
                        <a href='<%# Ui.ProductUrl(Eval("ProductId")) %>'><img src='<%# Ui.Img(Eval("ImageUrl")) %>' alt='<%# Ui.Encode(Eval("ProductName")) %>' width="76" height="76" /></a>
                        <div>
                            <div class="line-top">
                                <h3><%# Ui.Encode(Eval("ProductName")) %></h3>
                                <strong><%# Ui.Money(Eval("LineTotal")) %></strong>
                            </div>
                            <div class="line-meta">Size <%# Eval("Size") %> &middot; <%# Ui.Money(Eval("Price")) %> each</div>
                            <asp:Label runat="server" CssClass="validator" Visible='<%# Convert.ToInt32(Eval("Quantity")) > Convert.ToInt32(Eval("Stock")) %>'
                                Text='<%# "Only " + Eval("Stock") + " left in stock - please reduce the quantity." %>' />
                            <div class="line-actions">
                                <label class="sr-only" for='<%# Container.FindControl("txtQty").ClientID %>'>Quantity</label>
                                <asp:TextBox ID="txtQty" runat="server" TextMode="Number" CssClass="input input-sm" Text='<%# Eval("Quantity") %>' min="1" max="10" />
                                <asp:LinkButton runat="server" CommandName="Update" CommandArgument='<%# Eval("CartItemId") %>' CssClass="btn btn-ghost btn-xs" CausesValidation="false">Update</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Remove" CommandArgument='<%# Eval("CartItemId") %>' CssClass="btn btn-danger btn-xs" CausesValidation="false"
                                    OnClientClick="return confirm('Remove this item from your cart?');">Remove</asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <aside class="card">
            <h2>Order summary</h2>
            <asp:Panel ID="pnlCoupon" runat="server" CssClass="field" DefaultButton="btnApply">
                <label for="<%= txtCoupon.ClientID %>">Coupon code</label>
                <div class="input-row">
                    <asp:TextBox ID="txtCoupon" runat="server" CssClass="input" MaxLength="20" placeholder="Enter coupon code" style="text-transform:uppercase" />
                    <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnApply_Click" ValidationGroup="coupon" />
                </div>
                <asp:RequiredFieldValidator ID="rfvCoupon" runat="server" ControlToValidate="txtCoupon" ValidationGroup="coupon"
                    ErrorMessage="Enter a coupon code." CssClass="validator" Display="Dynamic" />
                <asp:Label ID="lblCoupon" runat="server" />
                <asp:LinkButton ID="btnRemoveCoupon" runat="server" Text="Remove coupon" OnClick="btnRemoveCoupon_Click" CausesValidation="false" Visible="false" />
            </asp:Panel>

            <div class="summary-row"><span>Subtotal</span><span><asp:Literal ID="litSubtotal" runat="server" /></span></div>
            <asp:Panel ID="pnlDiscount" runat="server" CssClass="summary-row" Visible="false">
                <span>Discount <asp:Literal ID="litCouponCode" runat="server" /></span><span class="discount">- <asp:Literal ID="litDiscount" runat="server" /></span>
            </asp:Panel>
            <div class="summary-row"><span>Delivery</span><span>Free</span></div>
            <div class="summary-row total"><span>Total</span><span><asp:Literal ID="litTotal" runat="server" /></span></div>
            <p class="muted" style="font-size:.85rem;margin:6px 0 14px">You will earn <strong><asp:Literal ID="litPoints" runat="server" /> points</strong> with this order.</p>

            <div class="sticky-cta">
                <asp:HyperLink ID="lnkCheckout" runat="server" NavigateUrl="~/Member/Checkout.aspx" CssClass="btn btn-accent btn-block">Proceed to checkout</asp:HyperLink>
            </div>
            <asp:Label ID="lblStockWarning" runat="server" CssClass="alert alert-warning" Visible="false"
                Text="Some items exceed the available stock. Please update them before checkout." />
            <a runat="server" href="~/Products.aspx" class="btn btn-ghost btn-block" style="margin-top:10px">Continue shopping</a>
        </aside>
    </asp:Panel>
</asp:Content>

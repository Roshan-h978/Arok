<%@ Page Title="Order confirmed" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="OrderConfirmation.aspx.cs" Inherits="Member_OrderConfirmation" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth">
        <asp:Panel ID="pnlNotFound" runat="server" CssClass="card empty" Visible="false">
            <h2>Order not found</h2>
            <a runat="server" href="~/Member/Orders.aspx" class="btn btn-dark">My orders</a>
        </asp:Panel>

        <asp:Panel ID="pnlOrder" runat="server" CssClass="card success-hero">
            <div class="checkmark"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5" /></svg></div>
            <h1><asp:Literal ID="litHeading" runat="server" Text="Payment successful" /></h1>
            <p class="muted">Thank you! Your order <strong>#<asp:Literal ID="litOrderId" runat="server" /></strong> has been placed and is now <span class="badge badge-pending">Pending</span></p>

            <asp:Panel ID="pnlMail" runat="server" CssClass="notice-mail">
                <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2" /><path d="M3 7l9 6 9-6" /></svg>
                <span><asp:Literal ID="litMail" runat="server" /></span>
            </asp:Panel>

            <div style="text-align:left;margin:18px 0">
                <div class="summary-row"><span><asp:Literal ID="litAmountLabel" runat="server" Text="Amount paid" /></span><strong><asp:Literal ID="litTotal" runat="server" /></strong></div>
                <div class="summary-row"><span>Payment method</span><span><asp:Literal ID="litPayment" runat="server" /></span></div>
                <div class="summary-row"><span>Deliver to</span><span style="text-align:right"><asp:Literal ID="litAddress" runat="server" /></span></div>
                <div class="summary-row"><span>Points earned</span><strong style="color:var(--accent-dark)">+<asp:Literal ID="litPoints" runat="server" /></strong></div>
            </div>

            <div class="btn-row">
                <asp:HyperLink ID="lnkTrack" runat="server" CssClass="btn btn-dark">Track this order</asp:HyperLink>
                <a runat="server" href="~/Products.aspx" class="btn btn-ghost">Continue shopping</a>
            </div>
        </asp:Panel>
    </div>
</asp:Content>

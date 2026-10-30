<%@ Page Title="Wishlist" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Wishlist.aspx.cs" Inherits="Member_Wishlist" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <h1>My wishlist</h1>
        <p>Shoes you saved for later.</p>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" CssClass="card empty" Visible="false">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z" /></svg>
        <h2>Your wishlist is empty</h2>
        <p class="muted">Tap &ldquo;Wishlist&rdquo; on any shoe to save it here.</p>
        <a runat="server" href="~/Products.aspx" class="btn btn-dark">Browse shoes</a>
    </asp:Panel>

    <div class="product-grid">
        <asp:Repeater ID="rptWishlist" runat="server" OnItemCommand="rptWishlist_ItemCommand">
            <ItemTemplate>
                <div class="stack">
                    <arok:ProductCard runat="server" Data='<%# Container.DataItem %>' />
                    <asp:LinkButton runat="server" CommandName="Remove" CommandArgument='<%# Eval("ProductId") %>' CssClass="btn btn-ghost btn-xs btn-block"
                        CausesValidation="false">Remove</asp:LinkButton>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>

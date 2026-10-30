<%@ Control Language="C#" AutoEventWireup="true" CodeFile="RecentlyViewed.ascx.cs" Inherits="Controls_RecentlyViewed" %>
<asp:Panel ID="pnlRecent" runat="server" CssClass="section recent">
    <div class="section-head">
        <h2><%= Ui.Encode(Title) %></h2>
    </div>
    <div class="h-scroll">
        <asp:Repeater ID="rptRecent" runat="server">
            <ItemTemplate>
                <a class="mini-card" href="<%# Ui.ProductUrl(Eval("ProductId")) %>">
                    <img src="<%# Ui.Img(Eval("ImageUrl")) %>" alt="<%# Ui.Encode(Eval("ProductName")) %>" loading="lazy" width="120" height="120" />
                    <span class="mini-name"><%# Ui.Encode(Eval("ProductName")) %></span>
                    <span class="mini-price"><%# Ui.Money(Eval("Price")) %></span>
                </a>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Panel>

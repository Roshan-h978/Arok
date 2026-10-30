<%@ Page Title="Shop" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Products.aspx.cs" Inherits="ProductsPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <h1><asp:Literal ID="litHeading" runat="server" Text="Shop all shoes" /></h1>
        <p>Search, filter by category and sort to find your perfect pair.</p>
    </div>

    <div class="toolbar">
        <asp:Panel ID="pnlSearch" runat="server" CssClass="toolbar-row" DefaultButton="btnSearch">
            <label for="<%= txtSearch.ClientID %>" class="sr-only">Search</label>
            <asp:TextBox ID="txtSearch" runat="server" TextMode="Search" CssClass="input" placeholder="Search by name, brand or type" MaxLength="60" />
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark" OnClick="btnSearch_Click" CausesValidation="false" />
        </asp:Panel>
        <div class="toolbar-row">
            <label for="<%= ddlSort.ClientID %>" class="label">Sort</label>
            <asp:DropDownList ID="ddlSort" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="ddlSort_SelectedIndexChanged">
                <asp:ListItem Value="new" Text="Newest first" />
                <asp:ListItem Value="price-asc" Text="Price: low to high" />
                <asp:ListItem Value="price-desc" Text="Price: high to low" />
                <asp:ListItem Value="rating" Text="Top rated" />
                <asp:ListItem Value="name" Text="Name A-Z" />
            </asp:DropDownList>
        </div>
    </div>

    <nav class="chip-row" aria-label="Categories">
        <asp:HyperLink ID="lnkAll" runat="server" CssClass="chip" Text="All" />
        <asp:Repeater ID="rptCategories" runat="server" EnableViewState="false">
            <ItemTemplate>
                <a class='<%# CategoryCss(Eval("CategoryId")) %>' href='<%# Ui.Encode(BuildUrl(Convert.ToInt32(Eval("CategoryId")), null, 1)) %>'><%# Ui.Encode(Eval("CategoryName")) %></a>
            </ItemTemplate>
        </asp:Repeater>
    </nav>

    <p class="result-count"><asp:Literal ID="litCount" runat="server" /></p>

    <div class="product-grid">
        <asp:Repeater ID="rptProducts" runat="server" EnableViewState="false">
            <ItemTemplate>
                <arok:ProductCard runat="server" Data='<%# Container.DataItem %>' />
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" CssClass="card empty" Visible="false">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7" /><path d="M20 20l-3.5-3.5" /></svg>
        <h2>No shoes found</h2>
        <p class="muted">Try another keyword or category.</p>
        <a runat="server" href="~/Products.aspx" class="btn btn-dark">Clear filters</a>
    </asp:Panel>

    <nav class="pager" aria-label="Pages">
        <asp:Literal ID="litPager" runat="server" />
    </nav>
</asp:Content>

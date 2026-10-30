<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="_Default" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Hero: short, muted, looping video (multimedia) with a pause button -->
    <section class="hero" aria-label="New season">
        <video class="hero-video" autoplay="autoplay" muted="muted" loop="loop" playsinline="playsinline" preload="metadata"
               poster="images/hero-poster.jpg" aria-hidden="true">
            <source src="media/hero.mp4" type="video/mp4" />
        </video>
        <div class="hero-content">
            <span class="eyebrow">New season 2026</span>
            <h1>Step into comfort.</h1>
            <p>Sneakers, runners, formal shoes and boots &ndash; delivered free to your door.</p>
            <a runat="server" href="~/Products.aspx" class="btn btn-accent">Shop now</a>
        </div>
        <button type="button" class="hero-toggle" id="heroToggle" aria-label="Pause background video">&#10074;&#10074;</button>
    </section>

    <asp:Panel ID="pnlSearch" runat="server" CssClass="search-bar" DefaultButton="btnSearch">
        <label for="<%= txtSearch.ClientID %>" class="sr-only">Search shoes</label>
        <asp:TextBox ID="txtSearch" runat="server" TextMode="Search" CssClass="input" placeholder="Search shoes, brands..." MaxLength="60" />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark" OnClick="btnSearch_Click" CausesValidation="false" />
    </asp:Panel>

    <!-- Categories (DataList) -->
    <section class="section">
        <div class="section-head">
            <h2>Shop by category</h2>
            <a runat="server" href="~/Products.aspx">View all</a>
        </div>
        <asp:DataList ID="dlCategories" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="cat-grid" EnableViewState="false">
            <ItemTemplate>
                <a class="cat-tile" href='<%# ResolveUrl("~/Products.aspx") + "?cat=" + Eval("CategoryId") %>'>
                    <img src='<%# Ui.Img(Eval("ImageUrl")) %>' alt="" width="64" height="64" loading="lazy" />
                    <%# Ui.Encode(Eval("CategoryName")) %>
                    <small><%# Eval("ProductCount") %> styles</small>
                </a>
            </ItemTemplate>
        </asp:DataList>
    </section>

    <!-- Featured / best rated (Repeater + ProductCard user control) -->
    <section class="section">
        <div class="section-head">
            <h2>Top rated</h2>
            <a href="Products.aspx?sort=rating">See more</a>
        </div>
        <div class="product-grid">
            <asp:Repeater ID="rptFeatured" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <arok:ProductCard runat="server" Data='<%# Container.DataItem %>' />
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </section>

    <section class="promo" aria-label="Welcome offer">
        <div>
            <strong>New here? Get 10% off your first pair.</strong><br />
            <small style="color:#c9ccd3">Register, then use the code at checkout.</small>
        </div>
        <code>WELCOME10</code>
    </section>

    <!-- New arrivals -->
    <section class="section">
        <div class="section-head">
            <h2>New arrivals</h2>
            <a href="Products.aspx?sort=new">See more</a>
        </div>
        <div class="product-grid">
            <asp:Repeater ID="rptNew" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <arok:ProductCard runat="server" Data='<%# Container.DataItem %>' />
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </section>

    <section class="section perks" aria-label="Why shop with Arok">
        <div class="perk">
            <span class="perk-icon"><svg viewBox="0 0 24 24"><path d="M3 7h11v9H3zM14 10h4l3 3v3h-7z" /><circle cx="7" cy="18" r="2" /><circle cx="17" cy="18" r="2" /></svg></span>
            <div><strong>Free delivery</strong><p>Track every order live.</p></div>
        </div>
        <div class="perk">
            <span class="perk-icon"><svg viewBox="0 0 24 24"><path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8L3.5 9.2l5.9-.9z" /></svg></span>
            <div><strong>Earn points</strong><p>1 point for every RM 10 &ndash; unlock Silver and Gold badges.</p></div>
        </div>
        <div class="perk">
            <span class="perk-icon"><svg viewBox="0 0 24 24"><path d="M20 12a8 8 0 1 1-3-6.2M20 4v5h-5" /></svg></span>
            <div><strong>Easy cancellation</strong><p>Cancel any pending order in one tap.</p></div>
        </div>
    </section>

    <arok:RecentlyViewed ID="recent" runat="server" Title="Recently viewed" />
</asp:Content>

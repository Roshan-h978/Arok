<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="_Default" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Hero: full-screen slideshow. The brand photo opens; featured pairs follow,
         each wiping across the whole hero. site.js drives it; without JS only the first slide shows. -->
    <section class="hero" aria-label="New season" data-pointer-scene data-hero-slides aria-roledescription="carousel">
        <div class="hero-slides">
            <figure class="hero-slide is-active" data-brand="Arok" data-name="The 2026 collection" data-price="" data-url="<%= ResolveUrl("~/Products.aspx") %>">
                <img src="images/hero-poster.jpg" alt="" width="1920" height="1080" fetchpriority="high" />
            </figure>
            <asp:Repeater ID="rptHeroSlides" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <figure class="hero-slide" data-brand="<%# Ui.Encode(Eval("Brand")) %>" data-name="<%# Ui.Encode(Eval("ProductName")) %>"
                        data-price="<%# Ui.Money(Eval("Price")) %>" data-url="<%# Ui.ProductUrl(Eval("ProductId")) %>">
                        <img src="<%# Ui.Img(Eval("ImageUrl")) %>" alt="" decoding="async" />
                    </figure>
                </ItemTemplate>
            </asp:Repeater>
            <svg class="hero-geo" aria-hidden="true" focusable="false">
                <rect class="geo-frame" pathLength="1" />
                <path class="geo-corners" />
                <line class="geo-floor" pathLength="1" />
            </svg>
        </div>
        <span class="hero-sheen" aria-hidden="true"></span>
        <div class="hero-content">
            <span class="eyebrow">The 2026 collection</span>
            <h1><span class="line"><span>Step into</span></span><span class="line"><span><em>comfort.</em></span></span></h1>
            <p>Sneakers, runners, formal shoes and boots, made for everyday wear and delivered free to your door.</p>
            <div class="hero-actions">
                <a runat="server" href="~/Products.aspx" class="btn btn-accent">Shop the collection</a>
                <a href="Products.aspx?sort=new" class="hero-link">New arrivals</a>
            </div>
        </div>
        <div class="hero-slide-ui" hidden>
            <a class="slide-caption" href="<%= ResolveUrl("~/Products.aspx") %>">
                <small>Arok</small>
                <strong>The 2026 collection</strong>
                <span class="slide-price"></span>
            </a>
            <div class="slide-nav">
                <span class="slide-count" aria-live="polite"><b>01</b> / <i>01</i></span>
                <span class="slide-bar" aria-hidden="true"><i></i></span>
                <button type="button" class="slide-btn" data-slide-prev aria-label="Previous photo">&larr;</button>
                <button type="button" class="slide-btn" data-slide-next aria-label="Next photo">&rarr;</button>
            </div>
        </div>
        <div class="hero-foot">
            <nav class="hero-shortcuts" aria-label="Shop shortcuts">
                <a runat="server" href="~/Products.aspx">Shop all</a>
                <a href="Products.aspx?sort=rating">Top rated</a>
                <a href="Products.aspx?sort=price-asc">Under budget</a>
            </nav>
            <button type="button" class="scroll-cue" data-scroll-to="#explore" aria-label="Scroll to the collection"><span>Explore</span> <i></i></button>
        </div>
    </section>

    <div class="marquee" id="explore" aria-hidden="true">
        <div class="marquee-track">
            <span>Free delivery across Malaysia</span><span>Live order tracking</span><span>Earn points on every pair</span><span>Cancel pending orders in one tap</span>
            <span>Free delivery across Malaysia</span><span>Live order tracking</span><span>Earn points on every pair</span><span>Cancel pending orders in one tap</span>
        </div>
    </div>

    <asp:Panel ID="pnlSearch" runat="server" CssClass="search-bar" DefaultButton="btnSearch">
        <label for="<%= txtSearch.ClientID %>" class="sr-only">Search shoes</label>
        <asp:TextBox ID="txtSearch" runat="server" TextMode="Search" CssClass="input" placeholder="Search shoes, brands..." MaxLength="60" />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark" OnClick="btnSearch_Click" CausesValidation="false" />
    </asp:Panel>

    <!-- Categories (DataList) -->
    <section class="section">
        <div class="section-head">
            <h2><small>01 / Categories</small>Shop by category</h2>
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
            <h2><small>02 / Best rated</small>Featured</h2>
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

    <!-- New arrivals -->
    <section class="section">
        <div class="section-head">
            <h2><small>03 / Just in</small>New arrivals</h2>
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
            <div><strong>Earn points</strong><p>1 point for every Rs 10 &ndash; unlock Silver and Gold badges.</p></div>
        </div>
        <div class="perk">
            <span class="perk-icon"><svg viewBox="0 0 24 24"><path d="M20 12a8 8 0 1 1-3-6.2M20 4v5h-5" /></svg></span>
            <div><strong>Easy cancellation</strong><p>Cancel any pending order in one tap.</p></div>
        </div>
    </section>

    <arok:RecentlyViewed ID="recent" runat="server" Title="Recently viewed" />
</asp:Content>

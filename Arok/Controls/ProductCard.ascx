<%@ Control Language="C#" AutoEventWireup="true" CodeFile="ProductCard.ascx.cs" Inherits="Controls_ProductCard" %>
<%@ Register Src="~/Controls/StarRating.ascx" TagPrefix="uc" TagName="StarRating" %>
<article class="product-card">
    <a class="product-link" href="<%= Ui.ProductUrl(ProductId) %>">
        <div class="product-img">
            <img src="<%= Ui.Img(ImageUrl) %>" alt="<%= Ui.Encode(Name) %>" loading="lazy" width="400" height="400" />
            <% if (Stock <= 0) { %><span class="tag tag-out">Sold out</span><% } else if (Stock <= 5) { %><span class="tag tag-low">Only <%= Stock %> left</span><% } %>
        </div>
        <div class="product-body">
            <span class="product-brand"><%= Ui.Encode(Brand) %></span>
            <h3 class="product-name"><%= Ui.Encode(Name) %></h3>
            <uc:StarRating ID="stars" runat="server" Compact="true" />
            <span class="product-price"><%= Ui.Money(Price) %></span>
        </div>
    </a>
</article>

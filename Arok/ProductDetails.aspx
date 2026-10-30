<%@ Page Title="Product details" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="ProductDetails.aspx.cs" Inherits="ProductDetailsPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlNotFound" runat="server" CssClass="card empty" Visible="false">
        <h2>Product not found</h2>
        <p class="muted">This shoe may have been removed from the store.</p>
        <a runat="server" href="~/Products.aspx" class="btn btn-dark">Back to shop</a>
    </asp:Panel>

    <asp:Panel ID="pnlProduct" runat="server">
        <div class="pd">
            <!-- Image gallery (main image + thumbnails, switched by JavaScript) -->
            <div class="pd-gallery">
                <div class="gallery-main">
                    <asp:Image ID="galleryMain" runat="server" ClientIDMode="Static" Width="600" Height="600" />
                </div>
                <div class="thumbs">
                    <asp:Repeater ID="rptThumbs" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <button type="button" class='thumb<%# Container.ItemIndex == 0 ? " active" : "" %>' data-src='<%# Ui.Encode(Container.DataItem) %>' aria-label='View image <%# Container.ItemIndex + 1 %>'>
                                <img src='<%# Ui.Encode(Container.DataItem) %>' alt="" width="64" height="64" />
                            </button>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <div class="pd-info">
                <span class="eyebrow"><asp:Literal ID="litBrand" runat="server" /></span>
                <h1><asp:Literal ID="litName" runat="server" /></h1>
                <arok:StarRating ID="ratingSummary" runat="server" />
                <div class="pd-price"><asp:Literal ID="litPrice" runat="server" /></div>
                <div class="pd-meta">
                    <asp:Label ID="lblStock" runat="server" />
                    <span>Free delivery &middot; 2-4 working days</span>
                </div>
                <p><asp:Literal ID="litDescription" runat="server" /></p>

                <asp:Panel ID="pnlBuy" runat="server" CssClass="form">
                    <div class="field">
                        <span class="label" id="sizeLabel">Select size (EU)</span>
                        <asp:RadioButtonList ID="rblSize" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="pills" aria-labelledby="sizeLabel" />
                        <asp:RequiredFieldValidator ID="rfvSize" runat="server" ControlToValidate="rblSize" ValidationGroup="buy"
                            ErrorMessage="Please choose a size." CssClass="validator" Display="Dynamic" />
                    </div>
                    <div class="field">
                        <label for="<%= txtQty.ClientID %>">Quantity</label>
                        <div class="stepper">
                            <button type="button" data-step="-1" aria-label="Decrease quantity">&minus;</button>
                            <asp:TextBox ID="txtQty" runat="server" TextMode="Number" Text="1" min="1" max="10" />
                            <button type="button" data-step="1" aria-label="Increase quantity">+</button>
                        </div>
                        <asp:RequiredFieldValidator ID="rfvQty" runat="server" ControlToValidate="txtQty" ValidationGroup="buy"
                            ErrorMessage="Enter a quantity." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvQty" runat="server" ControlToValidate="txtQty" ValidationGroup="buy" Type="Integer"
                            MinimumValue="1" MaximumValue="10" CssClass="validator" Display="Dynamic" />
                    </div>
                    <div class="pd-actions">
                        <asp:Button ID="btnAddToCart" runat="server" Text="Add to Cart" CssClass="btn btn-accent btn-block"
                            ValidationGroup="buy" OnClick="btnAddToCart_Click" />
                        <asp:LinkButton ID="btnWishlist" runat="server" CssClass="btn btn-outline wish-btn" CausesValidation="false"
                            OnClick="btnWishlist_Click" />
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlSoldOut" runat="server" Visible="false">
                    <div class="alert alert-warning">This shoe is sold out right now. Save it to your wishlist and check back soon.</div>
                    <asp:LinkButton ID="btnWishlistSoldOut" runat="server" CssClass="btn btn-outline btn-block wish-btn" CausesValidation="false"
                        OnClick="btnWishlist_Click" />
                </asp:Panel>
            </div>
        </div>

        <!-- Customer reviews -->
        <section class="section card">
            <div class="card-title">
                <h2>Customer reviews</h2>
                <arok:StarRating ID="ratingReviews" runat="server" Compact="true" />
            </div>
            <asp:Repeater ID="rptReviews" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <div class="review">
                        <div class="review-head">
                            <strong><%# Ui.Encode(Eval("FullName")) %></strong>
                            <small><%# Ui.Date(Eval("CreatedAt")) %></small>
                        </div>
                        <arok:StarRating runat="server" Value='<%# Convert.ToDecimal(Eval("Stars")) %>' Count="1" ShowCount="false" Compact="true" />
                        <p><%# Ui.Encode(Eval("Comment")) %></p>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnlNoReviews" runat="server" Visible="false">
                <p class="muted">No reviews yet. Members can rate this shoe after their order is delivered.</p>
            </asp:Panel>
        </section>

        <!-- Related products -->
        <asp:Panel ID="pnlRelated" runat="server" CssClass="section">
            <div class="section-head"><h2>You may also like</h2></div>
            <div class="product-grid">
                <asp:Repeater ID="rptRelated" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <arok:ProductCard runat="server" Data='<%# Container.DataItem %>' />
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </asp:Panel>

        <arok:RecentlyViewed ID="recent" runat="server" />
    </asp:Panel>
</asp:Content>

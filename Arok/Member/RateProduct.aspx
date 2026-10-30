<%@ Page Title="Rate product" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="RateProduct.aspx.cs" Inherits="Member_RateProduct" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth">
        <div class="auth-head">
            <h1>Rate your purchase</h1>
            <p class="muted">Your rating helps other shoppers choose the right pair.</p>
        </div>

        <asp:Panel ID="pnlBlocked" runat="server" CssClass="card empty" Visible="false">
            <h2><asp:Literal ID="litBlocked" runat="server" /></h2>
            <a runat="server" href="~/Member/Orders.aspx" class="btn btn-dark">Back to my orders</a>
        </asp:Panel>

        <asp:Panel ID="pnlForm" runat="server" CssClass="card form" DefaultButton="btnSubmit">
            <div class="line-item" style="border:0;padding-top:0">
                <asp:Image ID="imgProduct" runat="server" Width="76" Height="76" />
                <div>
                    <h3><asp:Literal ID="litProduct" runat="server" /></h3>
                    <div class="line-meta">Order #<asp:Literal ID="litOrder" runat="server" /> &middot; Delivered</div>
                </div>
            </div>

            <fieldset class="field" style="border:0;padding:0;margin:0">
                <legend class="label">Your rating (1 to 5 stars)</legend>
                <asp:RadioButtonList ID="rblStars" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="star-input" />
                <asp:RequiredFieldValidator ID="rfvStars" runat="server" ControlToValidate="rblStars" ValidationGroup="rate"
                    ErrorMessage="Please choose 1 to 5 stars." CssClass="validator" Display="Dynamic" />
            </fieldset>

            <div class="field">
                <label for="<%= txtComment.ClientID %>">Comment (optional)</label>
                <asp:TextBox ID="txtComment" runat="server" TextMode="MultiLine" Rows="4" CssClass="input" MaxLength="500"
                    placeholder="How is the fit, comfort and quality?" />
                <asp:RegularExpressionValidator ID="revComment" runat="server" ControlToValidate="txtComment" ValidationGroup="rate"
                    ValidationExpression="^[\s\S]{0,500}$" ErrorMessage="Comment can be at most 500 characters." CssClass="validator" Display="Dynamic" />
            </div>

            <asp:Button ID="btnSubmit" runat="server" Text="Submit rating" CssClass="btn btn-accent btn-block" OnClick="btnSubmit_Click" ValidationGroup="rate" />
        </asp:Panel>
    </div>
</asp:Content>

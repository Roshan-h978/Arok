<%@ Page Title="My account" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="Member_Profile" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head page-head-row">
        <div>
            <h1>Hi, <asp:Literal ID="litFirstName" runat="server" /></h1>
            <p>Manage your profile, password and loyalty rewards.</p>
        </div>
        <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn btn-danger btn-sm" OnClick="btnLogout_Click" CausesValidation="false">Log out</asp:LinkButton>
    </div>

    <div class="layout-aside">
        <div class="stack">
            <!-- Loyalty points & badge (gamification) -->
            <section class="loyalty" aria-label="Loyalty points">
                <div class="card-title">
                    <small>Arok Rewards</small>
                    <span class="badge-medal"><span class='medal medal-<%= BadgeName.ToLowerInvariant() %>'></span><%= BadgeName %> member</span>
                </div>
                <div class="points"><asp:Literal ID="litPoints" runat="server" /> <small>points</small></div>
                <div class="meter" role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-valuenow="<%= Progress %>"><span style="width:<%= Progress %>%"></span></div>
                <small><asp:Literal ID="litNextBadge" runat="server" /></small>
            </section>

            <nav class="quick-links" aria-label="Shortcuts">
                <a runat="server" href="~/Member/Orders.aspx"><strong><asp:Literal ID="litOrders" runat="server" /></strong>Orders</a>
                <a runat="server" href="~/Member/Wishlist.aspx"><strong><asp:Literal ID="litWishlist" runat="server" /></strong>Wishlist</a>
                <a runat="server" href="~/Member/Cart.aspx"><strong><asp:Literal ID="litCart" runat="server" /></strong>In cart</a>
            </nav>

            <!-- Edit profile -->
            <asp:Panel ID="pnlProfile" runat="server" CssClass="card form" DefaultButton="btnSave">
                <h2>Profile details</h2>
                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">Email (login)</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="input" ReadOnly="true" />
                </div>
                <div class="field">
                    <label for="<%= txtName.ClientID %>">Full name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="profile"
                        ErrorMessage="Full name is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revName" runat="server" ControlToValidate="txtName" ValidationGroup="profile"
                        ValidationExpression="^[A-Za-z][A-Za-z .'\-]{1,99}$" ErrorMessage="Use letters and spaces only." CssClass="validator" Display="Dynamic" />
                </div>
                <div class="field">
                    <label for="<%= txtPhone.ClientID %>">Phone</label>
                    <asp:TextBox ID="txtPhone" runat="server" TextMode="Phone" CssClass="input" MaxLength="15" />
                    <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="profile"
                        ErrorMessage="Phone number is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="profile"
                        ValidationExpression="^\+?[0-9]{9,14}$" ErrorMessage="Phone must be 9-14 digits." CssClass="validator" Display="Dynamic" />
                </div>
                <div class="field">
                    <label for="<%= txtAddress.ClientID %>">Delivery address</label>
                    <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" Rows="3" CssClass="input" MaxLength="255" />
                    <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="profile"
                        ErrorMessage="Delivery address is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="profile"
                        ValidationExpression="^[\s\S]{10,255}$" ErrorMessage="Address must be 10-255 characters." CssClass="validator" Display="Dynamic" />
                </div>
                <asp:Button ID="btnSave" runat="server" Text="Save changes" CssClass="btn btn-dark" OnClick="btnSave_Click" ValidationGroup="profile" />
            </asp:Panel>
        </div>

        <!-- Change password -->
        <asp:Panel ID="pnlPassword" runat="server" CssClass="card form" DefaultButton="btnPassword">
            <h2>Change password</h2>
            <asp:Label ID="lblPwdError" runat="server" CssClass="alert alert-error" Visible="false" />
            <div class="field">
                <label for="<%= txtCurrent.ClientID %>">Current password</label>
                <asp:TextBox ID="txtCurrent" runat="server" TextMode="Password" CssClass="input" autocomplete="current-password" />
                <asp:RequiredFieldValidator ID="rfvCurrent" runat="server" ControlToValidate="txtCurrent" ValidationGroup="pwd"
                    ErrorMessage="Enter your current password." CssClass="validator" Display="Dynamic" />
            </div>
            <div class="field">
                <label for="<%= txtNew.ClientID %>">New password</label>
                <asp:TextBox ID="txtNew" runat="server" TextMode="Password" CssClass="input" autocomplete="new-password" />
                <asp:RequiredFieldValidator ID="rfvNew" runat="server" ControlToValidate="txtNew" ValidationGroup="pwd"
                    ErrorMessage="Enter a new password." CssClass="validator" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revNew" runat="server" ControlToValidate="txtNew" ValidationGroup="pwd"
                    ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,50}$" ErrorMessage="Use 8+ characters with a letter and a number."
                    CssClass="validator" Display="Dynamic" />
            </div>
            <div class="field">
                <label for="<%= txtConfirm.ClientID %>">Confirm new password</label>
                <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="input" autocomplete="new-password" />
                <asp:CompareValidator ID="cmpNew" runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtNew" ValidationGroup="pwd"
                    ErrorMessage="Passwords do not match." CssClass="validator" Display="Dynamic" />
                <asp:RequiredFieldValidator ID="rfvConfirm" runat="server" ControlToValidate="txtConfirm" ValidationGroup="pwd"
                    ErrorMessage="Please confirm the new password." CssClass="validator" Display="Dynamic" />
            </div>
            <asp:Button ID="btnPassword" runat="server" Text="Update password" CssClass="btn btn-outline" OnClick="btnPassword_Click" ValidationGroup="pwd" />
        </asp:Panel>
    </div>
</asp:Content>

<%@ Page Title="Feedback" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Feedback.aspx.cs" Inherits="FeedbackPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth">
        <div class="auth-head">
            <h1>Tell us what you think</h1>
            <p class="muted">Comments and suggestions help us make Arok better. No account needed.</p>
        </div>

        <asp:Panel ID="pnlThanks" runat="server" CssClass="card success-hero" Visible="false">
            <div class="checkmark"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5" /></svg></div>
            <h2>Thank you!</h2>
            <p class="muted">Your feedback has been sent to the Arok team.</p>
            <div class="btn-row">
                <a runat="server" href="~/Products.aspx" class="btn btn-dark">Continue shopping</a>
                <a runat="server" href="~/Feedback.aspx" class="btn btn-ghost">Send another</a>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlForm" runat="server" CssClass="card form" DefaultButton="btnSend">
            <div class="field">
                <label for="<%= txtName.ClientID %>">Your name</label>
                <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" autocomplete="name" />
                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="fb"
                    ErrorMessage="Please enter your name." CssClass="validator" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revName" runat="server" ControlToValidate="txtName" ValidationGroup="fb"
                    ValidationExpression="^[\s\S]{2,100}$" ErrorMessage="Name must be 2-100 characters." CssClass="validator" Display="Dynamic" />
            </div>
            <div class="field">
                <label for="<%= txtEmail.ClientID %>">Email</label>
                <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input" MaxLength="150" autocomplete="email" />
                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="fb"
                    ErrorMessage="Please enter your email." CssClass="validator" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="fb"
                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter a valid email address." CssClass="validator" Display="Dynamic" />
            </div>
            <div class="field">
                <label for="<%= txtMessage.ClientID %>">Comments or suggestions</label>
                <asp:TextBox ID="txtMessage" runat="server" TextMode="MultiLine" Rows="6" CssClass="input" MaxLength="1000" />
                <span class="hint">10 to 1000 characters.</span>
                <asp:RequiredFieldValidator ID="rfvMessage" runat="server" ControlToValidate="txtMessage" ValidationGroup="fb"
                    ErrorMessage="Please write your message." CssClass="validator" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revMessage" runat="server" ControlToValidate="txtMessage" ValidationGroup="fb"
                    ValidationExpression="^[\s\S]{10,1000}$" ErrorMessage="Message must be 10-1000 characters." CssClass="validator" Display="Dynamic" />
            </div>
            <asp:Button ID="btnSend" runat="server" Text="Send feedback" CssClass="btn btn-dark btn-block" OnClick="btnSend_Click" ValidationGroup="fb" />
        </asp:Panel>
    </div>
</asp:Content>

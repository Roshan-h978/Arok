<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="LoginPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth">
        <div class="auth-head">
            <h1>Welcome back</h1>
            <p class="muted">Log in to shop, track orders and collect points.</p>
        </div>

        <asp:Panel ID="pnlDenied" runat="server" CssClass="alert alert-warning" Visible="false">
            You do not have permission to open that page. Please log in with an administrator account.
        </asp:Panel>

        <div class="card">
            <asp:Panel ID="pnlLogin" runat="server" CssClass="form" DefaultButton="btnLogin">
                <asp:Label ID="lblError" runat="server" CssClass="alert alert-error" Visible="false" role="alert" />

                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input" MaxLength="150" autocomplete="username" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required."
                        CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Enter a valid email address."
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                </div>

                <div class="field">
                    <label for="<%= txtPassword.ClientID %>">Password</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="input" MaxLength="50" autocomplete="current-password" />
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required."
                        CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                </div>

                <asp:CheckBox ID="chkRemember" runat="server" Text="Keep me logged in for 7 days" CssClass="check" />

                <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn btn-dark btn-block" OnClick="btnLogin_Click" ValidationGroup="login" />
            </asp:Panel>

            <p style="text-align:center;margin:16px 0 0">New to Arok?
                <asp:HyperLink ID="lnkRegister" runat="server" NavigateUrl="~/Register.aspx">Create an account</asp:HyperLink>
            </p>
        </div>

        <div class="demo-box">
            <strong>Test accounts (see ReadMe.html)</strong><br />
            Admin: <code>admin@arok.com</code> / <code>Admin@123</code><br />
            Member: <code>member@arok.com</code> / <code>Member@123</code>
        </div>
    </div>
</asp:Content>

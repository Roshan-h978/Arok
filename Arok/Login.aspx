<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="LoginPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth auth-login">
        <section class="auth-intro" aria-labelledby="loginIntroTitle">
            <img class="auth-photo" runat="server" src="~/images/hero-poster.jpg" alt="" width="1920" height="1080" />
            <img runat="server" src="~/images/logo-light.svg" alt="Arok" width="126" height="28" />
            <div class="auth-intro-copy">
                <span class="eyebrow">Your Arok account</span>
                <h1 id="loginIntroTitle">Good to have you back.</h1>
                <p>Sign in to keep your orders, favourite pairs and rewards together.</p>
            </div>
            <ul class="auth-benefits">
                <li><span class="auth-benefit-icon" aria-hidden="true">&#10003;</span> Track every order</li>
                <li><span class="auth-benefit-icon" aria-hidden="true">&#10003;</span> Pick up where you left off</li>
            </ul>
            <span class="auth-orbit" aria-hidden="true"></span>
        </section>

        <section class="card auth-login-card" aria-labelledby="loginTitle">
            <asp:Panel ID="pnlDenied" runat="server" CssClass="alert alert-warning" Visible="false" role="alert">
                You do not have permission to open that page. Please use an administrator account.
            </asp:Panel>

            <div class="auth-card-head">
                <span class="auth-card-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" /><path d="M4 21c0-4 4-6 8-6s8 2 8 6" /></svg>
                </span>
                <span class="eyebrow">Account access</span>
                <h2 id="loginTitle">Welcome back</h2>
                <p class="muted">Enter your details to continue.</p>
            </div>

            <asp:Panel ID="pnlLogin" runat="server" CssClass="form auth-login-form" DefaultButton="btnLogin">
                <asp:Label ID="lblError" runat="server" CssClass="alert alert-error" Visible="false" role="alert" />

                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">Email address</label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input" MaxLength="150" autocomplete="username" placeholder="you@example.com" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required."
                        CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Enter a valid email address."
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                </div>

                <div class="field">
                    <label for="<%= txtPassword.ClientID %>">Password</label>
                    <div class="password-control">
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="input" MaxLength="50" autocomplete="current-password" placeholder="Enter your password" />
                        <button type="button" class="password-toggle" data-password-toggle data-target="<%= txtPassword.ClientID %>"
                            aria-controls="<%= txtPassword.ClientID %>" aria-pressed="false" aria-label="Show password">Show</button>
                    </div>
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required."
                        CssClass="validator" Display="Dynamic" ValidationGroup="login" />
                </div>

                <asp:CheckBox ID="chkRemember" runat="server" Text="Keep me logged in for 7 days" CssClass="check auth-remember" />
                <asp:Button ID="btnLogin" runat="server" Text="Log in to Arok" CssClass="btn btn-dark btn-block auth-submit" OnClick="btnLogin_Click" ValidationGroup="login" />
            </asp:Panel>

            <p class="auth-register">New to Arok? <asp:HyperLink ID="lnkRegister" runat="server" NavigateUrl="~/Register.aspx">Create an account</asp:HyperLink></p>
        </section>
    </div>
</asp:Content>

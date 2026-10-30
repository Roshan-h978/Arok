<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Register.aspx.cs" Inherits="RegisterPage" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="auth">
        <div class="auth-head">
            <h1>Create your account</h1>
            <p class="muted">Members can buy online, track deliveries, keep a wishlist and earn loyalty points.</p>
        </div>

        <div class="card">
            <asp:Panel ID="pnlForm" runat="server" CssClass="form" DefaultButton="btnRegister">
                <asp:ValidationSummary ID="vsRegister" runat="server" CssClass="validation-summary" ValidationGroup="reg"
                    HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <div class="field">
                    <label for="<%= txtName.ClientID %>">Full name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" autocomplete="name" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="reg"
                        ErrorMessage="Full name is required." Text="Full name is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revName" runat="server" ControlToValidate="txtName" ValidationGroup="reg"
                        ValidationExpression="^[A-Za-z][A-Za-z .'\-]{1,99}$" ErrorMessage="Name can contain letters, spaces, dots, apostrophes and hyphens only."
                        Text="Use letters and spaces only." CssClass="validator" Display="Dynamic" />
                </div>

                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input" MaxLength="150" autocomplete="email" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="reg"
                        ErrorMessage="Email is required." Text="Email is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="reg"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter a valid email address."
                        Text="Enter a valid email address." CssClass="validator" Display="Dynamic" />
                    <asp:CustomValidator ID="cvEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="reg"
                        OnServerValidate="cvEmail_ServerValidate" ErrorMessage="This email is already registered."
                        Text="This email is already registered. Try logging in." CssClass="validator" Display="Dynamic" />
                </div>

                <div class="field">
                    <label for="<%= txtPhone.ClientID %>">Phone</label>
                    <asp:TextBox ID="txtPhone" runat="server" TextMode="Phone" CssClass="input" MaxLength="15" autocomplete="tel" placeholder="e.g. 0123456789" />
                    <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="reg"
                        ErrorMessage="Phone number is required." Text="Phone number is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="reg"
                        ValidationExpression="^\+?[0-9]{9,14}$" ErrorMessage="Phone must be 9-14 digits (an optional + at the start)."
                        Text="Phone must be 9-14 digits." CssClass="validator" Display="Dynamic" />
                </div>

                <div class="field">
                    <label for="<%= txtAddress.ClientID %>">Delivery address</label>
                    <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" Rows="3" CssClass="input" MaxLength="255" autocomplete="street-address" />
                    <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="reg"
                        ErrorMessage="Delivery address is required." Text="Delivery address is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="reg"
                        ValidationExpression="^[\s\S]{10,255}$" ErrorMessage="Address must be 10-255 characters."
                        Text="Address must be 10-255 characters." CssClass="validator" Display="Dynamic" />
                </div>

                <div class="field">
                    <label for="<%= txtPassword.ClientID %>">Password</label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="input" MaxLength="50" autocomplete="new-password" />
                    <span class="hint">At least 8 characters with a letter and a number.</span>
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" ValidationGroup="reg"
                        ErrorMessage="Password is required." Text="Password is required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPassword" runat="server" ControlToValidate="txtPassword" ValidationGroup="reg"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,50}$" ErrorMessage="Password needs 8+ characters including a letter and a number."
                        Text="Use 8+ characters with a letter and a number." CssClass="validator" Display="Dynamic" />
                </div>

                <div class="field">
                    <label for="<%= txtConfirm.ClientID %>">Confirm password</label>
                    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="input" MaxLength="50" autocomplete="new-password" />
                    <asp:RequiredFieldValidator ID="rfvConfirm" runat="server" ControlToValidate="txtConfirm" ValidationGroup="reg"
                        ErrorMessage="Please confirm your password." Text="Please confirm your password." CssClass="validator" Display="Dynamic" />
                    <asp:CompareValidator ID="cmpPassword" runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword" ValidationGroup="reg"
                        ErrorMessage="Passwords do not match." Text="Passwords do not match." CssClass="validator" Display="Dynamic" />
                </div>

                <div>
                    <asp:CheckBox ID="chkTerms" runat="server" CssClass="check" Text="I agree to the Arok terms of use and privacy policy." />
                    <asp:CustomValidator ID="cvTerms" runat="server" ValidationGroup="reg" ClientValidationFunction="validateTerms"
                        OnServerValidate="cvTerms_ServerValidate" ErrorMessage="You must accept the terms to register."
                        Text="Please accept the terms." CssClass="validator" Display="Dynamic" />
                </div>

                <asp:Button ID="btnRegister" runat="server" Text="Create account" CssClass="btn btn-accent btn-block" OnClick="btnRegister_Click" ValidationGroup="reg" />
            </asp:Panel>
            <p style="text-align:center;margin:16px 0 0">Already a member? <a runat="server" href="~/Login.aspx">Log in</a></p>
        </div>
    </div>
</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        function validateTerms(source, args) {
            args.IsValid = document.getElementById("<%= chkTerms.ClientID %>").checked;
        }
    </script>
</asp:Content>

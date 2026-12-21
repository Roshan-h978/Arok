<%@ Page Title="Checkout" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Checkout.aspx.cs" Inherits="Member_Checkout" %>

<asp:Content ID="cMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-head">
        <h1>Checkout</h1>
        <p>Confirm your delivery details and payment method.</p>
    </div>

    <div class="layout-aside">
        <asp:Panel ID="pnlForm" runat="server" CssClass="stack" DefaultButton="btnPlaceOrder">
            <asp:ValidationSummary ID="vsCheckout" runat="server" CssClass="validation-summary" ValidationGroup="checkout"
                HeaderText="Please check the following:" />
            <asp:Label ID="lblError" runat="server" CssClass="alert alert-error" Visible="false" role="alert" />

            <section class="card form">
                <h2>Shipping details</h2>
                <div class="field">
                    <label for="<%= txtName.ClientID %>">Recipient name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" autocomplete="name" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="checkout"
                        ErrorMessage="Recipient name is required." Text="Required." CssClass="validator" Display="Dynamic" />
                </div>
                <div class="field">
                    <label for="<%= txtPhone.ClientID %>">Contact phone</label>
                    <asp:TextBox ID="txtPhone" runat="server" TextMode="Phone" CssClass="input" MaxLength="15" autocomplete="tel" />
                    <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="checkout"
                        ErrorMessage="Contact phone is required." Text="Required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="checkout"
                        ValidationExpression="^\+?[0-9]{9,14}$" ErrorMessage="Phone must be 9-14 digits." Text="Phone must be 9-14 digits."
                        CssClass="validator" Display="Dynamic" />
                </div>
                <div class="field">
                    <label for="<%= txtAddress.ClientID %>">Delivery address</label>
                    <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" Rows="3" CssClass="input" MaxLength="255" autocomplete="street-address" />
                    <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="checkout"
                        ErrorMessage="Delivery address is required." Text="Required." CssClass="validator" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revAddress" runat="server" ControlToValidate="txtAddress" ValidationGroup="checkout"
                        ValidationExpression="^[\s\S]{10,255}$" ErrorMessage="Address must be 10-255 characters." Text="Address must be 10-255 characters."
                        CssClass="validator" Display="Dynamic" />
                </div>
            </section>

            <section class="card form">
                <h2>Payment method</h2>
                <asp:RadioButtonList ID="rblPayment" runat="server" RepeatLayout="Flow" RepeatDirection="Vertical" CssClass="pay-options">
                    <asp:ListItem Text="Credit / Debit Card" Value="Credit / Debit Card" Selected="True" />
                    <asp:ListItem Text="Online Banking (FPX)" Value="Online Banking" />
                    <asp:ListItem Text="Cash on Delivery" Value="Cash on Delivery" />
                </asp:RadioButtonList>
                <asp:RequiredFieldValidator ID="rfvPayment" runat="server" ControlToValidate="rblPayment" ValidationGroup="checkout"
                    ErrorMessage="Choose a payment method." CssClass="validator" Display="Dynamic" />

                <div id="cardFields" class="form">
                    <div class="field">
                        <label for="<%= txtCardNumber.ClientID %>">Card number</label>
                        <asp:TextBox ID="txtCardNumber" runat="server" CssClass="input" MaxLength="19" inputmode="numeric" autocomplete="cc-number" placeholder="1234 5678 9012 3456" />
                        <asp:CustomValidator ID="cvCardNumber" runat="server" ControlToValidate="txtCardNumber" ValidateEmptyText="true" ValidationGroup="checkout"
                            ClientValidationFunction="validateCardNumber" OnServerValidate="cvCardNumber_ServerValidate"
                            ErrorMessage="Enter a 16-digit card number." Text="Enter a 16-digit card number." CssClass="validator" Display="Dynamic" />
                    </div>
                    <div class="field-row">
                        <div class="field">
                            <label for="<%= txtExpiry.ClientID %>">Expiry (MM/YY)</label>
                            <asp:TextBox ID="txtExpiry" runat="server" CssClass="input" MaxLength="5" inputmode="numeric" autocomplete="cc-exp" placeholder="MM/YY" />
                            <asp:CustomValidator ID="cvExpiry" runat="server" ControlToValidate="txtExpiry" ValidateEmptyText="true" ValidationGroup="checkout"
                                ClientValidationFunction="validateExpiry" OnServerValidate="cvExpiry_ServerValidate"
                                ErrorMessage="Enter a future expiry date as MM/YY." Text="Use a future MM/YY." CssClass="validator" Display="Dynamic" />
                        </div>
                        <div class="field">
                            <label for="<%= txtCvv.ClientID %>">CVV</label>
                            <asp:TextBox ID="txtCvv" runat="server" TextMode="Password" CssClass="input" MaxLength="4" inputmode="numeric" autocomplete="cc-csc" />
                            <asp:CustomValidator ID="cvCvv" runat="server" ControlToValidate="txtCvv" ValidateEmptyText="true" ValidationGroup="checkout"
                                ClientValidationFunction="validateCvv" OnServerValidate="cvCvv_ServerValidate"
                                ErrorMessage="Enter the 3 or 4 digit CVV." Text="3-4 digits." CssClass="validator" Display="Dynamic" />
                        </div>
                    </div>
                    <p class="hint muted" style="font-size:.8rem;margin:0">Online card processing is not configured. Card details are not charged or stored.</p>
                </div>
            </section>
        </asp:Panel>

        <aside class="card">
            <h2>Your order</h2>
            <asp:Repeater ID="rptItems" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <div class="line-item">
                        <img src='<%# Ui.Img(Eval("ImageUrl")) %>' alt="" width="76" height="76" />
                        <div>
                            <div class="line-top"><h3><%# Ui.Encode(Eval("ProductName")) %></h3><strong><%# Ui.Money(Eval("LineTotal")) %></strong></div>
                            <div class="line-meta">Size <%# Eval("Size") %> &middot; Qty <%# Eval("Quantity") %></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <div class="summary-row"><span>Subtotal</span><span><asp:Literal ID="litSubtotal" runat="server" /></span></div>
            <asp:Panel ID="pnlDiscount" runat="server" CssClass="summary-row" Visible="false">
                <span>Discount (<asp:Literal ID="litCoupon" runat="server" />)</span><span class="discount">- <asp:Literal ID="litDiscount" runat="server" /></span>
            </asp:Panel>
            <div class="summary-row"><span>Delivery</span><span>Free</span></div>
            <div class="summary-row total"><span>Total payable</span><span><asp:Literal ID="litTotal" runat="server" /></span></div>
            <div class="sticky-cta" style="margin-top:14px">
                <asp:Button ID="btnPlaceOrder" runat="server" Text="Place order" CssClass="btn btn-accent btn-block"
                    OnClick="btnPlaceOrder_Click" ValidationGroup="checkout" />
            </div>
            <a runat="server" href="~/Member/Cart.aspx" class="btn btn-ghost btn-block" style="margin-top:10px">Back to cart</a>
        </aside>
    </div>
</asp:Content>

<asp:Content ID="cScript" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        function isCardPayment() {
            var checked = document.querySelector(".pay-options input:checked");
            return checked && checked.value === "Credit / Debit Card";
        }
        function validateCardNumber(source, args) {
            args.IsValid = !isCardPayment() || /^(\d{4} ?){3}\d{4}$/.test(args.Value.trim());
        }
        function validateExpiry(source, args) {
            if (!isCardPayment()) { args.IsValid = true; return; }
            var m = /^(0[1-9]|1[0-2])\/(\d{2})$/.exec(args.Value.trim());
            if (!m) { args.IsValid = false; return; }
            var now = new Date(), year = 2000 + parseInt(m[2], 10), month = parseInt(m[1], 10);
            args.IsValid = year > now.getFullYear() || (year === now.getFullYear() && month >= now.getMonth() + 1);
        }
        function validateCvv(source, args) {
            args.IsValid = !isCardPayment() || /^\d{3,4}$/.test(args.Value.trim());
        }
    </script>
</asp:Content>

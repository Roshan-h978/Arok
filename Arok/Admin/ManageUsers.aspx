<%@ Page Title="Manage users" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="ManageUsers.aspx.cs" Inherits="Admin_ManageUsers" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="page-head">
        <span class="eyebrow">Website management</span>
        <h1>Users</h1>
        <p>View, edit, deactivate or delete accounts. Users with order history are deactivated instead of deleted.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" Visible="false" role="status" />

    <asp:Panel ID="pnlSearch" runat="server" CssClass="toolbar-admin" DefaultButton="btnSearch">
        <label for="<%= txtSearch.ClientID %>" class="sr-only">Search users</label>
        <asp:TextBox ID="txtSearch" runat="server" CssClass="input" placeholder="Search by name or email" MaxLength="60" />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-ghost" OnClick="btnSearch_Click" CausesValidation="false" />
    </asp:Panel>

    <!-- Read: selected user details (DetailsView) -->
    <asp:Panel ID="pnlDetails" runat="server" CssClass="card section" Visible="false">
        <div class="card-title">
            <h2>User details</h2>
            <asp:LinkButton ID="btnClose" runat="server" CssClass="btn btn-ghost btn-xs" OnClick="btnClose_Click" CausesValidation="false">Close</asp:LinkButton>
        </div>
        <asp:DetailsView ID="dvUser" runat="server" DataSourceID="odsUserDetails" AutoGenerateRows="false" CssClass="details" GridLines="None">
            <Fields>
                <asp:BoundField DataField="UserId" HeaderText="User ID" />
                <asp:BoundField DataField="FullName" HeaderText="Name" />
                <asp:BoundField DataField="Email" HeaderText="Email" />
                <asp:BoundField DataField="Phone" HeaderText="Phone" NullDisplayText="-" />
                <asp:BoundField DataField="Address" HeaderText="Address" NullDisplayText="-" />
                <asp:BoundField DataField="Role" HeaderText="Role" />
                <asp:TemplateField HeaderText="Loyalty">
                    <ItemTemplate><%# Eval("Points") %> points &middot; <%# Ui.BadgeName(Convert.ToInt32(Eval("Points"))) %> badge</ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="OrderCount" HeaderText="Orders" />
                <asp:TemplateField HeaderText="Total spent">
                    <ItemTemplate><%# Ui.Money(Eval("TotalSpent")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="CreatedAt" HeaderText="Joined" DataFormatString="{0:dd MMM yyyy}" />
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Deactivated" %></ItemTemplate>
                </asp:TemplateField>
            </Fields>
        </asp:DetailsView>
    </asp:Panel>

    <!-- Users list: Read / Update / Delete -->
    <div class="table-wrap">
        <asp:GridView ID="gvUsers" runat="server" DataSourceID="odsUsers" DataKeyNames="UserId" AutoGenerateColumns="false"
            AllowPaging="true" PageSize="10" AllowSorting="true" CssClass="table responsive" GridLines="None"
            OnSelectedIndexChanged="gvUsers_SelectedIndexChanged" OnRowUpdated="gvUsers_RowUpdated" OnPreRender="Grid_PreRender"
            EmptyDataText="No users found.">
            <PagerStyle CssClass="pager-row" />
            <SelectedRowStyle CssClass="selected" />
            <Columns>
                <asp:TemplateField HeaderText="User" SortExpression="FullName">
                    <ItemTemplate><strong><%# Ui.Encode(Eval("FullName")) %></strong><br /><small><%# Ui.Encode(Eval("Email")) %></small></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="input" MaxLength="100" Text='<%# Bind("FullName") %>' />
                        <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName" ValidationGroup="user"
                            ErrorMessage="Name is required." CssClass="validator" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revFullName" runat="server" ControlToValidate="txtFullName" ValidationGroup="user"
                            ValidationExpression="^[A-Za-z][A-Za-z .'-]{1,99}$" ErrorMessage="Use 2 to 100 letters, spaces, dots, apostrophes or hyphens." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Phone">
                    <ItemTemplate><%# Ui.Encode(Eval("Phone")) %></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtPhone" runat="server" CssClass="input" MaxLength="15" Text='<%# Bind("Phone") %>' />
                        <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ValidationGroup="user"
                            ValidationExpression="^\+?[0-9]{9,14}$" ErrorMessage="9-14 digits." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Role" SortExpression="Role">
                    <ItemTemplate><span class='<%# Eval("Role").ToString() == "Admin" ? "badge badge-admin" : "badge badge-member" %>'><%# Eval("Role") %></span></ItemTemplate>
                    <EditItemTemplate>
                        <asp:DropDownList ID="ddlRole" runat="server" CssClass="input" SelectedValue='<%# Bind("Role") %>'>
                            <asp:ListItem Value="Member">Member</asp:ListItem>
                            <asp:ListItem Value="Admin">Admin</asp:ListItem>
                        </asp:DropDownList>
                    </EditItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Points" SortExpression="Points">
                    <ItemTemplate><%# Eval("Points") %></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtPoints" runat="server" CssClass="input" TextMode="Number" Text='<%# Bind("Points") %>' style="max-width:100px" />
                        <asp:RequiredFieldValidator ID="rfvPoints" runat="server" ControlToValidate="txtPoints" ValidationGroup="user"
                            ErrorMessage="Required." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvPoints" runat="server" ControlToValidate="txtPoints" ValidationGroup="user" Type="Integer"
                            MinimumValue="0" MaximumValue="1000000" ErrorMessage="0 or more." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "badge badge-active" : "badge badge-inactive" %>'><%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %></span></ItemTemplate>
                    <EditItemTemplate>
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="check" Text="Active" Checked='<%# Bind("IsActive") %>' />
                    </EditItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="OrderCount" HeaderText="Orders" ReadOnly="true" SortExpression="OrderCount" />
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <div class="actions">
                            <asp:LinkButton runat="server" CommandName="Select" CssClass="btn btn-ghost btn-xs" CausesValidation="false">View</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn btn-ghost btn-xs" CausesValidation="false">Edit</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn btn-danger btn-xs" CausesValidation="false"
                                OnClientClick="return confirm('Delete this user? Users with orders will be deactivated instead.');">Delete</asp:LinkButton>
                        </div>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <div class="actions">
                            <asp:LinkButton runat="server" CommandName="Update" CssClass="btn btn-dark btn-xs" ValidationGroup="user">Save</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Cancel" CssClass="btn btn-ghost btn-xs" CausesValidation="false">Cancel</asp:LinkButton>
                        </div>
                    </EditItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:ObjectDataSource ID="odsUsers" runat="server" TypeName="UserRepository" SelectMethod="GetAll"
        UpdateMethod="AdminUpdate" DeleteMethod="AdminDelete" OnDeleted="odsUsers_Deleted">
        <SelectParameters>
            <asp:ControlParameter Name="search" ControlID="txtSearch" PropertyName="Text" Type="String" ConvertEmptyStringToNull="false" />
        </SelectParameters>
        <UpdateParameters>
            <asp:Parameter Name="UserId" Type="Int32" />
            <asp:Parameter Name="FullName" Type="String" />
            <asp:Parameter Name="Phone" Type="String" />
            <asp:Parameter Name="Role" Type="String" />
            <asp:Parameter Name="Points" Type="Int32" />
            <asp:Parameter Name="IsActive" Type="Boolean" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="UserId" Type="Int32" />
        </DeleteParameters>
    </asp:ObjectDataSource>

    <asp:ObjectDataSource ID="odsUserDetails" runat="server" TypeName="UserRepository" SelectMethod="GetDetails">
        <SelectParameters>
            <asp:ControlParameter Name="userId" ControlID="gvUsers" PropertyName="SelectedValue" Type="Int32" DefaultValue="0" />
        </SelectParameters>
    </asp:ObjectDataSource>
</asp:Content>

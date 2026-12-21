<%@ Page Title="Manage categories" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="ManageCategories.aspx.cs" Inherits="Admin_ManageCategories" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="page-head">
        <span class="eyebrow">Website management</span>
        <h1>Categories</h1>
        <p>Create, rename or remove shoe categories. A category with products cannot be deleted.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" Visible="false" role="status" />

    <div class="layout-aside">
        <!-- Category list (GridView with in-place editing) -->
        <div class="table-wrap">
            <asp:GridView ID="gvCategories" runat="server" DataSourceID="odsCategories" DataKeyNames="CategoryId" AutoGenerateColumns="false"
                CssClass="table responsive" GridLines="None" AllowSorting="true" OnPreRender="Grid_PreRender"
                OnRowUpdating="gvCategories_RowUpdating" OnRowUpdated="gvCategories_RowUpdated" EmptyDataText="No categories yet.">
                <Columns>
                    <asp:TemplateField HeaderText="Name" SortExpression="CategoryName">
                        <ItemTemplate><strong><%# Ui.Encode(Eval("CategoryName")) %></strong></ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtEditName" runat="server" CssClass="input" MaxLength="50" Text='<%# Bind("CategoryName") %>' />
                            <asp:RequiredFieldValidator ID="rfvEditName" runat="server" ControlToValidate="txtEditName" ValidationGroup="editcat"
                                ErrorMessage="Name is required." CssClass="validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEditName" runat="server" ControlToValidate="txtEditName" ValidationGroup="editcat"
                                ValidationExpression="^[\s\S]{2,50}$" ErrorMessage="Use 2 to 50 characters." CssClass="validator" Display="Dynamic" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Description">
                        <ItemTemplate><%# Ui.Encode(Eval("Description")) %></ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtEditDescription" runat="server" CssClass="input" MaxLength="255" Text='<%# Bind("Description") %>' />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="ProductCount" HeaderText="Products" ReadOnly="true" SortExpression="ProductCount" />
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <div class="actions">
                                <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn btn-ghost btn-xs" CausesValidation="false">Edit</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn btn-danger btn-xs" CausesValidation="false"
                                    OnClientClick="return confirm('Delete this category?');">Delete</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <div class="actions">
                                <asp:LinkButton runat="server" CommandName="Update" CssClass="btn btn-dark btn-xs" ValidationGroup="editcat">Save</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Cancel" CssClass="btn btn-ghost btn-xs" CausesValidation="false">Cancel</asp:LinkButton>
                            </div>
                        </EditItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <!-- Add category (DetailsView in Insert mode) -->
        <aside class="card admin-form">
            <h2>Add category</h2>
            <asp:DetailsView ID="dvNewCategory" runat="server" DataSourceID="odsCategories" DefaultMode="Insert" AutoGenerateRows="false"
                CssClass="details" GridLines="None" OnItemInserting="dvNewCategory_ItemInserting" OnItemInserted="dvNewCategory_ItemInserted">
                <Fields>
                    <asp:TemplateField HeaderText="Name">
                        <InsertItemTemplate>
                            <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="50" Text='<%# Bind("CategoryName") %>' />
                            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="newcat"
                                ErrorMessage="Category name is required." CssClass="validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revName" runat="server" ControlToValidate="txtName" ValidationGroup="newcat"
                                ValidationExpression="^[\s\S]{2,50}$" ErrorMessage="Use 2-50 characters." CssClass="validator" Display="Dynamic" />
                        </InsertItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Description">
                        <InsertItemTemplate>
                            <asp:TextBox ID="txtDescription" runat="server" CssClass="input" TextMode="MultiLine" Rows="3" MaxLength="255" Text='<%# Bind("Description") %>' />
                        </InsertItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField ShowHeader="false">
                        <InsertItemTemplate>
                            <asp:Button ID="btnInsert" runat="server" CommandName="Insert" Text="Add category" CssClass="btn btn-accent btn-sm" ValidationGroup="newcat" />
                        </InsertItemTemplate>
                    </asp:TemplateField>
                </Fields>
            </asp:DetailsView>
        </aside>
    </div>

    <asp:ObjectDataSource ID="odsCategories" runat="server" TypeName="CategoryRepository" SelectMethod="GetAll"
        InsertMethod="Insert" UpdateMethod="Update" DeleteMethod="Delete" OnDeleted="odsCategories_Deleted">
        <InsertParameters>
            <asp:Parameter Name="CategoryName" Type="String" />
            <asp:Parameter Name="Description" Type="String" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="CategoryId" Type="Int32" />
            <asp:Parameter Name="CategoryName" Type="String" />
            <asp:Parameter Name="Description" Type="String" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="CategoryId" Type="Int32" />
        </DeleteParameters>
    </asp:ObjectDataSource>
</asp:Content>

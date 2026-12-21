<%@ Page Title="Manage products" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="ManageProducts.aspx.cs" Inherits="Admin_ManageProducts" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="page-head">
        <span class="eyebrow">Website management</span>
        <h1>Products</h1>
        <p>Add, edit, hide or delete shoes. Products that have been ordered are hidden instead of deleted.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" Visible="false" role="status" />

    <asp:Panel ID="pnlToolbar" runat="server" CssClass="toolbar-admin" DefaultButton="btnSearch">
        <label for="<%= txtSearch.ClientID %>" class="sr-only">Search products</label>
        <asp:TextBox ID="txtSearch" runat="server" CssClass="input" placeholder="Search name, brand or category" MaxLength="60" />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-ghost" OnClick="btnSearch_Click" CausesValidation="false" />
        <asp:Button ID="btnAdd" runat="server" Text="+ Add product" CssClass="btn btn-accent" OnClick="btnAdd_Click" CausesValidation="false" />
    </asp:Panel>

    <asp:HiddenField ID="hfEditId" runat="server" Value="0" />

    <!-- Add / edit form (DetailsView in Insert or Edit mode) -->
    <asp:Panel ID="pnlEditor" runat="server" CssClass="card section admin-form" Visible="false">
        <h2><asp:Literal ID="litEditorTitle" runat="server" /></h2>
        <asp:ValidationSummary ID="vsProduct" runat="server" ValidationGroup="product" CssClass="validation-summary" />
        <asp:DetailsView ID="dvProduct" runat="server" DataSourceID="odsProduct" DataKeyNames="ProductId" AutoGenerateRows="false"
            DefaultMode="Edit" CssClass="details" GridLines="None"
            OnItemInserting="dvProduct_ItemInserting" OnItemInserted="dvProduct_ItemInserted"
            OnItemUpdating="dvProduct_ItemUpdating" OnItemUpdated="dvProduct_ItemUpdated" OnItemCommand="dvProduct_ItemCommand">
            <Fields>
                <asp:TemplateField HeaderText="Product name">
                    <EditItemTemplate>
                        <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" Text='<%# Bind("ProductName") %>' />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="product"
                            ErrorMessage="Product name is required." Text="Required." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100" Text='<%# Bind("ProductName") %>' />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ValidationGroup="product"
                            ErrorMessage="Product name is required." Text="Required." CssClass="validator" Display="Dynamic" />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Category">
                    <EditItemTemplate>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="input" DataSourceID="odsCategoryList"
                            DataTextField="CategoryName" DataValueField="CategoryId" SelectedValue='<%# Bind("CategoryId") %>' />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="input" DataSourceID="odsCategoryList" AppendDataBoundItems="true"
                            DataTextField="CategoryName" DataValueField="CategoryId" SelectedValue='<%# Bind("CategoryId") %>'>
                            <asp:ListItem Text="-- Choose a category --" Value="" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="ddlCategory" ValidationGroup="product"
                            ErrorMessage="Please choose a category." Text="Required." CssClass="validator" Display="Dynamic" />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Brand">
                    <EditItemTemplate>
                        <asp:TextBox ID="txtBrand" runat="server" CssClass="input" MaxLength="50" Text='<%# Bind("Brand") %>' />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:TextBox ID="txtBrand" runat="server" CssClass="input" MaxLength="50" Text='<%# Bind("Brand") %>' />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Price (Rs)">
                    <EditItemTemplate>
                        <asp:TextBox ID="txtPrice" runat="server" CssClass="input" TextMode="Number" step="0.01" Text='<%# Bind("Price", "{0:0.00}") %>' />
                        <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product"
                            ErrorMessage="Price is required." Text="Required." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product" Type="Double"
                            MinimumValue="0.01" MaximumValue="99999" ErrorMessage="Price must be between 0.01 and 99,999." Text="Enter a price from Rs 0.01 to Rs 99,999." CssClass="validator" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product"
                            ValidationExpression="^\d{1,5}(\.\d{1,2})?$" ErrorMessage="Use up to two decimal places." Text="Use up to two decimal places." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:TextBox ID="txtPrice" runat="server" CssClass="input" TextMode="Number" step="0.01" Text='<%# Bind("Price") %>' />
                        <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product"
                            ErrorMessage="Price is required." Text="Required." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product" Type="Double"
                            MinimumValue="0.01" MaximumValue="99999" ErrorMessage="Price must be between 0.01 and 99,999." Text="Enter a price from Rs 0.01 to Rs 99,999." CssClass="validator" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revPrice" runat="server" ControlToValidate="txtPrice" ValidationGroup="product"
                            ValidationExpression="^\d{1,5}(\.\d{1,2})?$" ErrorMessage="Use up to two decimal places." Text="Use up to two decimal places." CssClass="validator" Display="Dynamic" />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Stock (pairs)">
                    <EditItemTemplate>
                        <asp:TextBox ID="txtStock" runat="server" CssClass="input" TextMode="Number" Text='<%# Bind("Stock") %>' />
                        <asp:RequiredFieldValidator ID="rfvStock" runat="server" ControlToValidate="txtStock" ValidationGroup="product"
                            ErrorMessage="Stock is required." Text="Required." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvStock" runat="server" ControlToValidate="txtStock" ValidationGroup="product" Type="Integer"
                            MinimumValue="0" MaximumValue="100000" ErrorMessage="Stock must be a whole number from 0." Text="Whole number from 0." CssClass="validator" Display="Dynamic" />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:TextBox ID="txtStock" runat="server" CssClass="input" TextMode="Number" Text='<%# Bind("Stock") %>' />
                        <asp:RequiredFieldValidator ID="rfvStock" runat="server" ControlToValidate="txtStock" ValidationGroup="product"
                            ErrorMessage="Stock is required." Text="Required." CssClass="validator" Display="Dynamic" />
                        <asp:RangeValidator ID="rvStock" runat="server" ControlToValidate="txtStock" ValidationGroup="product" Type="Integer"
                            MinimumValue="0" MaximumValue="100000" ErrorMessage="Stock must be a whole number from 0." Text="Whole number from 0." CssClass="validator" Display="Dynamic" />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Description">
                    <EditItemTemplate>
                        <asp:TextBox ID="txtDescription" runat="server" CssClass="input" TextMode="MultiLine" Rows="4" MaxLength="1000" Text='<%# Bind("Description") %>' />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:TextBox ID="txtDescription" runat="server" CssClass="input" TextMode="MultiLine" Rows="4" MaxLength="1000" Text='<%# Bind("Description") %>' />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Image">
                    <EditItemTemplate>
                        <img class="thumb-sm" src='<%# Ui.Img(Eval("ImageUrl")) %>' alt="Current image" width="48" height="48" style="width:64px;height:64px;border-radius:10px;margin-bottom:8px" />
                        <asp:FileUpload ID="fuImage" runat="server" accept=".jpg,.jpeg,.png,.webp,.gif" />
                        <div class="hint">Leave empty to keep the current image. JPG, PNG, WEBP or GIF up to 2 MB.</div>
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:FileUpload ID="fuImage" runat="server" accept=".jpg,.jpeg,.png,.webp,.gif" />
                        <div class="hint">JPG, PNG, WEBP or GIF up to 2 MB. A placeholder is used if empty.</div>
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Visible in shop">
                    <EditItemTemplate>
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="check" Text="Active" Checked='<%# Bind("IsActive") %>' />
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="check" Text="Active" Checked="true" />
                    </InsertItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField ShowHeader="false">
                    <EditItemTemplate>
                        <div class="btn-row">
                            <asp:Button ID="btnUpdate" runat="server" CommandName="Update" Text="Save changes" CssClass="btn btn-dark btn-sm" ValidationGroup="product" />
                            <asp:Button ID="btnCancelEdit" runat="server" CommandName="Cancel" Text="Cancel" CssClass="btn btn-ghost btn-sm" CausesValidation="false" />
                        </div>
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <div class="btn-row">
                            <asp:Button ID="btnInsert" runat="server" CommandName="Insert" Text="Add product" CssClass="btn btn-accent btn-sm" ValidationGroup="product" />
                            <asp:Button ID="btnCancelInsert" runat="server" CommandName="Cancel" Text="Cancel" CssClass="btn btn-ghost btn-sm" CausesValidation="false" />
                        </div>
                    </InsertItemTemplate>
                </asp:TemplateField>
            </Fields>
        </asp:DetailsView>
    </asp:Panel>

    <!-- Product list (GridView) -->
    <div class="table-wrap">
        <asp:GridView ID="gvProducts" runat="server" DataSourceID="odsProducts" DataKeyNames="ProductId" AutoGenerateColumns="false"
            AllowPaging="true" PageSize="8" AllowSorting="true" CssClass="table responsive" GridLines="None"
            OnRowCommand="gvProducts_RowCommand" OnPreRender="Grid_PreRender" EmptyDataText="No products found.">
            <PagerStyle CssClass="pager-row" />
            <Columns>
                <asp:TemplateField HeaderText="">
                    <ItemTemplate><img class="thumb-sm" src='<%# Ui.Img(Eval("ImageUrl")) %>' alt="" width="48" height="48" /></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Product" SortExpression="ProductName">
                    <ItemTemplate><strong><%# Ui.Encode(Eval("ProductName")) %></strong><br /><small><%# Ui.Encode(Eval("Brand")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="CategoryName" HeaderText="Category" SortExpression="CategoryName" />
                <asp:TemplateField HeaderText="Price" SortExpression="Price">
                    <ItemTemplate><%# Ui.Money(Eval("Price")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Stock" SortExpression="Stock">
                    <ItemTemplate><span class='<%# Convert.ToInt32(Eval("Stock")) <= 5 ? "low" : "" %>'><%# Eval("Stock") %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "badge badge-active" : "badge badge-inactive" %>'><%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Hidden" %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <div class="actions">
                            <asp:LinkButton runat="server" CommandName="EditProduct" CommandArgument='<%# Eval("ProductId") %>' CssClass="btn btn-ghost btn-xs" CausesValidation="false">Edit</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn btn-danger btn-xs" CausesValidation="false"
                                OnClientClick="return confirm('Delete this product? If it has been ordered it will be hidden instead.');">Delete</asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <asp:ObjectDataSource ID="odsProducts" runat="server" TypeName="ProductRepository" SelectMethod="GetAllForAdmin" DeleteMethod="Delete"
        OnDeleted="odsProducts_Deleted">
        <SelectParameters>
            <asp:ControlParameter Name="search" ControlID="txtSearch" PropertyName="Text" Type="String" ConvertEmptyStringToNull="false" />
        </SelectParameters>
        <DeleteParameters>
            <asp:Parameter Name="ProductId" Type="Int32" />
        </DeleteParameters>
    </asp:ObjectDataSource>

    <asp:ObjectDataSource ID="odsProduct" runat="server" TypeName="ProductRepository" SelectMethod="GetForEdit" InsertMethod="Insert" UpdateMethod="Update">
        <SelectParameters>
            <asp:ControlParameter Name="productId" ControlID="hfEditId" PropertyName="Value" Type="Int32" DefaultValue="0" />
        </SelectParameters>
        <InsertParameters>
            <asp:Parameter Name="CategoryId" Type="Int32" />
            <asp:Parameter Name="ProductName" Type="String" />
            <asp:Parameter Name="Brand" Type="String" />
            <asp:Parameter Name="Description" Type="String" />
            <asp:Parameter Name="Price" Type="Decimal" />
            <asp:Parameter Name="Stock" Type="Int32" />
            <asp:Parameter Name="ImageUrl" Type="String" />
            <asp:Parameter Name="IsActive" Type="Boolean" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="ProductId" Type="Int32" />
            <asp:Parameter Name="CategoryId" Type="Int32" />
            <asp:Parameter Name="ProductName" Type="String" />
            <asp:Parameter Name="Brand" Type="String" />
            <asp:Parameter Name="Description" Type="String" />
            <asp:Parameter Name="Price" Type="Decimal" />
            <asp:Parameter Name="Stock" Type="Int32" />
            <asp:Parameter Name="ImageUrl" Type="String" />
            <asp:Parameter Name="IsActive" Type="Boolean" />
        </UpdateParameters>
    </asp:ObjectDataSource>

    <asp:ObjectDataSource ID="odsCategoryList" runat="server" TypeName="CategoryRepository" SelectMethod="GetAll" />
</asp:Content>

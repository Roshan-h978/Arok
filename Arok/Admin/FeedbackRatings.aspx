<%@ Page Title="Feedback and ratings" Language="C#" MasterPageFile="~/Admin/Admin.master" AutoEventWireup="true" CodeFile="FeedbackRatings.aspx.cs" Inherits="Admin_FeedbackRatings" %>

<asp:Content ID="cAdmin" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="page-head">
        <span class="eyebrow">Website management</span>
        <h1>Feedback &amp; ratings</h1>
        <p>Read visitor comments and product ratings. Remove anything inappropriate.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" Visible="false" role="status" />

    <div class="kpis" style="margin-bottom:18px">
        <div class="kpi"><span>Feedback messages</span><strong><asp:Literal ID="litFeedbackCount" runat="server" /></strong></div>
        <div class="kpi"><span>Ratings</span><strong><asp:Literal ID="litRatingCount" runat="server" /></strong></div>
        <div class="kpi kpi-accent"><span>Average rating</span><strong><asp:Literal ID="litAverage" runat="server" /> &#9733;</strong></div>
    </div>

    <section class="section">
        <h2>Visitor feedback</h2>
        <asp:GridView ID="gvFeedback" runat="server" DataSourceID="odsFeedback" DataKeyNames="FeedbackId" AutoGenerateColumns="false"
            AllowPaging="true" PageSize="5" CssClass="table responsive" GridLines="None" OnPreRender="Grid_PreRender"
            OnRowDeleted="Grid_RowDeleted" EmptyDataText="No feedback yet.">
            <PagerStyle CssClass="pager-row" />
            <Columns>
                <asp:BoundField DataField="CreatedAt" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                <asp:TemplateField HeaderText="From">
                    <ItemTemplate><strong><%# Ui.Encode(Eval("Name")) %></strong><br /><small><%# Ui.Encode(Eval("Email")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Message">
                    <ItemTemplate><%# Ui.Encode(Eval("Message")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn btn-danger btn-xs" CausesValidation="false"
                            OnClientClick="return confirm('Delete this feedback?');">Delete</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </section>

    <section class="section">
        <h2>Product ratings</h2>
        <asp:GridView ID="gvRatings" runat="server" DataSourceID="odsRatings" DataKeyNames="RatingId" AutoGenerateColumns="false"
            AllowPaging="true" PageSize="5" CssClass="table responsive" GridLines="None" OnPreRender="Grid_PreRender"
            OnRowDeleted="Grid_RowDeleted" EmptyDataText="No ratings yet.">
            <PagerStyle CssClass="pager-row" />
            <Columns>
                <asp:BoundField DataField="CreatedAt" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                <asp:TemplateField HeaderText="Product">
                    <ItemTemplate><strong><%# Ui.Encode(Eval("ProductName")) %></strong><br /><small>Order #<%# Eval("OrderId") %> &middot; <%# Ui.Encode(Eval("FullName")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Rating">
                    <ItemTemplate><arok:StarRating runat="server" Value='<%# Convert.ToDecimal(Eval("Stars")) %>' Count="1" ShowCount="false" Compact="true" /></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Comment">
                    <ItemTemplate><%# Ui.Encode(Eval("Comment")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn btn-danger btn-xs" CausesValidation="false"
                            OnClientClick="return confirm('Delete this rating?');">Delete</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </section>

    <asp:ObjectDataSource ID="odsFeedback" runat="server" TypeName="FeedbackRepository" SelectMethod="GetAll" DeleteMethod="Delete">
        <DeleteParameters><asp:Parameter Name="FeedbackId" Type="Int32" /></DeleteParameters>
    </asp:ObjectDataSource>
    <asp:ObjectDataSource ID="odsRatings" runat="server" TypeName="RatingRepository" SelectMethod="GetAll" DeleteMethod="Delete">
        <DeleteParameters><asp:Parameter Name="RatingId" Type="Int32" /></DeleteParameters>
    </asp:ObjectDataSource>
</asp:Content>

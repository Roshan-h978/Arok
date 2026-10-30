<%@ Control Language="C#" AutoEventWireup="true" CodeFile="OrderTimeline.ascx.cs" Inherits="Controls_OrderTimeline" %>
<ol class="timeline<%= IsCancelled ? " timeline-cancelled" : "" %>" data-status="<%= Ui.Encode(Status) %>">
    <asp:Repeater ID="rptSteps" runat="server">
        <ItemTemplate>
            <li class="step step-<%# Eval("State") %>">
                <span class="step-dot" aria-hidden="true"></span>
                <div class="step-text">
                    <strong><%# Eval("Title") %></strong>
                    <small><%# Eval("Note") %></small>
                </div>
            </li>
        </ItemTemplate>
    </asp:Repeater>
</ol>

<%@ WebHandler Language="C#" Class="OrderStatusHandler" %>

using System;
using System.Web;

/// <summary>
/// Small JSON endpoint used by the live order tracking script on TrackOrder.aspx.
/// Returns {"status":"..."} for one of the logged-in member's orders.
/// </summary>
public class OrderStatusHandler : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        context.Response.Cache.SetCacheability(HttpCacheability.NoCache);

        int orderId;
        int.TryParse(context.Request.QueryString["id"], out orderId);
        string status = Auth.IsLoggedIn && orderId > 0 ? OrderRepository.GetStatusForUser(orderId, Auth.UserId) : null;

        if (status == null)
        {
            context.Response.StatusCode = 404;
            context.Response.Write("{\"status\":null}");
            return;
        }
        context.Response.Write("{\"status\":\"" + HttpUtility.JavaScriptStringEncode(status) + "\"}");
    }

    public bool IsReusable
    {
        get { return true; }
    }
}

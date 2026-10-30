using System;
using System.Web.UI;
using System.Web.UI.HtmlControls;

/// <summary>Nested master page for the admin area: adds the admin section tabs.</summary>
public partial class AdminMaster : MasterPage
{
    protected void Page_PreRender(object sender, EventArgs e)
    {
        string page = System.IO.Path.GetFileNameWithoutExtension(Request.AppRelativeCurrentExecutionFilePath).ToLowerInvariant();
        Mark(tDashboard, page == "dashboard");
        Mark(tProducts, page == "manageproducts");
        Mark(tCategories, page == "managecategories");
        Mark(tOrders, page == "manageorders");
        Mark(tUsers, page == "manageusers");
        Mark(tFeedback, page == "feedbackratings");
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        Auth.SignOut();
        Response.Redirect("~/Default.aspx");
    }

    private static void Mark(HtmlAnchor link, bool active)
    {
        if (!active) return;
        link.Attributes["class"] = "active";
        link.Attributes["aria-current"] = "page";
    }
}

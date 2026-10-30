using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;

/// <summary>Shared layout: header, slide-out menu, breadcrumb, messages, footer and bottom tab bar.</summary>
public partial class SiteMaster : MasterPage
{
    protected string ToastType = "info";
    protected string ToastSound = string.Empty;

    protected string Initial
    {
        get
        {
            string name = Auth.FullName;
            return string.IsNullOrEmpty(name) ? "A" : name.Substring(0, 1).ToUpperInvariant();
        }
    }

    protected void Page_PreRender(object sender, EventArgs e)
    {
        // Page title: "<page> | Arok"
        if (string.IsNullOrEmpty(Page.Title)) Page.Title = "Arok Shoe Store";
        else if (Page.Title.IndexOf("Arok", StringComparison.OrdinalIgnoreCase) < 0) Page.Title = Page.Title + " | Arok";

        // Cart badge
        int count = Auth.IsLoggedIn ? CartRepository.Count(Auth.UserId) : 0;
        lblCartCount.Text = count > 99 ? "99+" : count.ToString();
        lblCartCount.Visible = count > 0;

        // Breadcrumb is not needed on the home page
        string path = Request.AppRelativeCurrentExecutionFilePath.ToLowerInvariant();
        breadcrumb.Visible = path != "~/default.aspx";

        // Bottom tab bar: highlight the current section
        SetActive(tabHome, path == "~/default.aspx");
        SetActive(tabShop, path == "~/products.aspx" || path == "~/productdetails.aspx");
        SetActive(tabCart, path.StartsWith("~/member/cart") || path.StartsWith("~/member/checkout"));
        SetActive(tabProfile, (path.StartsWith("~/member/") && !path.StartsWith("~/member/cart") && !path.StartsWith("~/member/checkout"))
                              || path.StartsWith("~/admin/") || path == "~/login.aspx" || path == "~/register.aspx");
        SetActive(navHome, path == "~/default.aspx");
        SetActive(navShop, path == "~/products.aspx" || path == "~/productdetails.aspx");
        SetActive(navFeedback, path == "~/feedback.aspx");

        if (Auth.IsAdmin)
        {
            tabProfile.HRef = "~/Admin/Dashboard.aspx";
            litProfileTab.Text = "Admin";
        }
        else if (!Auth.IsLoggedIn)
        {
            tabProfile.HRef = "~/Login.aspx";
            litProfileTab.Text = "Login";
        }

        // One-time message: either set during this request (Ui.Notify) or before a redirect (Ui.Flash)
        string type;
        string message = Ui.TakeNotice(out type);
        if (message == null) message = Ui.TakeFlash(out type);
        if (message != null)
        {
            phToast.Visible = true;
            litToast.Text = HttpUtility.HtmlEncode(message);
            ToastType = type;
            ToastSound = Ui.TakeSound();
        }
    }

    private static void SetActive(HtmlAnchor link, bool active)
    {
        if (active)
        {
            link.Attributes["class"] = ((link.Attributes["class"] ?? string.Empty) + " active").Trim();
            link.Attributes["aria-current"] = "page";
        }
    }

    protected void loginStatus_LoggedOut(object sender, EventArgs e)
    {
        Auth.SignOut();
    }
}

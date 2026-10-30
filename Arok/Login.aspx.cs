using System;
using System.Data;
using System.Web.Security;
using System.Web.UI;

/// <summary>Login with Forms authentication. Passwords are checked against the salted SHA-256 hash.</summary>
public partial class LoginPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string returnUrl = Request.QueryString["ReturnUrl"];
        if (!IsPostBack && Auth.IsLoggedIn)
        {
            if (!string.IsNullOrEmpty(returnUrl))
            {
                // Logged in but sent here by the authorization rules => no permission for that page.
                pnlDenied.Visible = true;
            }
            else
            {
                Response.Redirect(Auth.IsAdmin ? "~/Admin/Dashboard.aspx" : "~/Member/Profile.aspx");
            }
        }
        if (!string.IsNullOrEmpty(returnUrl))
            lnkRegister.NavigateUrl = "~/Register.aspx?ReturnUrl=" + Server.UrlEncode(returnUrl);
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        DataRow user = UserRepository.GetByEmail(txtEmail.Text);
        if (user == null || !PasswordHasher.Verify(txtPassword.Text, user["Salt"].ToString(), user["PasswordHash"].ToString()))
        {
            ShowError("Incorrect email or password. Please try again.");
            return;
        }
        if (!Convert.ToBoolean(user["IsActive"]))
        {
            ShowError("This account has been deactivated. Please contact Arok support.");
            return;
        }

        string role = user["Role"].ToString();
        Auth.SignIn(Convert.ToInt32(user["UserId"]), user["Email"].ToString(), user["FullName"].ToString(), role, chkRemember.Checked);
        Ui.Flash("Welcome back, " + user["FullName"] + "!", "success");

        string returnUrl = Request.QueryString["ReturnUrl"];
        if (!string.IsNullOrEmpty(returnUrl) && IsLocalUrl(returnUrl))
            Response.Redirect(returnUrl);
        else
            Response.Redirect(role == "Admin" ? "~/Admin/Dashboard.aspx" : "~/Default.aspx");
    }

    /// <summary>Only allow redirects inside this website (prevents open-redirect attacks).</summary>
    private static bool IsLocalUrl(string url)
    {
        return url.StartsWith("/") && !url.StartsWith("//") && !url.StartsWith("/\\");
    }

    private void ShowError(string message)
    {
        lblError.Text = message;
        lblError.Visible = true;
    }
}

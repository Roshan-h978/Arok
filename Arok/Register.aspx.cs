using System;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Member registration with client- and server-side validation.</summary>
public partial class RegisterPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack && Auth.IsLoggedIn) Response.Redirect("~/Member/Profile.aspx");
    }

    protected void cvEmail_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = !UserRepository.EmailExists(args.Value);
    }

    protected void cvTerms_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = chkTerms.Checked;
    }

    protected void btnRegister_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string name = txtName.Text.Trim();
        string email = txtEmail.Text.Trim().ToLowerInvariant();
        string role;
        int userId = UserRepository.Register(name, email, txtPhone.Text, txtAddress.Text, txtPassword.Text, out role);

        Auth.SignIn(userId, email, name, role, false);
        EmailService.SendWelcome(email, name);
        if (role == "Admin")
        {
            Ui.Flash("Welcome, " + name + "! You are the first account, so you are the store administrator.", "success");
            Response.Redirect("~/Admin/Dashboard.aspx");
        }
        Ui.Flash("Welcome to Arok, " + name + "! Use code WELCOME10 for 10% off your first order.", "success");

        string returnUrl = Request.QueryString["ReturnUrl"];
        if (!string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//"))
            Response.Redirect(returnUrl);
        Response.Redirect("~/Default.aspx");
    }
}

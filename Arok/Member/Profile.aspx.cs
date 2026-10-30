using System;
using System.Data;
using System.Web.UI;

/// <summary>Manage Profile: edit details, change password, view loyalty points and badge.</summary>
public partial class Member_Profile : Page
{
    protected string BadgeName = "Bronze";
    protected int Progress;

    protected void Page_Load(object sender, EventArgs e)
    {
        DataRow user = UserRepository.GetById(Auth.UserId);
        if (user == null)
        {
            Auth.SignOut();
            Response.Redirect("~/Login.aspx");
            return;
        }

        int points = Convert.ToInt32(user["Points"]);
        BadgeName = Ui.BadgeName(points);
        Progress = Ui.BadgeProgress(points);
        litPoints.Text = points.ToString();
        int toNext = Ui.PointsToNextBadge(points);
        litNextBadge.Text = toNext > 0
            ? toNext + " more points to reach " + (BadgeName == "Bronze" ? "Silver" : "Gold") + ". You earn 1 point for every RM 10 spent."
            : "You have reached our top Gold level. Thank you for shopping with Arok!";

        litOrders.Text = OrderRepository.GetByUser(Auth.UserId, null).Rows.Count.ToString();
        litWishlist.Text = WishlistRepository.GetByUser(Auth.UserId).Rows.Count.ToString();
        litCart.Text = CartRepository.Count(Auth.UserId).ToString();

        string fullName = user["FullName"].ToString();
        litFirstName.Text = Ui.Encode(fullName.Split(' ')[0]);

        if (!IsPostBack)
        {
            txtEmail.Text = user["Email"].ToString();
            txtName.Text = fullName;
            txtPhone.Text = Convert.ToString(user["Phone"]);
            txtAddress.Text = Convert.ToString(user["Address"]);
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        UserRepository.UpdateProfile(Auth.UserId, txtName.Text, txtPhone.Text, txtAddress.Text);
        Auth.Refresh(txtName.Text.Trim());
        Ui.Flash("Your profile has been updated.", "success");
        Response.Redirect(Request.RawUrl);
    }

    protected void btnPassword_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        DataRow user = UserRepository.GetById(Auth.UserId);
        if (!PasswordHasher.Verify(txtCurrent.Text, user["Salt"].ToString(), user["PasswordHash"].ToString()))
        {
            lblPwdError.Text = "Your current password is not correct.";
            lblPwdError.Visible = true;
            return;
        }
        UserRepository.ChangePassword(Auth.UserId, txtNew.Text);
        Ui.Flash("Your password has been changed.", "success");
        Response.Redirect(Request.RawUrl);
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        Auth.SignOut();
        Response.Redirect("~/Default.aspx");
    }
}

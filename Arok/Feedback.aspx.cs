using System;
using System.Web.UI;

/// <summary>Visitor feedback form (comments and suggestions), open to everyone.</summary>
public partial class FeedbackPage : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack && Auth.IsLoggedIn)
        {
            txtName.Text = Auth.FullName;
            txtEmail.Text = Auth.Email;
        }
    }

    protected void btnSend_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        FeedbackRepository.Add(txtName.Text, txtEmail.Text, txtMessage.Text);
        pnlForm.Visible = false;
        pnlThanks.Visible = true;
    }
}

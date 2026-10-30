using System;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Manage Users (Read / Update / Delete) with ObjectDataSource, GridView and DetailsView.</summary>
public partial class Admin_ManageUsers : Page
{
    protected void btnSearch_Click(object sender, EventArgs e)
    {
        gvUsers.PageIndex = 0;
        gvUsers.SelectedIndex = -1;
        pnlDetails.Visible = false;
        gvUsers.DataBind();
    }

    protected void gvUsers_SelectedIndexChanged(object sender, EventArgs e)
    {
        pnlDetails.Visible = true;
        dvUser.DataBind();
    }

    protected void btnClose_Click(object sender, EventArgs e)
    {
        gvUsers.SelectedIndex = -1;
        pnlDetails.Visible = false;
    }

    protected void gvUsers_RowUpdated(object sender, GridViewUpdatedEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            e.KeepInEditMode = true;
            return;
        }
        ShowMessage("User updated.", true);
        if (pnlDetails.Visible) dvUser.DataBind();
    }

    protected void odsUsers_Deleted(object sender, ObjectDataSourceStatusEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            return;
        }
        ShowMessage(Convert.ToInt32(e.ReturnValue) == 2
            ? "This user has order history, so the account was deactivated instead of deleted."
            : "User deleted.", true);
        gvUsers.SelectedIndex = -1;
        pnlDetails.Visible = false;
    }

    private void ShowMessage(string text, bool ok)
    {
        lblMessage.Text = Ui.Encode(text);
        lblMessage.CssClass = ok ? "alert alert-success" : "alert alert-error";
        lblMessage.Visible = true;
    }

    protected void Grid_PreRender(object sender, EventArgs e)
    {
        Ui.MakeResponsive((GridView)sender);
    }
}

using System;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Manage Categories (CRUD) using ObjectDataSource + GridView (edit/delete) + DetailsView (insert).</summary>
public partial class Admin_ManageCategories : Page
{
    protected void dvNewCategory_ItemInserting(object sender, DetailsViewInsertEventArgs e)
    {
        Page.Validate("newcat");
        if (!Page.IsValid) e.Cancel = true;
    }

    protected void gvCategories_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        Page.Validate("editcat");
        if (!Page.IsValid) e.Cancel = true;
    }

    protected void dvNewCategory_ItemInserted(object sender, DetailsViewInsertedEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            e.KeepInInsertMode = true;
            return;
        }
        ShowMessage("Category \"" + e.Values["CategoryName"] + "\" added.", true);
    }

    protected void gvCategories_RowUpdated(object sender, GridViewUpdatedEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            e.KeepInEditMode = true;
            return;
        }
        ShowMessage("Category updated.", true);
    }

    protected void odsCategories_Deleted(object sender, ObjectDataSourceStatusEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            return;
        }
        ShowMessage("Category deleted.", true);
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

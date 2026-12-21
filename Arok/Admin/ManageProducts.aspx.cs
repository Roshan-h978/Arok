using System;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Manage Products (CRUD): GridView list + DetailsView add/edit form with image upload.</summary>
public partial class Admin_ManageProducts : Page
{
    private static readonly string[] AllowedImageTypes = { ".jpg", ".jpeg", ".png", ".webp", ".gif" };
    private const int MaxImageBytes = 2 * 1024 * 1024;

    protected void Page_Load(object sender, EventArgs e)
    {
        int editId;
        if (!IsPostBack && int.TryParse(Request.QueryString["edit"], out editId) && editId > 0)
        {
            OpenEditor(editId);
        }
    }

    private void OpenEditor(int productId)
    {
        hfEditId.Value = productId.ToString();
        dvProduct.ChangeMode(DetailsViewMode.Edit); // the DetailsView re-binds itself from odsProduct
        litEditorTitle.Text = "Edit product #" + productId;
        pnlEditor.Visible = true;
    }

    protected void btnAdd_Click(object sender, EventArgs e)
    {
        hfEditId.Value = "0";
        dvProduct.ChangeMode(DetailsViewMode.Insert);
        litEditorTitle.Text = "Add a new product";
        pnlEditor.Visible = true;
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        gvProducts.PageIndex = 0;
        gvProducts.DataBind();
    }

    protected void gvProducts_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "EditProduct") OpenEditor(Convert.ToInt32(e.CommandArgument));
    }

    protected void dvProduct_ItemCommand(object sender, DetailsViewCommandEventArgs e)
    {
        if (e.CommandName == "Cancel") pnlEditor.Visible = false;
    }

    // ----- Insert -----
    protected void dvProduct_ItemInserting(object sender, DetailsViewInsertEventArgs e)
    {
        Page.Validate("product");
        if (!Page.IsValid) { e.Cancel = true; return; }
        string error;
        string path = SaveImage((FileUpload)dvProduct.FindControl("fuImage"), out error);
        if (error != null) { ShowMessage(error, false); e.Cancel = true; return; }
        e.Values["ImageUrl"] = path;
        e.Values["IsActive"] = ((CheckBox)dvProduct.FindControl("chkActive")).Checked;
    }

    protected void dvProduct_ItemInserted(object sender, DetailsViewInsertedEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            e.KeepInInsertMode = true;
            return;
        }
        ShowMessage("Product \"" + e.Values["ProductName"] + "\" was added to the shop.", true);
        pnlEditor.Visible = false;
        gvProducts.DataBind();
    }

    // ----- Update -----
    protected void dvProduct_ItemUpdating(object sender, DetailsViewUpdateEventArgs e)
    {
        Page.Validate("product");
        if (!Page.IsValid) { e.Cancel = true; return; }
        string error;
        string path = SaveImage((FileUpload)dvProduct.FindControl("fuImage"), out error);
        if (error != null) { ShowMessage(error, false); e.Cancel = true; return; }
        e.NewValues["ImageUrl"] = path; // null keeps the current image
    }

    protected void dvProduct_ItemUpdated(object sender, DetailsViewUpdatedEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            e.KeepInEditMode = true;
            return;
        }
        ShowMessage("Product changes saved.", true);
        pnlEditor.Visible = false;
        gvProducts.DataBind();
    }

    // ----- Delete -----
    protected void odsProducts_Deleted(object sender, ObjectDataSourceStatusEventArgs e)
    {
        if (e.Exception != null)
        {
            ShowMessage(Ui.ErrorMessage(e.Exception), false);
            e.ExceptionHandled = true;
            return;
        }
        if (Convert.ToInt32(e.ReturnValue) == 2)
            ShowMessage("This product appears in past orders, so it was hidden from the shop instead of deleted.", true);
        else
            ShowMessage("Product deleted.", true);
        pnlEditor.Visible = false;
    }

    /// <summary>Saves an uploaded product image to images/products/uploads. Returns the relative path or null.</summary>
    private string SaveImage(FileUpload upload, out string error)
    {
        error = null;
        if (upload == null || !upload.HasFile) return null;

        string ext = Path.GetExtension(upload.FileName).ToLowerInvariant();
        if (Array.IndexOf(AllowedImageTypes, ext) < 0)
        {
            error = "Please upload a JPG, PNG, WEBP or GIF image.";
            return null;
        }
        if (upload.PostedFile.ContentLength > MaxImageBytes)
        {
            error = "The image is larger than 2 MB. Please choose a smaller file.";
            return null;
        }
        if (!upload.PostedFile.ContentType.StartsWith("image/", StringComparison.OrdinalIgnoreCase))
        {
            error = "The selected file is not an image.";
            return null;
        }

        string folder = Server.MapPath("~/images/products/uploads");
        Directory.CreateDirectory(folder);
        string fileName = Guid.NewGuid().ToString("N") + ext;
        upload.SaveAs(Path.Combine(folder, fileName));
        return "images/products/uploads/" + fileName;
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

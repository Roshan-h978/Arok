using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Wishlist (personalisation feature): saved products with remove.</summary>
public partial class Member_Wishlist : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindList();
    }

    private void BindList()
    {
        DataTable items = WishlistRepository.GetByUser(Auth.UserId);
        rptWishlist.DataSource = items;
        rptWishlist.DataBind();
        pnlEmpty.Visible = items.Rows.Count == 0;
    }

    protected void rptWishlist_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Remove")
        {
            WishlistRepository.Remove(Auth.UserId, Convert.ToInt32(e.CommandArgument));
            Ui.Notify("Removed from your wishlist.", "success");
        }
        BindList();
    }
}

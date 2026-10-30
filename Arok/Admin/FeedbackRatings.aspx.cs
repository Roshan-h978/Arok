using System;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

/// <summary>Admin view of visitor feedback and product ratings (with delete).</summary>
public partial class Admin_FeedbackRatings : Page
{
    protected void Page_PreRender(object sender, EventArgs e)
    {
        litFeedbackCount.Text = FeedbackRepository.GetAll().Rows.Count.ToString();
        litRatingCount.Text = RatingRepository.GetAll().Rows.Count.ToString();
        litAverage.Text = RatingRepository.AverageAll().ToString("0.0", CultureInfo.InvariantCulture);
    }

    protected void Grid_RowDeleted(object sender, GridViewDeletedEventArgs e)
    {
        if (e.Exception != null)
        {
            lblMessage.Text = Ui.Encode(Ui.ErrorMessage(e.Exception));
            lblMessage.CssClass = "alert alert-error";
            e.ExceptionHandled = true;
        }
        else
        {
            lblMessage.Text = "Deleted.";
            lblMessage.CssClass = "alert alert-success";
        }
        lblMessage.Visible = true;
    }

    protected void Grid_PreRender(object sender, EventArgs e)
    {
        Ui.MakeResponsive((GridView)sender);
    }
}

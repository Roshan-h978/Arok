using System;
using System.Collections.Generic;
using System.Web.UI;

/// <summary>
/// Delivery tracking timeline (Product Delivery module):
/// Pending -> Sent out for delivery -> Delivered, or a single "Cancelled" step.
/// </summary>
public partial class Controls_OrderTimeline : UserControl
{
    public string Status { get; set; }
    public DateTime OrderDate { get; set; }
    public DateTime StatusUpdatedAt { get; set; }

    protected bool IsCancelled
    {
        get { return Status == OrderRepository.Cancelled; }
    }

    public class Step
    {
        public string Title { get; set; }
        public string Note { get; set; }
        public string State { get; set; } // done | current | todo | cancelled
    }

    protected void Page_PreRender(object sender, EventArgs e)
    {
        List<Step> steps = new List<Step>();
        string updated = Ui.DateTimeText(StatusUpdatedAt);

        if (IsCancelled)
        {
            steps.Add(new Step { Title = "Order placed", Note = Ui.DateTimeText(OrderDate), State = "done" });
            steps.Add(new Step { Title = "Order cancelled", Note = updated + " - items returned to stock", State = "cancelled" });
        }
        else
        {
            int level = Status == OrderRepository.Delivered ? 3 : Status == OrderRepository.Delivery ? 2 : 1;
            steps.Add(new Step { Title = "Pending", Note = "Order placed " + Ui.DateTimeText(OrderDate), State = level > 1 ? "done" : "current" });
            steps.Add(new Step { Title = "Sent out for delivery", Note = level == 2 ? "On the way since " + updated : level > 2 ? "Handed to courier" : "Waiting for dispatch", State = level > 2 ? "done" : level == 2 ? "current" : "todo" });
            steps.Add(new Step { Title = "Delivered", Note = level == 3 ? "Delivered " + updated : "Estimated 2-4 working days", State = level == 3 ? "current step-done" : "todo" }); // rendered as "step-current step-done"
        }

        rptSteps.DataSource = steps;
        rptSteps.DataBind();
    }
}

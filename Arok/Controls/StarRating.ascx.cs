using System;
using System.Globalization;
using System.Web.UI;

/// <summary>User control that shows an average rating as 5 stars (partially filled) with an optional review count.</summary>
public partial class Controls_StarRating : UserControl
{
    public decimal Value { get; set; }
    public int Count { get; set; }
    public bool Compact { get; set; }

    private bool _showCount = true;
    public bool ShowCount
    {
        get { return _showCount; }
        set { _showCount = value; }
    }

    protected string Percent
    {
        get
        {
            decimal v = Math.Max(0m, Math.Min(5m, Value));
            return (v / 5m * 100m).ToString("0.#", CultureInfo.InvariantCulture);
        }
    }

    protected string CountText
    {
        get
        {
            if (Count == 0) return "No reviews";
            string avg = Value.ToString("0.0", CultureInfo.InvariantCulture);
            return Compact ? avg + " (" + Count + ")" : avg + " (" + Count + (Count == 1 ? " review)" : " reviews)");
        }
    }

    protected string AriaLabel
    {
        get
        {
            return Count == 0 ? "Not rated yet" : "Rated " + Value.ToString("0.0", CultureInfo.InvariantCulture) + " out of 5";
        }
    }
}

using System.ComponentModel;
using System.Data;

/// <summary>Visitor comments and suggestions from Feedback.aspx.</summary>
[DataObject(true)]
public static class FeedbackRepository
{
    public static void Add(string name, string email, string message)
    {
        Db.Execute("INSERT INTO Feedback (Name, Email, Message) VALUES (@n, @e, @m)",
                   Db.P("@n", name.Trim()), Db.P("@e", email.Trim()), Db.P("@m", message.Trim()));
    }

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetAll()
    {
        return Db.Query("SELECT FeedbackId, Name, Email, Message, CreatedAt FROM Feedback ORDER BY CreatedAt DESC");
    }

    [DataObjectMethod(DataObjectMethodType.Delete)]
    public static void Delete(int FeedbackId)
    {
        Db.Execute("DELETE FROM Feedback WHERE FeedbackId = @id", Db.P("@id", FeedbackId));
    }
}

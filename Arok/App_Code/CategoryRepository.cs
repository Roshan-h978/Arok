using System;
using System.ComponentModel;
using System.Data;

/// <summary>Data access for Categories (used by ObjectDataSource on Admin/ManageCategories.aspx).</summary>
[DataObject(true)]
public static class CategoryRepository
{
    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetAll()
    {
        return Db.Query("SELECT c.CategoryId, c.CategoryName, c.Description, " +
                        "(SELECT COUNT(*) FROM Products p WHERE p.CategoryId = c.CategoryId AND p.IsActive = 1) AS ProductCount, " +
                        "(SELECT TOP 1 p.ImageUrl FROM Products p WHERE p.CategoryId = c.CategoryId AND p.IsActive = 1 ORDER BY p.ProductId) AS ImageUrl " +
                        "FROM Categories c ORDER BY c.CategoryName");
    }

    public static string GetName(int categoryId)
    {
        object name = Db.Scalar("SELECT CategoryName FROM Categories WHERE CategoryId = @id", Db.P("@id", categoryId));
        return name == null ? string.Empty : name.ToString();
    }

    public static bool NameExists(string name, int excludeId)
    {
        return Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Categories WHERE CategoryName = @n AND CategoryId <> @id",
                                         Db.P("@n", name.Trim()), Db.P("@id", excludeId))) > 0;
    }

    [DataObjectMethod(DataObjectMethodType.Insert)]
    public static void Insert(string CategoryName, string Description)
    {
        Validate(CategoryName, Description);
        if (NameExists(CategoryName, 0)) throw new ApplicationException("A category called '" + CategoryName.Trim() + "' already exists.");
        Db.Execute("INSERT INTO Categories (CategoryName, Description) VALUES (@n, @d)",
                   Db.P("@n", CategoryName.Trim()), Db.P("@d", string.IsNullOrWhiteSpace(Description) ? null : Description.Trim()));
    }

    [DataObjectMethod(DataObjectMethodType.Update)]
    public static void Update(int CategoryId, string CategoryName, string Description)
    {
        Validate(CategoryName, Description);
        if (CategoryId <= 0) throw new ApplicationException("Choose a valid category.");
        if (NameExists(CategoryName, CategoryId)) throw new ApplicationException("A category called '" + CategoryName.Trim() + "' already exists.");
        Db.Execute("UPDATE Categories SET CategoryName = @n, Description = @d WHERE CategoryId = @id",
                   Db.P("@n", CategoryName.Trim()), Db.P("@d", string.IsNullOrWhiteSpace(Description) ? null : Description.Trim()),
                   Db.P("@id", CategoryId));
    }

    private static void Validate(string name, string description)
    {
        string value = name == null ? string.Empty : name.Trim();
        if (value.Length < 2 || value.Length > 50)
            throw new ApplicationException("Category names must contain 2 to 50 characters.");
        if (!string.IsNullOrWhiteSpace(description) && description.Trim().Length > 255)
            throw new ApplicationException("Category descriptions can contain at most 255 characters.");
    }

    /// <summary>A category that still has products cannot be deleted.</summary>
    [DataObjectMethod(DataObjectMethodType.Delete)]
    public static void Delete(int CategoryId)
    {
        int products = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Products WHERE CategoryId = @id", Db.P("@id", CategoryId)));
        if (products > 0) throw new ApplicationException("This category still has " + products + " product(s). Move or delete them first.");
        Db.Execute("DELETE FROM Categories WHERE CategoryId = @id", Db.P("@id", CategoryId));
    }
}

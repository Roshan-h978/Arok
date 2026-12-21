using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;

/// <summary>Data access for the Products table (catalogue + admin CRUD).</summary>
[DataObject(true)]
public static class ProductRepository
{
    // Columns shared by every product query, including the average rating.
    private const string Columns =
        " p.ProductId, p.CategoryId, p.ProductName, p.Description, p.Price, p.Stock, p.ImageUrl, p.Brand, p.IsActive, p.CreatedAt, c.CategoryName," +
        " ISNULL((SELECT AVG(CAST(r.Stars AS DECIMAL(4,2))) FROM Ratings r WHERE r.ProductId = p.ProductId), 0) AS AvgRating," +
        " (SELECT COUNT(*) FROM Ratings r WHERE r.ProductId = p.ProductId) AS RatingCount";

    private const string From = " FROM Products p INNER JOIN Categories c ON c.CategoryId = p.CategoryId";

    /// <summary>Catalogue search with optional keyword, category filter and sort order.</summary>
    public static DataTable Search(string keyword, int categoryId, string sort)
    {
        List<SqlParameter> ps = new List<SqlParameter>();
        string sql = "SELECT" + Columns + From + " WHERE p.IsActive = 1";

        if (!string.IsNullOrWhiteSpace(keyword))
        {
            sql += " AND (p.ProductName LIKE @kw OR p.Brand LIKE @kw OR p.Description LIKE @kw OR c.CategoryName LIKE @kw)";
            ps.Add(Db.P("@kw", "%" + EscapeLike(keyword.Trim()) + "%"));
        }
        if (categoryId > 0)
        {
            sql += " AND p.CategoryId = @cat";
            ps.Add(Db.P("@cat", categoryId));
        }

        switch (sort)
        {
            case "price-asc": sql += " ORDER BY p.Price ASC"; break;
            case "price-desc": sql += " ORDER BY p.Price DESC"; break;
            case "name": sql += " ORDER BY p.ProductName ASC"; break;
            case "rating": sql += " ORDER BY AvgRating DESC, RatingCount DESC"; break;
            default: sql += " ORDER BY p.CreatedAt DESC"; break;
        }
        return Db.Query(sql, ps.ToArray());
    }

    public static DataRow GetById(int productId)
    {
        return Db.QueryRow("SELECT" + Columns + From + " WHERE p.ProductId = @id", Db.P("@id", productId));
    }

    /// <summary>Best-rated products for the home page.</summary>
    public static DataTable GetFeatured(int count)
    {
        return Db.Query("SELECT TOP " + count + Columns + From +
                        " WHERE p.IsActive = 1 AND p.Stock > 0 ORDER BY AvgRating DESC, RatingCount DESC, p.CreatedAt DESC");
    }

    public static DataTable GetNewArrivals(int count)
    {
        return Db.Query("SELECT TOP " + count + Columns + From + " WHERE p.IsActive = 1 ORDER BY p.CreatedAt DESC");
    }

    /// <summary>"You may also like": other products from the same category.</summary>
    public static DataTable GetRelated(int productId, int categoryId, int count)
    {
        return Db.Query("SELECT TOP " + count + Columns + From +
                        " WHERE p.IsActive = 1 AND p.CategoryId = @cat AND p.ProductId <> @id ORDER BY AvgRating DESC, p.CreatedAt DESC",
                        Db.P("@cat", categoryId), Db.P("@id", productId));
    }

    /// <summary>Loads several products and keeps the order of the id list (used by Recently Viewed).</summary>
    public static DataTable GetByIds(IList<int> ids)
    {
        DataTable result = null;
        if (ids == null || ids.Count == 0) return new DataTable();

        List<SqlParameter> ps = new List<SqlParameter>();
        List<string> names = new List<string>();
        for (int i = 0; i < ids.Count; i++)
        {
            names.Add("@p" + i);
            ps.Add(Db.P("@p" + i, ids[i]));
        }
        DataTable table = Db.Query("SELECT" + Columns + From + " WHERE p.IsActive = 1 AND p.ProductId IN (" + string.Join(",", names.ToArray()) + ")", ps.ToArray());

        result = table.Clone();
        foreach (int id in ids)
        {
            foreach (DataRow row in table.Rows)
            {
                if (Convert.ToInt32(row["ProductId"]) == id) result.ImportRow(row);
            }
        }
        return result;
    }

    public static DataTable GetLowStock(int threshold)
    {
        return Db.Query("SELECT ProductId, ProductName, Stock, ImageUrl FROM Products WHERE IsActive = 1 AND Stock <= @t ORDER BY Stock ASC, ProductName",
                        Db.P("@t", threshold));
    }

    public static int CountActive()
    {
        return Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Products WHERE IsActive = 1"));
    }

    // ---------------- Admin (used by ObjectDataSource on Admin/ManageProducts.aspx) ----------------

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetAllForAdmin(string search)
    {
        string sql = "SELECT" + Columns + From;
        if (!string.IsNullOrWhiteSpace(search))
        {
            sql += " WHERE p.ProductName LIKE @s OR p.Brand LIKE @s OR c.CategoryName LIKE @s";
            return Db.Query(sql + " ORDER BY p.ProductId DESC", Db.P("@s", "%" + EscapeLike(search.Trim()) + "%"));
        }
        return Db.Query(sql + " ORDER BY p.ProductId DESC");
    }

    [DataObjectMethod(DataObjectMethodType.Select)]
    public static DataTable GetForEdit(int productId)
    {
        return Db.Query("SELECT ProductId, CategoryId, ProductName, Brand, Description, Price, Stock, ImageUrl, IsActive FROM Products WHERE ProductId = @id",
                        Db.P("@id", productId));
    }

    [DataObjectMethod(DataObjectMethodType.Insert)]
    public static void Insert(int CategoryId, string ProductName, string Brand, string Description, decimal Price, int Stock, string ImageUrl, bool IsActive)
    {
        ValidateProduct(CategoryId, ProductName, Brand, Description, Price, Stock);
        Db.Execute("INSERT INTO Products (CategoryId, ProductName, Brand, Description, Price, Stock, ImageUrl, IsActive) " +
                   "VALUES (@cat, @name, @brand, @desc, @price, @stock, @img, @active)",
                   Db.P("@cat", CategoryId), Db.P("@name", ProductName.Trim()), Db.P("@brand", Clean(Brand)),
                   Db.P("@desc", Clean(Description)), Db.P("@price", Price), Db.P("@stock", Stock),
                   Db.P("@img", string.IsNullOrEmpty(ImageUrl) ? "images/products/placeholder.jpg" : ImageUrl), Db.P("@active", IsActive));
    }

    [DataObjectMethod(DataObjectMethodType.Update)]
    public static void Update(int ProductId, int CategoryId, string ProductName, string Brand, string Description, decimal Price, int Stock, string ImageUrl, bool IsActive)
    {
        if (ProductId <= 0) throw new ApplicationException("Choose a valid product.");
        ValidateProduct(CategoryId, ProductName, Brand, Description, Price, Stock);
        Db.Execute("UPDATE Products SET CategoryId = @cat, ProductName = @name, Brand = @brand, Description = @desc, Price = @price, " +
                   "Stock = @stock, ImageUrl = ISNULL(@img, ImageUrl), IsActive = @active WHERE ProductId = @id",
                   Db.P("@cat", CategoryId), Db.P("@name", ProductName.Trim()), Db.P("@brand", Clean(Brand)),
                   Db.P("@desc", Clean(Description)), Db.P("@price", Price), Db.P("@stock", Stock),
                   Db.P("@img", string.IsNullOrEmpty(ImageUrl) ? null : ImageUrl), Db.P("@active", IsActive), Db.P("@id", ProductId));
    }

    private static void ValidateProduct(int categoryId, string name, string brand, string description, decimal price, int stock)
    {
        string productName = name == null ? string.Empty : name.Trim();
        if (productName.Length < 2 || productName.Length > 100)
            throw new ApplicationException("Product names must contain 2 to 100 characters.");
        if (CategoryRepository.GetName(categoryId).Length == 0)
            throw new ApplicationException("Choose a valid product category.");
        if (price < 0.01m || price > 99999m || price != decimal.Round(price, 2))
            throw new ApplicationException("Enter a price from Rs 0.01 to Rs 99,999 with no more than two decimal places.");
        if (stock < 0 || stock > 100000)
            throw new ApplicationException("Stock must be a whole number from 0 to 100,000.");
        if (brand != null && brand.Trim().Length > 50)
            throw new ApplicationException("Brand names can contain at most 50 characters.");
        if (description != null && description.Trim().Length > 1000)
            throw new ApplicationException("Product descriptions can contain at most 1,000 characters.");
    }

    /// <summary>Deletes a product. Products that already appear in orders are hidden instead
    /// (IsActive = 0) so sales history stays intact. Returns 1 = deleted, 2 = deactivated.</summary>
    [DataObjectMethod(DataObjectMethodType.Delete)]
    public static int Delete(int ProductId)
    {
        int used = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM OrderItems WHERE ProductId = @id", Db.P("@id", ProductId)));
        if (used > 0)
        {
            Db.Execute("UPDATE Products SET IsActive = 0 WHERE ProductId = @id", Db.P("@id", ProductId));
            return 2;
        }
        Db.Execute("DELETE FROM Products WHERE ProductId = @id", Db.P("@id", ProductId));
        return 1;
    }

    private static string Clean(string value)
    {
        return string.IsNullOrWhiteSpace(value) ? null : value.Trim();
    }

    private static string EscapeLike(string value)
    {
        return value.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]");
    }
}

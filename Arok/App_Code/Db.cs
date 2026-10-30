using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

/// <summary>
/// Small ADO.NET helper used by every repository class.
/// All SQL is sent with parameters (never string concatenation of user input)
/// to protect against SQL injection.
/// </summary>
public static class Db
{
    public static string ConnectionString
    {
        get { return ConfigurationManager.ConnectionStrings["ArokDB"].ConnectionString; }
    }

    /// <summary>Creates a parameter; null values are sent as DBNull.</summary>
    public static SqlParameter P(string name, object value)
    {
        return new SqlParameter(name, value ?? DBNull.Value);
    }

    public static DataTable Query(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = new SqlConnection(ConnectionString))
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            AddParameters(cmd, parameters);
            DataTable table = new DataTable();
            using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
            {
                adapter.Fill(table);
            }
            return table;
        }
    }

    /// <summary>Returns the first row of the result, or null when there is none.</summary>
    public static DataRow QueryRow(string sql, params SqlParameter[] parameters)
    {
        DataTable table = Query(sql, parameters);
        return table.Rows.Count > 0 ? table.Rows[0] : null;
    }

    public static object Scalar(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = new SqlConnection(ConnectionString))
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            AddParameters(cmd, parameters);
            con.Open();
            object result = cmd.ExecuteScalar();
            return result == DBNull.Value ? null : result;
        }
    }

    public static int Execute(string sql, params SqlParameter[] parameters)
    {
        using (SqlConnection con = new SqlConnection(ConnectionString))
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            AddParameters(cmd, parameters);
            con.Open();
            return cmd.ExecuteNonQuery();
        }
    }

    /// <summary>Starts a transaction; use inside a using block and call Commit().</summary>
    public static DbTransactionScope Begin()
    {
        return new DbTransactionScope(ConnectionString);
    }

    internal static void AddParameters(SqlCommand cmd, SqlParameter[] parameters)
    {
        if (parameters == null) return;
        foreach (SqlParameter p in parameters)
        {
            if (p.Value == null) p.Value = DBNull.Value;
            cmd.Parameters.Add(p);
        }
    }
}

/// <summary>
/// Wraps a SqlConnection + SqlTransaction so that several statements
/// (e.g. checkout: create order, add items, reduce stock, clear cart)
/// either all succeed or are all rolled back.
/// </summary>
public class DbTransactionScope : IDisposable
{
    private readonly SqlConnection _con;
    private readonly SqlTransaction _tx;
    private bool _done;

    public DbTransactionScope(string connectionString)
    {
        _con = new SqlConnection(connectionString);
        _con.Open();
        _tx = _con.BeginTransaction();
    }

    private SqlCommand Cmd(string sql, SqlParameter[] parameters)
    {
        SqlCommand cmd = new SqlCommand(sql, _con, _tx);
        Db.AddParameters(cmd, parameters);
        return cmd;
    }

    public DataTable Query(string sql, params SqlParameter[] parameters)
    {
        using (SqlCommand cmd = Cmd(sql, parameters))
        using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
        {
            DataTable table = new DataTable();
            adapter.Fill(table);
            return table;
        }
    }

    public object Scalar(string sql, params SqlParameter[] parameters)
    {
        using (SqlCommand cmd = Cmd(sql, parameters))
        {
            object result = cmd.ExecuteScalar();
            return result == DBNull.Value ? null : result;
        }
    }

    public int Execute(string sql, params SqlParameter[] parameters)
    {
        using (SqlCommand cmd = Cmd(sql, parameters))
        {
            return cmd.ExecuteNonQuery();
        }
    }

    public void Commit()
    {
        _tx.Commit();
        _done = true;
    }

    public void Rollback()
    {
        if (!_done)
        {
            _tx.Rollback();
            _done = true;
        }
    }

    public void Dispose()
    {
        try { Rollback(); }
        catch { /* connection may already be closed */ }
        _tx.Dispose();
        _con.Dispose();
    }
}

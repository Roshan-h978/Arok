using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;
using System.Web.Hosting;

/// <summary>
/// Creates App_Data\ArokDB.mdf automatically on the first request if it does
/// not exist yet, by running App_Data\ArokDB_Setup.sql against SQL Server
/// Express LocalDB. After that the site connects with the AttachDbFilename
/// connection string stored in Web.config, so graders need zero setup.
/// It also creates the store administrator from Web.config if there is none.
/// </summary>
public static class DbInitializer
{
    private static readonly object _lock = new object();
    private static bool _ready;

    public static void EnsureDatabase()
    {
        if (_ready) return;
        lock (_lock)
        {
            if (_ready) return;

            CreateDatabaseIfMissing();
            UserRepository.EnsureAdmin();
            _ready = true;
        }
    }

    private static void CreateDatabaseIfMissing()
    {
        string auto = ConfigurationManager.AppSettings["AutoCreateDatabase"];
        if (!string.Equals(auto, "true", StringComparison.OrdinalIgnoreCase)) return;

        SqlConnectionStringBuilder builder = new SqlConnectionStringBuilder(Db.ConnectionString);
        string attach = builder.AttachDBFilename;
        string dataDir = HostingEnvironment.MapPath("~/App_Data");
        if (string.IsNullOrEmpty(attach))
        {
            // A normal server database (for example Azure SQL on the hosted demo): create the
            // tables the first time, then optionally load the demo catalogue.
            PrepareServerDatabase(dataDir);
            return;
        }

        string fileName = attach.Replace("|DataDirectory|", string.Empty).TrimStart('\\', '/');
        string mdfPath = Path.IsPathRooted(fileName) ? fileName : Path.Combine(dataDir, fileName);
        if (File.Exists(mdfPath)) return;

        try
        {
            CreateDatabase(builder, mdfPath, Path.Combine(dataDir, "ArokDB_Setup.sql"));
        }
        catch (Exception ex)
        {
            throw new InvalidOperationException(
                "The Arok database could not be created in App_Data. Please make sure SQL Server Express LocalDB " +
                "is installed (it comes with Visual Studio) and see ReadMe.html for manual setup. Details: " + ex.Message, ex);
        }
    }

    private static void CreateDatabase(SqlConnectionStringBuilder original, string mdfPath, string scriptPath)
    {
        string ldfPath = Path.Combine(Path.GetDirectoryName(mdfPath), Path.GetFileNameWithoutExtension(mdfPath) + "_log.ldf");
        if (File.Exists(ldfPath)) File.Delete(ldfPath); // an old log file would block creation

        string dbName = "ArokDB_" + Guid.NewGuid().ToString("N");

        SqlConnectionStringBuilder master = new SqlConnectionStringBuilder();
        master.DataSource = original.DataSource;
        master.IntegratedSecurity = original.IntegratedSecurity;
        if (!original.IntegratedSecurity)
        {
            master.UserID = original.UserID;
            master.Password = original.Password;
        }
        master.InitialCatalog = "master";
        master.ConnectTimeout = 60;
        master.Pooling = false;

        using (SqlConnection con = new SqlConnection(master.ConnectionString))
        {
            con.Open();
            Run(con, "CREATE DATABASE [" + dbName + "] ON PRIMARY (NAME = N'ArokDB', FILENAME = N'" + mdfPath.Replace("'", "''") +
                     "') LOG ON (NAME = N'ArokDB_log', FILENAME = N'" + ldfPath.Replace("'", "''") + "')");

            bool success = false;
            try
            {
                con.ChangeDatabase(dbName);
                string script = File.ReadAllText(scriptPath);
                foreach (string batch in Regex.Split(script, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase))
                {
                    if (batch.Trim().Length > 0) Run(con, batch);
                }
                success = true;
            }
            finally
            {
                con.ChangeDatabase("master");
                Run(con, "ALTER DATABASE [" + dbName + "] SET SINGLE_USER WITH ROLLBACK IMMEDIATE");
                if (success)
                    Run(con, "EXEC sp_detach_db @dbname = N'" + dbName + "'");
                else
                    Run(con, "DROP DATABASE [" + dbName + "]");
            }
        }
        SqlConnection.ClearAllPools();
    }

    private static void PrepareServerDatabase(string dataDir)
    {
        using (SqlConnection con = new SqlConnection(Db.ConnectionString))
        {
            con.Open();
            bool hasTables;
            using (SqlCommand check = new SqlCommand("SELECT CASE WHEN OBJECT_ID(N'dbo.Users', N'U') IS NULL THEN 0 ELSE 1 END", con))
                hasTables = (int)check.ExecuteScalar() == 1;
            if (!hasTables) RunScript(con, Path.Combine(dataDir, "ArokDB_Setup.sql"));

            string seed = ConfigurationManager.AppSettings["SeedDemoData"];
            if (string.Equals(seed, "true", StringComparison.OrdinalIgnoreCase))
                RunScript(con, Path.Combine(dataDir, "ArokDB_Demo.sql")); // adds products only to an empty store
        }
    }

    private static void RunScript(SqlConnection con, string scriptPath)
    {
        string script = File.ReadAllText(scriptPath);
        foreach (string batch in Regex.Split(script, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase))
        {
            if (batch.Trim().Length > 0) Run(con, batch);
        }
    }

    private static void Run(SqlConnection con, string sql)
    {
        using (SqlCommand cmd = new SqlCommand(sql, con))
        {
            cmd.CommandTimeout = 120;
            cmd.ExecuteNonQuery();
        }
    }
}

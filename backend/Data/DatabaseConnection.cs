using Microsoft.Data.SqlClient;

namespace TCMS.Backend.Data;

public class DatabaseConnection
{
    private readonly string _connectionString;

    public DatabaseConnection(IConfiguration configuration)
    {
        _connectionString = configuration
            .GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException(
                "Database connection string is missing.");
    }

    // Name of the application database (from the connection string)
    public string DatabaseName
    {
        get
        {
            var builder = new SqlConnectionStringBuilder(_connectionString);
            return string.IsNullOrWhiteSpace(builder.InitialCatalog)
                ? "TCMS"
                : builder.InitialCatalog;
        }
    }

    public SqlConnection CreateConnection()
    {
        return new SqlConnection(_connectionString);
    }

    // Same server and credentials, but pointed at "master".
    // Used only by the seeder to create the database if it is missing.
    public SqlConnection CreateMasterConnection()
    {
        var builder = new SqlConnectionStringBuilder(_connectionString)
        {
            InitialCatalog = "master"
        };

        return new SqlConnection(builder.ConnectionString);
    }
}

<%@ Application Language="C#" %>

<script runat="server">

    void Application_BeginRequest(object sender, EventArgs e)
    {
        // Creates App_Data\ArokDB.mdf on the very first request if it is missing.
        DbInitializer.EnsureDatabase();
    }

    void Application_PostAuthenticateRequest(object sender, EventArgs e)
    {
        // Adds the user's role (stored in the Forms ticket) so role-based authorization works.
        Auth.AttachRoles(HttpContext.Current);
    }

</script>

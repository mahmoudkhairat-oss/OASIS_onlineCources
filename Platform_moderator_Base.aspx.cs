using System;

public partial class Platform_moderator_Base : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // Add security check if needed
        if (Session["EmpNo"] == null)
        {
            // Response.Redirect("Login.aspx");
        }
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        Session.Abandon();
        Session.Clear();
        Response.Redirect("Login.aspx");
    }
}
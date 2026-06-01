using System;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;

public partial class Platform_financedep : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) LoadPendingPackages();
    }

    private void LoadPendingPackages()
    {
        string sql = @"SELECT p.package_id, p.emp_no, p.creation_date, p.package_published,
                              ISNULL(ds.ActualCount, 0) as ActualSessionCount,
                              ISNULL(p.Package_price_LE, 0) as Package_price_LE, 
                              ISNULL(p.Package_price_dollar, 0) as Package_price_dollar, 
                              s.Mat_name, s.Mat_level, 
                              t.topic_desc, 
                              e.emp_name, 
                              g.grade_desc
                       FROM platform_MainSession p
                       LEFT JOIN (
                           SELECT Package_no, COUNT(avail_id) as ActualCount 
                           FROM platform_DetailedSession 
                           GROUP BY Package_no
                       ) ds ON p.package_id = ds.Package_no
                       INNER JOIN platform_Subject s ON p.Mat_no = s.Mat_no
                       INNER JOIN Platform_topics t ON p.topic_no = t.topic_ser
                       INNER JOIN employee e ON p.emp_no = e.emp_no
                       INNER JOIN reg_grades g ON p.grade_id = g.grade_id
                
                       ORDER BY p.creation_date DESC";

        try
        {
            DataTable dt = new DataTable();
            using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS)) { adp.Fill(dt); }
            gvFinance.DataSource = dt;
            gvFinance.DataBind();
        }
        catch (Exception ex) { ShowStatus("Error: " + ex.Message, false); }
    }

    protected void gvFinance_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "Publish")
        {
            int index = Convert.ToInt32(e.CommandArgument);
            int pkgId = Convert.ToInt32(gvFinance.DataKeys[index].Value);
            string le = ((TextBox)gvFinance.Rows[index].FindControl("txtPriceLE")).Text;
            string usd = ((TextBox)gvFinance.Rows[index].FindControl("txtPriceUSD")).Text;

            decimal pLe, pUsd;
            if (decimal.TryParse(le, out pLe) && decimal.TryParse(usd, out pUsd))
            {
                UpdateRecord(pkgId, pLe, pUsd);
            }
            else { ShowStatus("Please enter valid numeric amounts.", false); }
        }
    }

    private void UpdateRecord(int id, decimal le, decimal usd)
    {
        string sql = "UPDATE platform_MainSession SET Package_price_LE=@le, Package_price_dollar=@usd  WHERE package_id=@id";
        try
        {
            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@le", le);
                cmd.Parameters.AddWithValue("@usd", usd);
                cmd.Parameters.AddWithValue("@id", id);
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                cmd.ExecuteNonQuery();
            }
            ShowStatus("Success! Package #" + id + " has been updated and published.", true);
            LoadPendingPackages();
        }
        catch (Exception ex) { ShowStatus("Database Error: " + ex.Message, false); }
        finally { DL.Conn_OASIS.Close(); }
    }

    private void ShowStatus(string msg, bool isSuccess)
    {
        lblStatus.Visible = true;
        lblStatus.Text = msg;
        lblStatus.CssClass = isSuccess ? "alert-banner status-success" : "alert-banner status-error";
    }
}
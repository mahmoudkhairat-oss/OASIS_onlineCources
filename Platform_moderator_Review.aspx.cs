using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using System.Web.Services;
using System.Collections.Generic;
using System.Web.Script.Serialization;

public partial class Platform_moderator_Review : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) LoadPendingReviews();
    }

    protected void LoadPendingReviews()
    {
        string sql = "SELECT p.package_id, p.emp_no, e.emp_name, s.Mat_name, s.Mat_level, g.grade_desc, " +
                     "ISNULL(p.Package_price_LE, 0) as Package_price_LE, ISNULL(p.Package_price_dollar, 0) as Package_price_dollar, p.package_published " +
                     "FROM platform_MainSession p " +
                     "INNER JOIN employee e ON p.emp_no = e.emp_no " +
                     "INNER JOIN platform_Subject s ON p.Mat_no = s.Mat_no " +
                     "INNER JOIN reg_grades g ON p.grade_id = g.grade_id " +
                     "WHERE CAST(p.package_published AS NVARCHAR(50)) IN ('Pending', 'Published') OR p.package_published IS NULL " +
                     "ORDER BY p.creation_date DESC";

        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS)) { adp.Fill(dt); }
        rptPackages.DataSource = dt;
        rptPackages.DataBind();
    }

    [WebMethod]
    public static string GetCalendarEvents()
    {
        dataLayer data = new dataLayer();
        List<object> events = new List<object>();
        string sql = "SELECT d.Package_no, d.avail_date, d.start_time, d.end_time, s.Mat_name, p.package_published, e.emp_name " +
                     "FROM platform_DetailedSession d " +
                     "INNER JOIN platform_MainSession p ON d.Package_no = p.package_id " +
                     "INNER JOIN platform_Subject s ON p.Mat_no = s.Mat_no " +
                     "INNER JOIN employee e ON p.emp_no = e.emp_no";

        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, data.Conn_OASIS)) { adp.Fill(dt); }

        foreach (DataRow row in dt.Rows)
        {
            string status = row["package_published"].ToString();
            string dateStr = Convert.ToDateTime(row["avail_date"]).ToString("yyyy-MM-dd");
            events.Add(new
            {
                id = row["Package_no"].ToString(),
                title = row["emp_name"].ToString() + " - " + row["Mat_name"].ToString(),
                start = dateStr + "T" + row["start_time"].ToString(),
                end = dateStr + "T" + row["end_time"].ToString(),
                className = (status == "Published") ? "fc-event-published" : "fc-event-pending"
            });
        }
        return new JavaScriptSerializer().Serialize(events);
    }

    public DataTable GetSessionDates(object packageId)
    {
        string sql = "SELECT avail_date, start_time, end_time  FROM platform_DetailedSession WHERE Package_no = @pid ORDER BY avail_date ASC";
        DataTable dt = new DataTable();
        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@pid", packageId);
            using (SqlDataAdapter adp = new SqlDataAdapter(cmd)) { adp.Fill(dt); }
        }
        return dt;
    }

    protected void rptPackages_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int id = Convert.ToInt32(e.CommandArgument);
        UpdateStatus(id, e.CommandName == "Approve" ? "Published" : "Pending");
    }

    private void UpdateStatus(int id, string status)
    {
        string sql = "UPDATE platform_MainSession SET package_published = @status WHERE package_id = @id";
        try
        {
            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@status", status);
                cmd.Parameters.AddWithValue("@id", id);
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                cmd.ExecuteNonQuery();
            }
            lblStatus.Visible = true;
            lblStatus.Text = "✅ Package #" + id.ToString() + " updated to " + status;
            lblStatus.CssClass = "alert alert-success";
            LoadPendingReviews();
        }
        catch (Exception ex) { }
        finally { DL.Conn_OASIS.Close(); }
    }

    protected void rptPackages_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
        {
            DataRowView row = (DataRowView)e.Item.DataItem;
            Panel pnl = (Panel)e.Item.FindControl("pnlPackageCard");
            if (row["package_published"].ToString() == "Published") pnl.Style["border-left"] = "8px solid #10b981";
            else pnl.Style["border-left"] = "8px solid #f59e0b";
        }
    }
}
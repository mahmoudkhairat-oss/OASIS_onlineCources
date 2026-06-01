using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

public partial class Platform_Teacher_attendance : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["EmpNo"] == null) Response.Redirect("Login.aspx");

        if (!IsPostBack)
        {
            string pkgID = Request.QueryString["pkg"];
            if (!string.IsNullOrEmpty(pkgID))
            {
                litPkgID.Text = pkgID;
                LoadPackageHeader(pkgID);
                LoadSessionDates(pkgID);
            }
        }
    }

    private void LoadPackageHeader(string pkgID)
    {
        string sql = "SELECT S.Mat_name FROM platform_MainSession M JOIN platform_Subject S ON M.Mat_no = S.Mat_no WHERE M.package_id = @id";
        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@id", pkgID);
            adp.Fill(dt);
            if (dt.Rows.Count > 0) litCourseName.Text = dt.Rows[0]["Mat_name"].ToString();
        }
    }

    private void LoadSessionDates(string pkgID)
    {
        // Fixed CAST to prevent varchar/time incompatibility
        string sql = @"SELECT avail_id, (CONVERT(varchar, avail_date, 106) + ' | ' + CAST(start_time AS varchar(5))) as Display 
                       FROM platform_DetailedSession WHERE Package_no = @id ORDER BY avail_date ASC";
        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@id", pkgID);
            adp.Fill(dt);
            ddlSessions.DataSource = dt;
            ddlSessions.DataTextField = "Display";
            ddlSessions.DataValueField = "avail_id";
            ddlSessions.DataBind();
            ddlSessions.Items.Insert(0, new ListItem("-- CHOOSE SESSION DATE --", "0"));
        }
    }

    protected void ddlSessions_SelectedIndexChanged(object sender, EventArgs e)
    {
        if (ddlSessions.SelectedValue != "0")
        {
            LoadStudents(litPkgID.Text);
            pnlSave.Visible = (rptStudents.Items.Count > 0);
        }
        else
        {
            rptStudents.DataSource = null;
            rptStudents.DataBind();
            litCount.Text = "0";
            pnlSave.Visible = false;
        }
    }

    private void LoadStudents(string pkgID)
    {
        string sql = @"SELECT B.booking_id, B.std_id, E.emp_name 
                       FROM platform_Session_bookings B
                       INNER JOIN Employee E ON B.std_id = E.emp_no
                       WHERE B.avail_id = @id AND B.booking_status = 1";
        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@id", pkgID);
            adp.Fill(dt);
            rptStudents.DataSource = dt;
            rptStudents.DataBind();
            litCount.Text = dt.Rows.Count.ToString();

            // After loading students, check if attendance was already saved for this specific date
            LoadExistingAttendance(ddlSessions.SelectedValue);
        }
    }

    private void LoadExistingAttendance(string detailedSessionID)
    {
        foreach (RepeaterItem item in rptStudents.Items)
        {
            HiddenField hdnBookingID = (HiddenField)item.FindControl("hdnBookingID");
            RadioButtonList rbl = (RadioButtonList)item.FindControl("rblAttendance");

            string sql = "SELECT status FROM platform_Attendance WHERE booking_id = @bid AND detailed_session_id = @dsid";
            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@bid", hdnBookingID.Value);
                cmd.Parameters.AddWithValue("@dsid", detailedSessionID);
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                object result = cmd.ExecuteScalar();
                if (result != null) rbl.SelectedValue = result.ToString();
                DL.Conn_OASIS.Close();
            }
        }
    }

    protected void btnSaveAttendance_Click(object sender, EventArgs e)
    {
        foreach (RepeaterItem item in rptStudents.Items)
        {
            HiddenField hdnBookingID = (HiddenField)item.FindControl("hdnBookingID");
            RadioButtonList rbl = (RadioButtonList)item.FindControl("rblAttendance");

            SaveAttendanceToDB(hdnBookingID.Value, ddlSessions.SelectedValue, rbl.SelectedValue);
        }
        ClientScript.RegisterStartupScript(this.GetType(), "msg", "alert('Attendance Saved Successfully for " + ddlSessions.SelectedItem.Text + "');", true);
    }

    private void SaveAttendanceToDB(string bookingID, string detailedID, string status)
    {
        string sql = @"IF EXISTS (SELECT 1 FROM platform_Attendance WHERE booking_id = @bid AND detailed_session_id = @dsid)
                       UPDATE platform_Attendance SET status = @status, entry_date = GETDATE() WHERE booking_id = @bid AND detailed_session_id = @dsid
                       ELSE
                       INSERT INTO platform_Attendance (booking_id, detailed_session_id, status, entry_date) VALUES (@bid, @dsid, @status, GETDATE())";

        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@bid", bookingID);
            cmd.Parameters.AddWithValue("@dsid", detailedID);
            cmd.Parameters.AddWithValue("@status", status);
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
            cmd.ExecuteNonQuery();
            DL.Conn_OASIS.Close();
        }
    }
}
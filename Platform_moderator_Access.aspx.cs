using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

public partial class Platform_moderator_Access : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // Priority: QueryString sid -> Session StudentID -> Empty
            string sid = Request.QueryString["sid"] ?? (Session["StudentID"] != null ? Session["StudentID"].ToString() : "");
            litStudentID.Text = sid;

            LoadTeachersList();
            GetCalendarData();
        }
    }

    private void LoadTeachersList()
    {
        DataTable dt = new DataTable();
        string sql = "SELECT DISTINCT E.emp_no, E.emp_name FROM employee E INNER JOIN platform_session_bookings B ON E.emp_no = B.emp_no ORDER BY E.emp_name";

        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            try
            {
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                da.Fill(dt);
                ddlTeacher.DataSource = dt;
                ddlTeacher.DataTextField = "emp_name";
                ddlTeacher.DataValueField = "emp_no";
                ddlTeacher.DataBind();
                ddlTeacher.Items.Insert(0, new ListItem("All Teachers", "0"));
            }
            catch { /* Error handling */ }
        }
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        GetCalendarData();
    }

    protected void btnReset_Click(object sender, EventArgs e)
    {
        ddlTeacher.SelectedIndex = 0;
        ddlLocation.SelectedIndex = 0;
        txtDate.Text = "";
        GetCalendarData();
    }

    private void GetCalendarData()
    {
        string sid = litStudentID.Text;
        if (string.IsNullOrEmpty(sid)) return;

        // Note: Joining with Online_Link from availability table
        string query = @"SELECT E.emp_name, E.emp_pic, V.avail_date, V.start_time, V.end_time,
                               T.task_name + ' - ' + T.task_name_subname AS FullTaskName,
                               CASE WHEN B.booking_status = 1 THEN 'Active' ELSE 'Cancelled' END AS StatusName,
                               V.Online_Link, 
                               CASE WHEN V.loc_id = 1 THEN 'In Site' WHEN V.loc_id = 2 THEN 'Online' ELSE '' END AS LocationName,
                               PS.Mat_name, B.booking_id 
                        FROM platform_session_bookings B 
                        INNER JOIN employee E ON B.emp_no = E.emp_no
                        INNER JOIN platform_teacher_availability V ON B.avail_id = V.avail_id
                        INNER JOIN platform_teacher_tasks T ON V.task_no = T.task_ser
                        INNER JOIN platform_Subject PS ON PS.Mat_no = V.Mat_no
                      ";

        // Append filters
        if (ddlTeacher.SelectedValue != "0") query += " AND E.emp_no = @emp ";
        if (ddlLocation.SelectedValue != "0") query += " AND V.loc_id = @loc ";
        if (!string.IsNullOrEmpty(txtDate.Text)) query += " AND V.avail_date >= @date ";

        query += " ORDER BY V.avail_date DESC";

        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@sid", sid);
            cmd.Parameters.AddWithValue("@emp", ddlTeacher.SelectedValue);
            cmd.Parameters.AddWithValue("@loc", ddlLocation.SelectedValue);
            cmd.Parameters.AddWithValue("@date", string.IsNullOrEmpty(txtDate.Text) ? (object)DBNull.Value : txtDate.Text);

            try
            {
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                rptCalendar.DataSource = dt;
                rptCalendar.DataBind();
            }
            catch (Exception ex)
            {
                // Error feedback for moderator
            }
            finally
            {
                DL.Conn_OASIS.Close();
            }
        }
    }
}
using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Platform_details : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();
    string currentMonth = "";

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["StudentID"] == null) { Response.Redirect("Login.aspx"); return; }

        if (!IsPostBack)
        {
            LoadHeaderData();
            PopulateFilters();
            BindAvailability();
        }
    }

    protected string GetMonthHeader(object dateObj)
    {
        if (dateObj == DBNull.Value || dateObj == null) return "";
        DateTime date = Convert.ToDateTime(dateObj);
        string month = date.ToString("MMMM yyyy");

        if (month != currentMonth)
        {
            currentMonth = month;
            return string.Format("<div class='month-divider'>{0}</div>", month);
        }
        return "";
    }

    private void PopulateFilters()
    {
        string mTask = Request.QueryString["Main_task"] ?? "";

        // Populate Teachers
        string qTeacher = "SELECT DISTINCT E.emp_no, E.emp_name FROM platform_MainSession V JOIN employee E ON V.emp_no = E.emp_no WHERE V.topic_no = @mtask";
        using (SqlCommand cmd = new SqlCommand(qTeacher, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@mtask", mTask);
            DataTable dt = new DataTable();
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            da.Fill(dt);
            ddlTeacher.DataSource = dt;
            ddlTeacher.DataTextField = "emp_name";
            ddlTeacher.DataValueField = "emp_no";
            ddlTeacher.DataBind();
            ddlTeacher.Items.Insert(0, new ListItem("All Teachers", ""));
        }

        // Populate Subjects
        string qSub = "SELECT DISTINCT S.mat_no, S.Mat_name FROM platform_MainSession V JOIN platform_Subject S ON V.mat_no = S.mat_no WHERE V.topic_no = @mtask";
        using (SqlCommand cmd = new SqlCommand(qSub, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@mtask", mTask);
            DataTable dt = new DataTable();
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            da.Fill(dt);
            ddlSubject.DataSource = dt;
            ddlSubject.DataTextField = "Mat_name";
            ddlSubject.DataValueField = "mat_no";
            ddlSubject.DataBind();
            ddlSubject.Items.Insert(0, new ListItem("All Subjects", ""));
        }
    }

    protected void Filter_Changed(object sender, EventArgs e)
    {
        currentMonth = "";
        BindAvailability();
    }

    private void LoadHeaderData()
    {
        string sid = Session["StudentID"].ToString();
        string mTask = Request.QueryString["Main_task"] ?? "";

        // Get Task Title
        string queryTask = "SELECT TOP 1 task_name FROM platform_teacher_tasks WHERE task_ser = @mTask";
        using (SqlCommand cmd = new SqlCommand(queryTask, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@mTask", mTask);
            DL.Conn_OASIS.Open();
            object res = cmd.ExecuteScalar();
            litTaskNameLarge.Text = res != null ? res.ToString() : "Course Details";
            DL.Conn_OASIS.Close();
        }

        // Get Student Details
        string queryStudent = "SELECT TOP 1 std_firstname, std_picture, current_grade FROM reg_student s JOIN reg_studgrade g ON s.std_id = g.std_id WHERE g.school_year = 20252026 AND s.std_id = @sid";
        using (SqlCommand cmd = new SqlCommand(queryStudent, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@sid", sid);
            DL.Conn_OASIS.Open();
            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    litStudentName.Text = dr["std_firstname"].ToString();
                    litStudentGrade.Text = dr["current_grade"].ToString();
                    string pic = dr["std_picture"].ToString();
                    imgStudentHeader.ImageUrl = !string.IsNullOrEmpty(pic) ? "~/" + pic : "https://img.icons8.com/bubbles/100/student-female.png";
                }
            }
            DL.Conn_OASIS.Close();
        }
    }

    private void BindAvailability()
    {
        string mTask = Request.QueryString["Main_task"] ?? "";

        string query = @"
            SELECT 
                V.package_id, V.Topic_details, V.max_students,
                E.emp_name, E.emp_pic, n.NationalityDescriptionFR,
                S.Mat_level + ' - ' + S.Mat_name AS mat_name,
                T.task_name + ' ' + ISNULL(T.task_name_subname, '') AS [TASK],
                CAST(V.Package_price_LE AS INT) AS Package_price_LE, 
                CAST(V.Package_price_dollar AS INT) AS Package_price_dollar,
                MIN(D.avail_date) as StartDate, 
                MIN(V.loc_id) as loc_id,
                COUNT(D.Package_no) as SessionCount,
                (SELECT COUNT(*) FROM platform_Session_bookings B WHERE B.avail_id = V.package_id) as BookedCount
            FROM platform_MainSession V
            JOIN employee E ON V.emp_no = E.emp_no
            JOIN nationality n ON E.emp_nationality = n.NationalityID
            JOIN platform_Subject S ON V.Mat_no = S.mat_no
            JOIN platform_teacher_tasks T ON V.topic_no = T.task_ser
            LEFT JOIN platform_DetailedSession D ON V.package_id = D.Package_no
            WHERE V.topic_no = @mtask AND V.package_published = 'Published' ";

        if (!string.IsNullOrEmpty(ddlTeacher.SelectedValue)) query += " AND V.emp_no = @emp";
        if (!string.IsNullOrEmpty(ddlSubject.SelectedValue)) query += " AND V.Mat_no = @sub";
        if (!string.IsNullOrEmpty(ddlLocation.SelectedValue)) query += " AND V.loc_id = @loc";

        query += @" GROUP BY 
                    V.package_id, V.Topic_details, V.Package_price_LE, V.Package_price_dollar, V.max_students,
                    E.emp_name, E.emp_pic, n.NationalityDescriptionFR, 
                    S.Mat_level, S.Mat_name, T.task_name, T.task_name_subname
                    ORDER BY StartDate ASC";

        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@mtask", mTask);
            if (!string.IsNullOrEmpty(ddlTeacher.SelectedValue)) cmd.Parameters.AddWithValue("@emp", ddlTeacher.SelectedValue);
            if (!string.IsNullOrEmpty(ddlSubject.SelectedValue)) cmd.Parameters.AddWithValue("@sub", ddlSubject.SelectedValue);
            if (!string.IsNullOrEmpty(ddlLocation.SelectedValue)) cmd.Parameters.AddWithValue("@loc", ddlLocation.SelectedValue);

            DataTable dt = new DataTable();
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            da.Fill(dt);
            rptSlots.DataSource = dt;
            rptSlots.DataBind();
        }
    }

    protected void rptSlots_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
        {
            DataRowView drv = (DataRowView)e.Item.DataItem;
            int max = Convert.ToInt32(drv["max_students"]);
            int booked = Convert.ToInt32(drv["BookedCount"]);
            Button btn = (Button)e.Item.FindControl("btnReserve");

            if (booked >= max)
            {
                btn.Enabled = false;
                btn.Text = "Fully Booked ⚠️";
                btn.CssClass = "btn-book btn-disabled";
            }

            string packageId = drv["package_id"].ToString();
            Repeater rptSessions = (Repeater)e.Item.FindControl("rptSessionList");
            string sessionQuery = "SELECT avail_date, start_time FROM platform_DetailedSession WHERE Package_no = @pkgId ORDER BY avail_date ASC";
            using (SqlCommand cmd = new SqlCommand(sessionQuery, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@pkgId", packageId);
                DataTable dtSessions = new DataTable();
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                da.Fill(dtSessions);
                rptSessions.DataSource = dtSessions;
                rptSessions.DataBind();
            }
        }
    }

    protected void Reserve_Click(object sender, EventArgs e)
    {
        Button btn = (Button)sender;
        string pkgId = btn.CommandArgument;
        string sid = Session["StudentID"].ToString();

        try
        {
            DL.Conn_OASIS.Open();
            string checkQuery = "SELECT COUNT(*) FROM platform_Session_bookings WHERE std_id = @sid AND avail_id = @pkgId";
            using (SqlCommand cmd = new SqlCommand(checkQuery, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@sid", sid);
                cmd.Parameters.AddWithValue("@pkgId", pkgId);
                if ((int)cmd.ExecuteScalar() > 0)
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Already subscribed!');", true);
                    return;
                }
            }

            string ins = "INSERT INTO platform_Session_bookings (std_id, avail_id, booking_date) VALUES (@sid, @pkgId, GETDATE())";
            using (SqlCommand cmd = new SqlCommand(ins, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@sid", sid);
                cmd.Parameters.AddWithValue("@pkgId", pkgId);
                cmd.ExecuteNonQuery();
            }
            ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Subscription successful! 🚀');", true);
            BindAvailability();
        }
        catch (Exception ex)
        {
            ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Error: " + ex.Message.Replace("'", "") + "');", true);
        }
        finally { DL.Conn_OASIS.Close(); }
    }

    protected void Logout_Click(object sender, EventArgs e)
    {
        Session.Clear();
        Response.Redirect("Login.aspx");
    }
}
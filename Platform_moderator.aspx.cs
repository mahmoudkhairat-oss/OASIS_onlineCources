using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

public partial class Platform_moderator : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            PopulateTeacherFilter();
            LoadModeratorData(null, null);
        }
    }

    private void PopulateTeacherFilter()
    {
        string sql = @"SELECT DISTINCT E.emp_no, E.emp_name 
                       FROM platform_session_ratings R 
                       JOIN platform_DetailedSession V ON R.booking_id = V.avail_id 
                       JOIN employee E ON V.emp_no = E.emp_no";

        DataTable dt = new DataTable();
        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            try
            {
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                da.Fill(dt);
                ddlTeacherFilter.DataSource = dt;
                ddlTeacherFilter.DataTextField = "emp_name";
                ddlTeacherFilter.DataValueField = "emp_no";
                ddlTeacherFilter.DataBind();
                ddlTeacherFilter.Items.Insert(0, new ListItem("All Teachers", "0"));
            }
            finally { DL.Conn_OASIS.Close(); }
        }
    }

    protected void LoadModeratorData(object sender, EventArgs e)
    {
        string query = @"SELECT E.emp_name, E.emp_pic, V.avail_date, PS.Mat_name,S.std_firstname+' '+P.father_fullname as nom, 
                                R.q_teacher, R.q_resources, R.q_platform, R.q_clarity, R.q_overall, 
                                R.student_comment, R.rating_date
                         FROM platform_session_ratings R
                         INNER JOIN platform_DetailedSession V ON R.booking_id = V.avail_id
                         INNER JOIN employee E ON V.emp_no = E.emp_no
                         INNER JOIN platform_Subject PS ON V.mat_no = PS.Mat_no
                         inner join reg_student S on R.std_id = S.std_id
                          inner join reg_parent P on P.father_id = S.father_id
                         WHERE 1=1";

        if (ddlTeacherFilter.SelectedValue != "0")
            query += " AND E.emp_no = @emp";

        if (ddlScoreFilter.SelectedValue == "1") query += " AND R.q_overall < 3";
        else if (ddlScoreFilter.SelectedValue == "2") query += " AND R.q_overall = 5";

        query += " ORDER BY R.rating_date DESC";

        DataTable dt = new DataTable();
        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            if (ddlTeacherFilter.SelectedValue != "0")
                cmd.Parameters.AddWithValue("@emp", ddlTeacherFilter.SelectedValue);

            try
            {
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                da.Fill(dt);
                gvModerator.DataSource = dt;
                gvModerator.DataBind();

                if (dt.Rows.Count > 0)
                {
                    litTotal.Text = dt.Rows.Count.ToString();
                    object avgObj = dt.Compute("AVG(q_overall)", "");
                    if (avgObj != DBNull.Value)
                    {
                        double avg = Convert.ToDouble(avgObj);
                        litHealth.Text = (avg * 20).ToString("N0") + "% Satisfaction";
                    }
                }
                else { litTotal.Text = "0"; litHealth.Text = "No Data"; }
            }
            finally { DL.Conn_OASIS.Close(); }
        }
    }

    protected string GetClass(object rating)
    {
        if (rating == DBNull.Value) return "";
        int r = Convert.ToInt32(rating);
        if (r >= 4) return "rank-high";
        if (r == 3) return "rank-mid";
        return "rank-low";
    }
}
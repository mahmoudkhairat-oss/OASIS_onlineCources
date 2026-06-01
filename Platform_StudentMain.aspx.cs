using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

public partial class Platform_StudentMain : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            if (Session["userID"] != null)
            {
                GetStudentProfile();
                GetDynamicTasks();
                GetRegisteredCourses();
                lbl_source.Text = Session["UserSource"].ToString();
            
            }
            else
            {
                Response.Redirect("Login.aspx"); // Safe fallback
            }
        }
    }

    private void GetStudentProfile()
    {
        string sid = Session["userID"].ToString();
        string query = @"SELECT 
    std_firstname COLLATE DATABASE_DEFAULT AS std_firstname, 
    grade_desc COLLATE DATABASE_DEFAULT AS grade_desc, 
    std_picture COLLATE DATABASE_DEFAULT AS std_picture 
FROM reg_student 
INNER JOIN reg_studgrade ON reg_studgrade.std_id = reg_student.std_id 
INNER JOIN reg_grades ON reg_grades.grade_id = reg_studgrade.current_grade 
WHERE reg_studgrade.school_year = 20252026 AND reg_student.std_id = @sid

UNION 

SELECT 
    rs.std_firstname COLLATE DATABASE_DEFAULT, 
    rg.grade_desc COLLATE DATABASE_DEFAULT, 
    rs.std_picture COLLATE DATABASE_DEFAULT
FROM oasisHub.reg_student_OS rs
INNER JOIN oasisHub.reg_studgrade_OS rsg ON rsg.std_id = rs.std_id
INNER JOIN reg_grades rg ON rg.grade_id = rsg.current_grade
WHERE rsg.school_year = 20252026 AND rs.std_id = @sid;";

        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@sid", sid);
            try
            {
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        lblStudentName.Text = dr["std_firstname"].ToString();
                        lblGrade.Text = dr["grade_desc"].ToString();
                        string picPath = dr["std_picture"].ToString();
                        imgStudent.ImageUrl = !string.IsNullOrEmpty(picPath) ? (picPath.StartsWith("http") ? picPath : "~/" + picPath) : "https://img.icons8.com/bubbles/200/student-male.png";
                    }
                }
            }
            catch { }
            finally { DL.Conn_OASIS.Close(); }
        }
    }

    private void GetDynamicTasks()
    {
        string query = "SELECT DISTINCT Main_task, task_name, task_desc, task_image FROM platform_teacher_tasks WHERE task_flag = 1";
        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            try
            {
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                rptTasks.DataSource = dt;
                rptTasks.DataBind();
            }
            catch { }
        }
    }

    // UPDATED: Using the provided JOIN logic for Registered Courses
    private void GetRegisteredCourses()
    {
        string sid = Session["userID"].ToString();
        // Added M.Online_Link and B.booking_id to the SELECT
        string query = @"SELECT B.booking_id, E.emp_name, T.topic_desc, M.Mat_no, S.Mat_name, M.Online_Link
                    FROM Oasis.dbo.platform_Session_bookings B
                    INNER JOIN platform_MainSession M ON M.package_id = B.avail_id
                    INNER JOIN Employee E ON E.emp_no = M.emp_no
                    INNER JOIN Platform_topics T ON T.topic_ser = M.topic_no
                    INNER JOIN platform_Subject S ON S.Mat_no = M.Mat_no
                    WHERE B.std_id = @sid AND B.booking_status = 1";

        using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@sid", sid);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptRegisteredCourses.DataSource = dt;
            rptRegisteredCourses.DataBind();
        }
    }

    // UPDATED: Using the provided multiple-table JOIN logic for Calendar
   

    protected string GetButtonClass(int i)
    {
        string[] classes = { "btn-glow bg-p", "btn-glow bg-s", "btn-glow bg-w" };
        return classes[i % 3];
    }

    protected string GetIconColor(int i)
    {
        string[] colors = { "#4f46e5", "#10b981", "#ec4899" };
        return colors[i % 3];
    }

    protected string GetIcon(string n)
    {
        n = n.ToLower();
        if (n.Contains("homework")) return "fas fa-file-signature";
        if (n.Contains("lang") || n.Contains("math")) return n.Contains("math") ? "fas fa-calculator" : "fas fa-language";
        return "fas fa-rocket";
    }
}
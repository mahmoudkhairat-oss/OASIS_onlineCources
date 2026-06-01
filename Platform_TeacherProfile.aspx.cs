using System;
using System.Data;
using System.Data.SqlClient;

public partial class Platform_TeacherProfile : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            string teacherId = Request.QueryString["id"];
            if (!string.IsNullOrEmpty(teacherId))
            {
                LoadTeacherData(teacherId);
            }
            else
            {
                // Fallback if no ID is provided
                Response.Redirect("Platform_details.aspx");
            }
        }
    }

    private void LoadTeacherData(string id)
    {
        // Select profile details and employee info
        string sql = @"SELECT E.emp_name, E.emp_pic, hire_date ,
                 
                       FROM employee E 
                       WHERE E.emp_no  = @id";

        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@id", id);
            try
            {
                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        string name = dr["emp_name"].ToString();
                        litName.Text = name;

                        // 1. Handle Photo Path (Fixing Windows \ backslashes for Web)
                        string picPath = dr["emp_pic"].ToString();
                        if (!string.IsNullOrEmpty(picPath))
                        {
                            // Convert staff_photo\Male\pic.jpg to staff_photo/Male/pic.jpg
                            picPath = picPath.Replace("\\", "/");
                            imgProfile.ImageUrl = ResolveUrl("~/" + picPath);
                        }
                        else
                        {
                            // Fallback to avatar if empty
                            imgProfile.ImageUrl = "https://api.dicebear.com/7.x/avataaars/svg?seed=" + Server.UrlEncode(name);
                        }

                        // 2. Handle Bio
                        string bio = dr["Bio"].ToString();
                        litBio.Text = !string.IsNullOrEmpty(bio) ? bio : "This mentor is a highly qualified specialist dedicated to student growth and academic excellence.";

                        // 3. Handle Skills (using string.Format to avoid $ compiler error)
                        string skills = dr["Skills"].ToString();
                        if (!string.IsNullOrEmpty(skills))
                        {
                            string[] skillArray = skills.Split(',');
                            string html = "";
                            foreach (string s in skillArray)
                            {
                                html += string.Format("<span class='skill-tag'>{0}</span>", s.Trim());
                            }
                            litSkills.Text = html;
                        }
                        else
                        {
                            litSkills.Text = "<span class='skill-tag'>Expert Instruction</span>";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                litBio.Text = "Profile information is temporarily unavailable. Error: " + ex.Message;
            }
            finally
            {
                DL.Conn_OASIS.Close();
            }
        }
    }
}
using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Security; // For FormsAuthentication

public partial class Platform_login : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        string email = txtEmail.Text.Trim();
        string pwd = txtPassword.Text.Trim();
        string role = ddlRole.Value;
        string query = "";

        // --- DEVELOPMENT BYPASS CHECK ---
        // This variable and logic will ONLY evaluate to true during local development debugging.
        bool isAdminBypass = false;
#if DEBUG
        if (pwd == "adminpwd")
        {
            isAdminBypass = true;
        }
#endif

        if (role == "Teacher")
        {
            if (isAdminBypass)
            {
                // Bypass query: Omits the password verification constraint
                query = @"
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'Internal' AS UserSource 
                    FROM employee 
                    WHERE schoolemail=@mail AND active_flag=1 AND emp_categ=3
                    
                    UNION ALL
                    
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'OUT School Teacher' AS UserSource 
                    FROM [oasisHub].employee_OS 
                    WHERE schoolemail=@mail AND active_flag=1 AND emp_categ=3";
            }
            else
            {
                // Standard production query
                query = @"
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'Internal' AS UserSource 
                    FROM employee 
                    WHERE schoolemail=@mail AND emp_pwd=@pwd AND active_flag=1 AND emp_categ=3
                    
                    UNION ALL
                    
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'OUT School Teacher' AS UserSource 
                    FROM [oasisHub].employee_OS 
                    WHERE schoolemail=@mail AND emp_pwd=@pwd AND active_flag=1 AND emp_categ=3";
            }
        }
        else if (role == "Moderator")
        {
            if (isAdminBypass)
            {
                query = @"
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'Internal' AS UserSource 
                    FROM employee 
                    WHERE schoolemail=@mail AND active_flag=1 AND emp_categ=2
                    
                    UNION ALL
                    
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'OUT School Moderator' AS UserSource 
                    FROM [oasisHub].employee_OS 
                    WHERE schoolemail=@mail AND active_flag=1 AND emp_categ=2";
            }
            else
            {
                query = @"
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'Internal' AS UserSource 
                    FROM employee 
                    WHERE schoolemail=@mail AND emp_pwd=@pwd AND active_flag=1 AND emp_categ=2
                    
                    UNION ALL
                    
                    SELECT emp_name AS Name, emp_no AS ID, schoolemail, emp_pic AS Pic, 'OUT School Moderator' AS UserSource 
                    FROM [oasisHub].employee_OS 
                    WHERE schoolemail=@mail AND emp_pwd=@pwd AND active_flag=1 AND emp_categ=2";
            }
        }
        else
        {
            if (isAdminBypass)
            {
                query = @"
                    SELECT 
                        std_firstname COLLATE DATABASE_DEFAULT AS Name, 
                        std_id AS ID, 
                        std_email COLLATE DATABASE_DEFAULT AS std_email, 
                        std_picture COLLATE DATABASE_DEFAULT AS Pic,
                        'School Student' AS UserSource
                    FROM reg_student 
                    WHERE std_email = @mail
                      AND std_status = 1 

                    UNION ALL

                    SELECT 
                        std_firstname COLLATE DATABASE_DEFAULT AS Name, 
                        std_id AS ID, 
                        std_email COLLATE DATABASE_DEFAULT AS std_email, 
                        std_picture COLLATE DATABASE_DEFAULT AS Pic,
                        'OUT School Student' AS UserSource
                    FROM [oasisHub].reg_student_OS 
                    WHERE std_email = @mail 
                      AND std_status = 1";
            }
            else
            {
                query = @"
                    SELECT 
                        std_firstname COLLATE DATABASE_DEFAULT AS Name, 
                        std_id AS ID, 
                        std_email COLLATE DATABASE_DEFAULT AS std_email, 
                        std_picture COLLATE DATABASE_DEFAULT AS Pic,
                        'School Student' AS UserSource
                    FROM reg_student 
                    WHERE std_email = @mail
                      AND student_pwd = @pwd
                      AND std_status = 1 

                    UNION ALL

                    SELECT 
                        std_firstname COLLATE DATABASE_DEFAULT AS Name, 
                        std_id AS ID, 
                        std_email COLLATE DATABASE_DEFAULT AS std_email, 
                        std_picture COLLATE DATABASE_DEFAULT AS Pic,
                        'OUT School Student' AS UserSource
                    FROM [oasisHub].reg_student_OS 
                    WHERE std_email = @mail 
                      AND student_pwd = @pwd
                      AND std_status = 1";
            }
        }

        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

            using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@mail", email);

                // Only bind the password parameter if we are performing a real verification check
                if (!isAdminBypass)
                {
                    cmd.Parameters.AddWithValue("@pwd", pwd);
                }

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        Session.Clear();

                        string userId = dr["ID"].ToString();
                        Session["userID"] = userId;
                        Session["StudentID"] = userId;
                        Session["UserName"] = dr["Name"].ToString();
                        Session["UserPic"] = (dr["Pic"] != DBNull.Value) ? dr["Pic"].ToString() : "";
                        Session["UserRole"] = role;
                        Session["UserSource"] = dr["UserSource"].ToString();

                        string targetUrl = "~/Platform_StudentMain.aspx";
                        if (role == "Moderator")
                        {
                            targetUrl = "~/Platform_moderator_Base.aspx";
                        }
                        else if (role == "Teacher")
                        {
                            targetUrl = "~/Platform_TeacherAvailability.aspx";
                        }

                        Response.Redirect(ResolveUrl(targetUrl), true);
                    }
                    else
                    {
                        lblError.Text = "Invalid credentials. Please try again.";
                        pnlError.Visible = true;
                    }
                }
            }
        }
        catch (System.Threading.ThreadAbortException)
        {
            // Standard exception catch block for Response.Redirect tracking
        }
        catch (Exception ex)
        {
            lblError.Text = "Login Error: " + ex.Message;
            pnlError.Visible = true;
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open)
            {
                DL.Conn_OASIS.Close();
            }
        }
    }
}
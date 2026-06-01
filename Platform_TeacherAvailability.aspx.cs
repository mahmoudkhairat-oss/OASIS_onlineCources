using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using System.Collections.Generic;

public partial class Platform_TeacherAvailability : System.Web.UI.Page
{
    // Ensure dataLayer contains a valid openable connection reference
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        // Unified Session validation check
        if (Session["userID"] == null)
        {
            Response.Redirect("Platform_login.aspx");
            return;
        }

        if (!IsPostBack)
        {
            if (Session["UserName"] != null) litTeacherName.Text = Session["UserName"].ToString();
            if (Session["UserPic"] != null) imgTeacher.ImageUrl = Session["UserPic"].ToString();

            LoadGrades();
            LoadTasks();
            BindRepeater(1);
            LoadAvailability();
        }
    }

    private void LoadTasks()
    {
        DataTable dt = new DataTable();
        string sql = "SELECT topic_ser, topic_desc FROM Platform_topics WHERE topic_status = 1 ORDER BY topic_desc ASC";
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS)) adp.Fill(dt);

        rblTasks.DataSource = dt;
        rblTasks.DataTextField = "topic_desc";
        rblTasks.DataValueField = "topic_ser";
        rblTasks.DataBind();
    }

    private void LoadGrades()
    {
        DataTable dt = new DataTable();
        string sql = "SELECT grade_id, grade_descEn AS DisplayName FROM reg_grades WHERE grade_id BETWEEN 1 AND 15";
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS)) adp.Fill(dt);

        rblGrades.DataSource = dt;
        rblGrades.DataTextField = "DisplayName";
        rblGrades.DataValueField = "grade_id";
        rblGrades.DataBind();
    }

    protected void rblSelection_Changed(object sender, EventArgs e)
    {
        if (rblTasks.SelectedIndex != -1 && rblGrades.SelectedIndex != -1)
            LoadTopicsFiltered(rblTasks.SelectedValue, rblGrades.SelectedValue);
    }

    private void LoadTopicsFiltered(string modeId, string gradeId)
    {
        int gid;
        if (!int.TryParse(gradeId, out gid)) return;

        string level = (gid <= 8) ? "Primary" : (gid <= 12) ? "College" : (gid == 13) ? "C5" : "Diploma";

        DataTable dt = new DataTable();
        string sql = "SELECT Mat_no, Mat_name FROM platform_Subject WHERE Mat_status = 1 AND topics_no = @mode AND Mat_level LIKE @lvl ORDER BY Mat_name ASC";

        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@mode", modeId);
            adp.SelectCommand.Parameters.AddWithValue("@lvl", level + "%");
            adp.Fill(dt);
        }

        rblTopics.DataSource = dt;
        rblTopics.DataTextField = "Mat_name";
        rblTopics.DataValueField = "Mat_no";
        rblTopics.DataBind();
    }

    protected void rblPackage_SelectedIndexChanged(object sender, EventArgs e)
    {
        BindRepeater(int.Parse(rblPackage.SelectedValue));
    }

    protected void rblType_SelectedIndexChanged(object sender, EventArgs e)
    {
        pnlGroupSet.Visible = (rblType.SelectedValue == "Group");
    }

    private void BindRepeater(int count)
    {
        List<int> items = new List<int>();
        for (int i = 0; i < count; i++) items.Add(i);
        rptSessions.DataSource = items;
        rptSessions.DataBind();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        // FIX: Removed ambiguous Session["EmpNo"] condition which was causing silent failure exits
        if (Session["userID"] == null)
        {
            SetStatus("🚫 Session expired. Please log in again.", "#fee2e2", "#b91c1c");
            return;
        }

        if (rblTasks.SelectedIndex == -1 || rblGrades.SelectedIndex == -1 || rblTopics.SelectedIndex == -1)
        {
            SetStatus("🚫 Please verify all Mode, Grade, and Topic selection steps.", "#fee2e2", "#b91c1c");
            return;
        }

        if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
        SqlTransaction trans = DL.Conn_OASIS.BeginTransaction();

        try
        {
            // 1. Insert Master Session Data Entry
            string sqlMain = @"INSERT INTO oasisHub.platform_MainSession 
                (topic_no, grade_id, Mat_no, emp_no, creation_date, package_status, package_published, 
                 Package_price_LE, Package_price_dollar, Topic_details, min_students, max_students, 
                 loc_id, session_type, task_status, Online_Link,student_scope) 
                VALUES 
                (@tno, @gid, @mno, @emp, GETDATE(), 1, 'Pending', 
                 0, 0, @details, @min, @max, @loc, @type, 1, @link,@student_scope); 
                SELECT SCOPE_IDENTITY();";

            int mainId = 0;
            using (SqlCommand cmd = new SqlCommand(sqlMain, DL.Conn_OASIS, trans))
            {
                cmd.Parameters.AddWithValue("@tno", rblTasks.SelectedValue);
                cmd.Parameters.AddWithValue("@gid", rblGrades.SelectedValue);
                cmd.Parameters.AddWithValue("@mno", rblTopics.SelectedValue);
                cmd.Parameters.AddWithValue("@emp", Session["userID"]);
                cmd.Parameters.AddWithValue("@details", txtTopicDesc.Text.Trim());
                cmd.Parameters.AddWithValue("@min", string.IsNullOrWhiteSpace(txtMin.Text) ? "1" : txtMin.Text.Trim());
                cmd.Parameters.AddWithValue("@max", string.IsNullOrWhiteSpace(txtMax.Text) ? "10" : txtMax.Text.Trim());
                cmd.Parameters.AddWithValue("@loc", rblLocation.SelectedValue);
                cmd.Parameters.AddWithValue("@type", rblType.SelectedValue);
                cmd.Parameters.AddWithValue("@student_scope", rblStudents.SelectedItem.ToString());
                cmd.Parameters.AddWithValue("@link", txtOnlineLink.Text.Trim());

                mainId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            int validSlotsCount = 0;

            // 2. Map & Loop Inner Structural Time Slots
            foreach (RepeaterItem item in rptSessions.Items)
            {
                TextBox txtDate = (TextBox)item.FindControl("txtDate");
                DropDownList ddlTime = (DropDownList)item.FindControl("ddlTime");

                if (txtDate != null && !string.IsNullOrWhiteSpace(txtDate.Text))
                {
                    DateTime processedDate;
                    TimeSpan startTime;

                    // Defensively parse incoming date/time formats prior to structural SQL streaming execution
                    if (DateTime.TryParse(txtDate.Text, out processedDate) && TimeSpan.TryParse(ddlTime.SelectedValue, out startTime))
                    {
                        string sqlDet = @"INSERT INTO platform_DetailedSession 
                            (Package_no, avail_date, start_time, end_time) 
                            VALUES (@pkg, @date, @start, @end)";

                        using (SqlCommand cmd = new SqlCommand(sqlDet, DL.Conn_OASIS, trans))
                        {
                            cmd.Parameters.AddWithValue("@pkg", mainId);
                            cmd.Parameters.AddWithValue("@date", processedDate);
                            cmd.Parameters.AddWithValue("@start", startTime);
                            cmd.Parameters.AddWithValue("@end", startTime.Add(new TimeSpan(1, 0, 0))); // Default window: +1 hour

                            cmd.ExecuteNonQuery();
                            validSlotsCount++;
                        }
                    }
                }
            }

            // If a multi-slot package is requested but no dates were selected, alert the user instead of saving an empty schedule
            if (validSlotsCount == 0)
            {
                trans.Rollback();
                SetStatus("⚠️ Transaction stopped. Provide at least one valid date allocation slot entry.", "#fef9c3", "#a16207");
                return;
            }

            trans.Commit();
            SetStatus("✅ Schedule and package batch saved successfully!", "#dcfce7", "#15803d");

            // Clear inputs for next entry sequence
            txtTopicDesc.Text = "";
            txtOnlineLink.Text = "";

            LoadAvailability();
        }
        catch (Exception ex)
        {
            if (trans != null) trans.Rollback();
            SetStatus("❌ Database Error Exception: " + ex.Message, "#fee2e2", "#b91c1c");
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open) DL.Conn_OASIS.Close();
        }
    }

    private void SetStatus(string msg, string bg, string hex)
    {
        pnlStatus.Visible = true;
        pnlStatus.Style["background-color"] = bg;
        lblStatus.Text = msg;
        lblStatus.ForeColor = System.Drawing.ColorTranslator.FromHtml(hex);
    }

    private void LoadAvailability()
    {
        if (Session["userID"] == null) return;

        string sql = @"SELECT p.*, s.Mat_name, t.topic_desc, E.emp_name,student_scope,
                    (SELECT COUNT(*) 
                     FROM [Oasis].[dbo].[platform_Session_bookings] B 
                     WHERE B.avail_id = p.package_id 
                     AND B.booking_status = 1) AS ParticipantCount
                    FROM oasisHub.platform_MainSession p 
                    JOIN platform_Subject s ON p.Mat_no = s.Mat_no 
                    JOIN Platform_topics t ON p.topic_no = t.topic_ser 
                    JOIN Employee E ON E.emp_no = P.emp_no
                    WHERE p.emp_no = @emp 
                    ORDER BY p.package_id DESC";

        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@emp", Session["userID"]);
            adp.Fill(dt);

            rptPackages.DataSource = dt;
            rptPackages.DataBind();
        }
    }

    protected void rptPackages_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
        {
            DataRowView row = (DataRowView)e.Item.DataItem;
            string packageId = row["package_id"].ToString();

            GridView gv = (GridView)e.Item.FindControl("gvPackageSlots");

            if (gv != null)
            {
                DataTable dtSlots = new DataTable();
                string sql = "SELECT * FROM platform_DetailedSession WHERE Package_no = @pkgID ORDER BY avail_date, start_time";

                using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
                {
                    adp.SelectCommand.Parameters.AddWithValue("@pkgID", packageId);
                    adp.Fill(dtSlots);
                }

                gv.DataSource = dtSlots;
                gv.DataBind();
            }
        }
    }

    protected void gvAvailability_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        GridView gv = (GridView)sender;
        int id = Convert.ToInt32(gv.DataKeys[e.RowIndex].Value);

        using (SqlCommand cmd = new SqlCommand("DELETE FROM platform_DetailedSession WHERE avail_id = @id", DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@id", id);
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
            cmd.ExecuteNonQuery();
            DL.Conn_OASIS.Close();
        }
        LoadAvailability();
    }
}
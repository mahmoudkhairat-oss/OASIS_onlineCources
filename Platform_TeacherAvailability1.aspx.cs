using System;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Data.SqlClient;
using System.Collections.Generic;

public partial class Platform_TeacherAvailability1 : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["EmpNo"] == null) { Response.Redirect("Login.aspx"); return; }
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
        int gid = int.Parse(gradeId);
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

    protected void rblPackage_SelectedIndexChanged(object sender, EventArgs e) { BindRepeater(int.Parse(rblPackage.SelectedValue)); }
    protected void rblType_SelectedIndexChanged(object sender, EventArgs e) { pnlGroupSet.Visible = (rblType.SelectedValue == "Group"); }

    private void BindRepeater(int count)
    {
        List<int> items = new List<int>();
        for (int i = 0; i < count; i++) items.Add(i);
        rptSessions.DataSource = items;
        rptSessions.DataBind();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (Session["EmpNo"] == null) return;
        if (rblGrades.SelectedIndex == -1 || rblTopics.SelectedIndex == -1)
        {
            SetStatus("🚫 Please select Grade and Topic.", "#fee2e2", "#b91c1c");
            return;
        }

        if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
        SqlTransaction trans = DL.Conn_OASIS.BeginTransaction();

        try
        {
            // 1. Insert into platform_MainSession
            string sqlMain = @"INSERT INTO platform_MainSession 
                (topic_no, grade_id, Mat_no, emp_no, creation_date, package_status, package_published, 
                 Package_price_LE, Package_price_dollar, Topic_details, min_students, max_students, 
                 loc_id, session_type, task_status, Online_Link) 
                VALUES 
                (@tno, @gid, @mno, @emp, GETDATE(), 1, 'Pending', 
                 0, 0, @details, @min, @max, @loc, @type, 1, @link); 
                SELECT SCOPE_IDENTITY();";

            int mainId = 0;
            using (SqlCommand cmd = new SqlCommand(sqlMain, DL.Conn_OASIS, trans))
            {
                cmd.Parameters.AddWithValue("@tno", rblTasks.SelectedValue);
                cmd.Parameters.AddWithValue("@gid", rblGrades.SelectedValue);
                cmd.Parameters.AddWithValue("@mno", rblTopics.SelectedValue);
                cmd.Parameters.AddWithValue("@emp", Session["EmpNo"]);
                cmd.Parameters.AddWithValue("@details", txtTopicDesc.Text.Trim());
                cmd.Parameters.AddWithValue("@min", string.IsNullOrEmpty(txtMin.Text) ? "1" : txtMin.Text);
                cmd.Parameters.AddWithValue("@max", string.IsNullOrEmpty(txtMax.Text) ? "10" : txtMax.Text);
                cmd.Parameters.AddWithValue("@loc", rblLocation.SelectedValue);
                cmd.Parameters.AddWithValue("@type", rblType.SelectedValue);
                cmd.Parameters.AddWithValue("@link", txtOnlineLink.Text.Trim());
                mainId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            // 2. Insert into platform_DetailedSession
            foreach (RepeaterItem item in rptSessions.Items)
            {
                TextBox txtDate = (TextBox)item.FindControl("txtDate");
                DropDownList ddlTime = (DropDownList)item.FindControl("ddlTime");

                if (!string.IsNullOrEmpty(txtDate.Text))
                {
                    string sqlDet = @"INSERT INTO platform_DetailedSession 
                        (Package_no, avail_date, start_time, end_time) 
                        VALUES (@pkg, @date, @start, @end)";

                    using (SqlCommand cmd = new SqlCommand(sqlDet, DL.Conn_OASIS, trans))
                    {
                        TimeSpan start = TimeSpan.Parse(ddlTime.SelectedValue);
                        cmd.Parameters.AddWithValue("@pkg", mainId);
                        cmd.Parameters.AddWithValue("@date", DateTime.Parse(txtDate.Text));
                        cmd.Parameters.AddWithValue("@start", start);
                        cmd.Parameters.AddWithValue("@end", start.Add(new TimeSpan(1, 0, 0)));
                        cmd.Parameters.AddWithValue("@emp", Session["EmpNo"]);
                        cmd.ExecuteNonQuery();
                    }
                }
            }

            trans.Commit();
            SetStatus("✅ Schedule saved successfully!", "#dcfce7", "#15803d");
            LoadAvailability();
        }
        catch (Exception ex)
        {
            if (trans != null) trans.Rollback();
            SetStatus("❌ Error: " + ex.Message, "#fee2e2", "#b91c1c");
        }
        finally { DL.Conn_OASIS.Close(); }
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
        string sql = @"SELECT p.*, s.Mat_name, t.topic_desc , emp_name
                       FROM platform_MainSession p 
                       JOIN platform_Subject s ON p.Mat_no = s.Mat_no 
                       JOIN Platform_topics t ON p.topic_no = t.topic_ser 
                       Join Employee E ON E.emp_no = P.emp_no
                       WHERE p.emp_no = @emp ORDER BY p.package_id DESC";
        DataTable dt = new DataTable();
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@emp", Session["EmpNo"]);
            adp.Fill(dt);
        }
        rptPackages.DataSource = dt;
        rptPackages.DataBind();
    }

    protected void rptPackages_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        // Check if the item being bound is a data item (not a header/footer)
        if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
        {
            // 1. Get the current row data
            DataRowView row = (DataRowView)e.Item.DataItem;
            string packageId = row["package_id"].ToString();

            // 2. Find the GridView inside this specific Repeater Item
            GridView gv = (GridView)e.Item.FindControl("gvPackageSlots");

            if (gv != null)
            {
                // 3. Fetch slots specifically for this Package ID
                DataTable dtSlots = new DataTable();
                string sql = "SELECT * FROM platform_DetailedSession WHERE Package_no = @pkgID ORDER BY avail_date, start_time";

                using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
                {
                    adp.SelectCommand.Parameters.AddWithValue("@pkgID", packageId);
                    adp.Fill(dtSlots);
                }

                // 4. Bind the GridView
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
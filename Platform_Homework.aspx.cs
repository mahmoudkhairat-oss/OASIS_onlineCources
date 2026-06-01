using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;

public partial class Platform_Homework : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            if (Request.QueryString["pkg"] != null)
            {
                litPackageID.Text = Request.QueryString["pkg"].ToString();
                BindHistory();
            }
            else
            {
                Response.Write("<script>alert('Error: Package ID missing'); window.close();</script>");
            }
        }
    }

    private void BindHistory()
    {
        try
        {
            // CRITICAL: Ensure all fields used in Eval are in this SELECT statement
            string sql = "SELECT hw_title, hw_due_date, hw_file_path, hw_instructions FROM Platform_Teacher_Homework WHERE package_id = @pkg ORDER BY created_at DESC";

            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@pkg", litPackageID.Text);

                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

                SqlDataAdapter adp = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                adp.Fill(dt);

                gvHistory.DataSource = dt;
                gvHistory.DataBind();

                DL.Conn_OASIS.Close();
            }
        }
        catch (Exception ex) { /* Log Error */ }
    }

    protected void btnSubmit_Click(object sender, EventArgs e)
    {
        try
        {
            string fileName = "";
            if (string.IsNullOrEmpty(txtTitle.Text) || string.IsNullOrEmpty(txtDueDate.Text))
            {
                ShowStatus("Title and Due Date are required.", false);
                return;
            }

            if (fuAttachment.HasFile)
            {
                string folderPath = Server.MapPath("~/Uploads/Homework/");
                if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);
                fileName = Guid.NewGuid().ToString().Substring(0, 5) + "_" + Path.GetFileName(fuAttachment.FileName);
                fuAttachment.SaveAs(Path.Combine(folderPath, fileName));
            }

            string sql = @"INSERT INTO Platform_Teacher_Homework (package_id, hw_title, hw_due_date, hw_file_path, hw_instructions, created_at) 
                           VALUES (@pkg, @title, @due, @file, @notes, GETDATE())";

            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@pkg", litPackageID.Text);
                cmd.Parameters.AddWithValue("@title", txtTitle.Text.Trim());
                cmd.Parameters.AddWithValue("@due", DateTime.Parse(txtDueDate.Text));
                cmd.Parameters.AddWithValue("@file", fileName == "" ? (object)DBNull.Value : "Uploads/Homework/" + fileName);
                cmd.Parameters.AddWithValue("@notes", txtNotes.Text.Trim());

                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                cmd.ExecuteNonQuery();
                DL.Conn_OASIS.Close();
            }

            BindHistory();
            ShowStatus("Published successfully!", true);
            ClearForm();
        }
        catch (Exception ex) { ShowStatus("Error: " + ex.Message, false); }
    }

    private void ShowStatus(string message, bool isSuccess)
    {
        pnlStatus.Visible = true;
        lblStatus.Text = message;
        divStatus.Style["background"] = isSuccess ? "#dcfce7" : "#fee2e2";
        divStatus.Style["color"] = isSuccess ? "#15803d" : "#991b1b";
    }

    private void ClearForm()
    {
        txtTitle.Text = txtDueDate.Text = txtNotes.Text = "";
    }
}
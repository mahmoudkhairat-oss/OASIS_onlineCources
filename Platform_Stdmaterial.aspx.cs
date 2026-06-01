using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Platform_Stdmaterial : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // Fallback for older .NET: avoid Null Coalescing (??)
            string pkgID = "20";
            if (Request.QueryString["pkg"] != null)
            {
                pkgID = Request.QueryString["pkg"].ToString();
            }

            lblPackageID.Text = pkgID;
            LoadPortalData(pkgID);
        }
    }

    private void LoadPortalData(string pkgID)
    {
        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

            // 1. Bind Materials
            SqlCommand cmdMat = new SqlCommand("SELECT material_title, material_path FROM platform_Materials WHERE package_id = @pkg", DL.Conn_OASIS);
            cmdMat.Parameters.AddWithValue("@pkg", pkgID);
            rptMaterials.DataSource = cmdMat.ExecuteReader();
            rptMaterials.DataBind();
            DL.Conn_OASIS.Close();

            // 2. Bind Homework and Dropdown
            DL.Conn_OASIS.Open();
            string sqlHw = "SELECT hw_id, hw_title, hw_file_path FROM Platform_Teacher_Homework WHERE package_id = @pkg";
            SqlDataAdapter adp = new SqlDataAdapter(sqlHw, DL.Conn_OASIS);
            adp.SelectCommand.Parameters.AddWithValue("@pkg", pkgID);
            DataTable dt = new DataTable();
            adp.Fill(dt);

            rptHomework.DataSource = dt;
            rptHomework.DataBind();

            ddlAssignments.DataSource = dt;
            ddlAssignments.DataTextField = "hw_title";
            ddlAssignments.DataValueField = "hw_id";
            ddlAssignments.DataBind();
            ddlAssignments.Items.Insert(0, new ListItem("-- Select Assignment --", "0"));

            DL.Conn_OASIS.Close();
        }
        catch (Exception ex) { lblUploadStatus.Text = "Error: " + ex.Message; }
    }

    protected void btnUploadSubmit_Click(object sender, EventArgs e)
    {
        if (fuSubmission.HasFile && ddlAssignments.SelectedValue != "0")
        {
            try
            {
                string hwID = ddlAssignments.SelectedValue;

                // Traditional Session handling for compatibility
                string studentID = "Guest";
                if (Session["StudentID"] != null)
                {
                    studentID = Session["StudentID"].ToString();
                }

                string folderPath = Server.MapPath("~/Uploads/Submissions/");
                if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

                string fileName = "SUB_" + hwID + "_" + studentID + "_" + Path.GetFileName(fuSubmission.FileName);
                string dbPath = "Uploads/Submissions/" + fileName;
                fuSubmission.SaveAs(Path.Combine(folderPath, fileName));

                // Database Entry
                string sql = "INSERT INTO Platform_Student_Submissions (hw_id, student_id, submission_path, submit_date) VALUES (@hw, @std, @path, GETDATE())";
                using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
                {
                    cmd.Parameters.AddWithValue("@hw", hwID);
                    cmd.Parameters.AddWithValue("@std", studentID);
                    cmd.Parameters.AddWithValue("@path", dbPath);

                    if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
                    cmd.ExecuteNonQuery();
                    DL.Conn_OASIS.Close();
                }

                lblUploadStatus.Text = "Successfully Submitted!";
                lblUploadStatus.ForeColor = System.Drawing.Color.Green;
            }
            catch (Exception ex)
            {
                lblUploadStatus.Text = "System Error: " + ex.Message;
                lblUploadStatus.ForeColor = System.Drawing.Color.Red;
            }
        }
    }
}
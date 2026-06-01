using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI.WebControls;

public partial class Platform_material : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["EmpNo"] == null) Response.Redirect("Login.aspx");

        if (!IsPostBack)
        {
            string pkgID = Request.QueryString["pkg"];
            if (!string.IsNullOrEmpty(pkgID))
            {
                litPkgID.Text = pkgID;
                LoadMaterials(pkgID);
            }
        }
    }

    private void LoadMaterials(string pkgID)
    {
        DataTable dt = new DataTable();
        // Assuming you have a table: platform_Materials (material_id, package_id, material_title, material_type, material_path, upload_date)
        string sql = "SELECT * FROM platform_Materials WHERE package_id = @id ORDER BY upload_date DESC";
        using (SqlDataAdapter adp = new SqlDataAdapter(sql, DL.Conn_OASIS))
        {
            adp.SelectCommand.Parameters.AddWithValue("@id", pkgID);
            adp.Fill(dt);
            rptMaterials.DataSource = dt;
            rptMaterials.DataBind();
        }
    }

    protected void btnUpload_Click(object sender, EventArgs e)
    {
        string pkgID = Request.QueryString["pkg"];
        string type = ddlType.SelectedValue;
        string path = "";

        if (type == "Video")
        {
            path = txtURL.Text;
        }
        else if (fileUpload.HasFile)
        {
            string fileName = Path.GetFileName(fileUpload.FileName);
            string folderPath = Server.MapPath("~/Uploads/Materials/");
            if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

            path = "Uploads/Materials/" + fileName;
            fileUpload.SaveAs(Path.Combine(folderPath, fileName));
        }

        SaveToDatabase(pkgID, txtTitle.Text, type, path);
        LoadMaterials(pkgID); // Refresh
        txtTitle.Text = ""; txtURL.Text = "";
    }

    private void SaveToDatabase(string pkgID, string title, string type, string path)
    {
        string sql = "INSERT INTO platform_Materials (package_id, material_title, material_type, material_path, upload_date) VALUES (@pkg, @title, @type, @path, GETDATE())";
        using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
        {
            cmd.Parameters.AddWithValue("@pkg", pkgID);
            cmd.Parameters.AddWithValue("@title", title);
            cmd.Parameters.AddWithValue("@type", type);
            cmd.Parameters.AddWithValue("@path", path);
            DL.Conn_OASIS.Open();
            cmd.ExecuteNonQuery();
            DL.Conn_OASIS.Close();
        }
    }

    protected void rptMaterials_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Delete")
        {
            string id = e.CommandArgument.ToString();
            string sql = "DELETE FROM platform_Materials WHERE material_id = @id";
            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                cmd.Parameters.AddWithValue("@id", id);
                DL.Conn_OASIS.Open();
                cmd.ExecuteNonQuery();
                DL.Conn_OASIS.Close();
            }
            LoadMaterials(Request.QueryString["pkg"]);
        }
    }
}
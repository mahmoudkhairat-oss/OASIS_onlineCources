using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class RateSession : System.Web.UI.Page
{
    // Ensure your dataLayer class is accessible
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        // 1. Security Check: Is the student logged in?
        if (Session["StudentID"] == null)
        {
            Response.Redirect("Login.aspx");
            return;
        }

        // 2. Data Check: Did we get a booking ID to rate?
        if (string.IsNullOrEmpty(Request.QueryString["id"]))
        {
            Response.Redirect("Platform_Calendar.aspx");
            return;
        }
    }

    protected void btnSubmit_Click(object sender, EventArgs e)
    {
        // 3. Validation: Ensure all 5 ratings were selected
        if (rblTeacher.SelectedIndex == -1 || rblResources.SelectedIndex == -1 ||
            rblPlatform.SelectedIndex == -1 || rblClarity.SelectedIndex == -1 ||
            rblOverall.SelectedIndex == -1)
        {
            ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('Oops! Please pick an emoji for all 5 questions! 😊');", true);
            return;
        }

        try
        {
            string bookingId = Request.QueryString["id"];
            string stdId = Session["StudentID"].ToString();

            string sql = @"INSERT INTO platform_session_ratings 
                           (booking_id, std_id, q_teacher, q_resources, q_platform, q_clarity, q_overall, student_comment, rating_date) 
                           VALUES (@bid, @sid, @q1, @q2, @q3, @q4, @q5, @msg, GETDATE())";

            using (SqlCommand cmd = new SqlCommand(sql, DL.Conn_OASIS))
            {
                // Use explicit type conversion to prevent SQL format errors
                cmd.Parameters.Add("@bid", SqlDbType.Int).Value = Convert.ToInt32(bookingId);
                cmd.Parameters.Add("@sid", SqlDbType.VarChar).Value = stdId;
                cmd.Parameters.Add("@q1", SqlDbType.Int).Value = Convert.ToInt32(rblTeacher.SelectedValue);
                cmd.Parameters.Add("@q2", SqlDbType.Int).Value = Convert.ToInt32(rblResources.SelectedValue);
                cmd.Parameters.Add("@q3", SqlDbType.Int).Value = Convert.ToInt32(rblPlatform.SelectedValue);
                cmd.Parameters.Add("@q4", SqlDbType.Int).Value = Convert.ToInt32(rblClarity.SelectedValue);
                cmd.Parameters.Add("@q5", SqlDbType.Int).Value = Convert.ToInt32(rblOverall.SelectedValue);
                cmd.Parameters.Add("@msg", SqlDbType.NVarChar).Value = (object)txtComment.Text ?? DBNull.Value;

                if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

                int rowsAffected = cmd.ExecuteNonQuery();

                if (rowsAffected > 0)
                {
                    // Success! Show sweet message and go back to calendar
                    string script = "alert('Successfully Saved! You are a superstar! ⭐')";
                    ClientScript.RegisterStartupScript(this.GetType(), "success", script, true);
                }
            }
        }
        catch (Exception ex)
        {
            // Helpful error handling to find out exactly what went wrong
            string errorMessage = ex.Message.Replace("'", "").Replace("\r", "").Replace("\n", "");
            ClientScript.RegisterStartupScript(this.GetType(), "error", "alert('Save failed: " + errorMessage + "');", true);
        }
        finally
        {
            DL.Conn_OASIS.Close();
        }
    }
}
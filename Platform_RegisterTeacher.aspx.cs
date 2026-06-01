using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.UI.WebControls;
using System.Security.Cryptography;
using System.Text;

public partial class Platform_RegisterTeacher : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            PopulateNationalityDropdown();
        }
    }

    private void PopulateNationalityDropdown()
    {
        string selectNatQuery = "SELECT TOP (200) ser_no, nat_name_en FROM reg_nationality WHERE ser_no NOT IN (0,1000) ORDER BY nat_name_en ASC;";

        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

            using (SqlCommand cmd = new SqlCommand(selectNatQuery, DL.Conn_OASIS))
            {
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    ddlNationality.DataSource = reader;
                    ddlNationality.DataValueField = "ser_no";
                    ddlNationality.DataTextField = "nat_name_en";
                    ddlNationality.DataBind();
                }
            }
            ddlNationality.Items.Insert(0, new ListItem("-- Select Nationality --", ""));
        }
        catch (Exception ex)
        {
            ShowNotification("Error loading nationalities: " + ex.Message, false);
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open) DL.Conn_OASIS.Close();
        }
    }

    private bool IsEmailAlreadyRegistered(string email)
    {
        bool exists = false;
        string query = "SELECT COUNT(1) FROM [Oasis].[oasisHub].[employee_OS] WHERE LOWER(schoolemail) = LOWER(@email)";

        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
            using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
            {
                cmd.Parameters.Add("@email", SqlDbType.NVarChar, 500).Value = email;
                int count = Convert.ToInt32(cmd.ExecuteScalar());
                exists = count > 0;
            }
        }
        catch (Exception ex)
        {
            ShowNotification("Error validating institutional email node: " + ex.Message, false);
            exists = true;
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open) DL.Conn_OASIS.Close();
        }
        return exists;
    }

    private string HashPassword(string password)
    {
        using (SHA256 sha256 = SHA256.Create())
        {
            byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
            StringBuilder builder = new StringBuilder();
            for (int i = 0; i < bytes.Length; i++)
            {
                builder.Append(bytes[i].ToString("x2"));
            }
            return builder.ToString();
        }
    }

    private string SafeTruncate(string value, int maxLength)
    {
        if (string.IsNullOrEmpty(value)) return value;
        return value.Length <= maxLength ? value : value.Substring(0, maxLength);
    }

    protected void btnRegister_Click(object sender, EventArgs e)
    {
        // 1. Structural Validation
        if (string.IsNullOrEmpty(ddlNationality.SelectedValue))
        {
            ShowNotification("Please fill out complete profile dropdown parameter nodes.", false);
            return;
        }

        DateTime parsedBirthDate;
        if (!DateTime.TryParse(txtBirthDate.Text, out parsedBirthDate))
        {
            ShowNotification("Invalid birth date format structure.", false);
            return;
        }

        // 2. Email Verification & Security Constraints
        string emailInput = SafeTruncate(txtEmail.Text.Trim().ToLower(), 500);
        string emailPattern = @"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$";

        if (!Regex.IsMatch(emailInput, emailPattern))
        {
            ShowNotification("Invalid email format mapping. Please enter a valid address.", false);
            return;
        }

        if (IsEmailAlreadyRegistered(emailInput))
        {
            ShowNotification("This institutional email is already assigned to an existing staff profile.", false);
            return;
        }

        // 3. Password Complexity Checks
        string absoluteInputPwd = txtPassword.Text;
        bool passesComplexityCheck =
            absoluteInputPwd.Length >= 8 &&
            Regex.IsMatch(absoluteInputPwd, @"[A-Z]") &&
            Regex.IsMatch(absoluteInputPwd, @"[a-z]") &&
            Regex.IsMatch(absoluteInputPwd, @"[0-9]") &&
            Regex.IsMatch(absoluteInputPwd, @"[^A-Za-z0-9]");

        if (!passesComplexityCheck)
        {
            ShowNotification("Password compliance violation! Must contain 8+ characters, mixed case, numbers, and symbols.", false);
            return;
        }

        string hashedPassword = HashPassword(absoluteInputPwd);

        // 4. Input Truncation Sanity Mappings
        string fName = SafeTruncate(txtFirstName.Text.Trim(), 255);
        string mName = SafeTruncate(txtMiddleName.Text.Trim(), 255);
        string lName = SafeTruncate(txtLastName.Text.Trim(), 255);

        // FIXED: Swapped out interpolation for legacy string.Format()
        string rawFullNameEN = string.Format("{0} {1} {2}", fName, mName, lName);
        string fullNameEN = SafeTruncate(rawFullNameEN.Replace("  ", " "), 255);
 

        // --- ATOMIC TRANSACTION ARCHITECTURE ---
        if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
        SqlTransaction transaction = DL.Conn_OASIS.BeginTransaction();

        try
        {
            // Step 1: Compute Next Available Primary Key Pointer Index (emp_no)
            int nextEmpNo = 1001;
            string maxEmpQuery = "SELECT MAX(emp_no) FROM [Oasis].[oasisHub].[employee_OS]";
            using (SqlCommand cmdMax = new SqlCommand(maxEmpQuery, DL.Conn_OASIS, transaction))
            {
                object maxResult = cmdMax.ExecuteScalar();
                if (maxResult != DBNull.Value && maxResult != null)
                {
                    nextEmpNo = Convert.ToInt32(maxResult) + 1;
                }
            }

            // Step 2: Compute School Year Dynamic String
            // FIXED: Swapped out interpolation for legacy string.Format()
            int currentYear = DateTime.Now.Year;
            string dynamicSchoolYear = DateTime.Now.Month >= 8
                ? string.Format("{0}/{1}", currentYear, currentYear + 1)
                : string.Format("{0}/{1}", currentYear - 1, currentYear);

            // Step 3: Persistence Core Script Routing
            string insertTeacherQuery = @"
                INSERT INTO [Oasis].[oasisHub].[employee_OS] 
                ([emp_no], [joined_schoolyear], [firstName], [middlename], [lastname], [emp_name], 
                 [emp_sex], [active_flag], [emp_uname], [emp_pwd], [emp_categ], [emp_nationality], [schoolemail], [entryDate]) 
                VALUES 
                (@emp_no, @joined_schoolyear, @firstName, @middlename, @lastname, @emp_name, 
                 @emp_sex, @active_flag, @emp_uname, @emp_pwd, @emp_categ, @emp_nationality, @schoolemail, @entryDate);";

            using (SqlCommand cmd = new SqlCommand(insertTeacherQuery, DL.Conn_OASIS, transaction))
            {
                cmd.Parameters.Add("@emp_no", SqlDbType.Int).Value = nextEmpNo;
                cmd.Parameters.Add("@joined_schoolyear", SqlDbType.VarChar, 255).Value = dynamicSchoolYear;
                cmd.Parameters.Add("@firstName", SqlDbType.NVarChar, 255).Value = fName;
                cmd.Parameters.Add("@middlename", SqlDbType.NVarChar, 255).Value = mName;
                cmd.Parameters.Add("@lastname", SqlDbType.NVarChar, 255).Value = lName;
                cmd.Parameters.Add("@emp_name", SqlDbType.NVarChar, 255).Value = fullNameEN;

                cmd.Parameters.Add("@emp_sex", SqlDbType.Int).Value = Convert.ToInt32(ddlGender.SelectedValue);
                cmd.Parameters.Add("@active_flag", SqlDbType.Int).Value = 5;   // Susbendetill moderator approve him
                cmd.Parameters.Add("@emp_uname", SqlDbType.NVarChar, 255).Value = emailInput;
                cmd.Parameters.Add("@emp_pwd", SqlDbType.NVarChar, 255).Value = hashedPassword;
                cmd.Parameters.Add("@emp_categ", SqlDbType.Int).Value = 3;
                cmd.Parameters.Add("@emp_nationality", SqlDbType.Int).Value = Convert.ToInt32(ddlNationality.SelectedValue);
                cmd.Parameters.Add("@schoolemail", SqlDbType.NVarChar, 500).Value = emailInput;
                cmd.Parameters.Add("@entryDate", SqlDbType.Date).Value = DateTime.Today;

                cmd.ExecuteNonQuery();
            }

            transaction.Commit();

            // FIXED: Swapped out interpolation for standard string concatenation
            ShowNotification("Staff Profile Verified Successfully! Assigned ID: Row Identifier Node [" + nextEmpNo + "].", true);
            ClearFormFields();
        }
        catch (Exception ex)
        {
            transaction.Rollback();
            ShowNotification("Operational fault flagged: " + ex.Message, false);
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open) DL.Conn_OASIS.Close();
        }
    }

    private void ShowNotification(string message, bool isSuccess)
    {
        pnlMessage.Visible = true;
        pnlMessage.CssClass = isSuccess ? "msg-toast msg-success" : "msg-toast msg-error";
        pnlMessage.Style["display"] = "flex";
        lblMessage.Text = message;
    }

    private void ClearFormFields()
    {
        txtFirstName.Text = string.Empty;
        txtMiddleName.Text = string.Empty;
        txtLastName.Text = string.Empty;
    
        txtBirthDate.Text = string.Empty;
        txtEmail.Text = string.Empty;
        txtPassword.Text = string.Empty;
        ddlGender.SelectedIndex = 0;
        if (ddlNationality.Items.Count > 0) ddlNationality.SelectedIndex = 0;
    }
}
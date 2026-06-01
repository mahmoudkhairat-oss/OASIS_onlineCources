using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.UI.WebControls;
using System.Security.Cryptography;
using System.Text;

public partial class Platform_RegisterStudent : System.Web.UI.Page
{
    dataLayer DL = new dataLayer();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            PopulateGradesDropdown();
            PopulateNationalityDropdown();
        }
    }

    private void PopulateGradesDropdown()
    {
        string selectGradesQuery = @"
            SELECT grade_id, grade_descen + ' (' + grade_desc + ')' AS GradeDisplay 
            FROM reg_grades 
            WHERE grade_id BETWEEN 1 AND 15 
            ORDER BY grade_id ASC;";

        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();

            using (SqlCommand cmd = new SqlCommand(selectGradesQuery, DL.Conn_OASIS))
            {
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    ddlGrades.DataSource = reader;
                    ddlGrades.DataValueField = "grade_id";
                    ddlGrades.DataTextField = "GradeDisplay";
                    ddlGrades.DataBind();
                }
            }
            ddlGrades.Items.Insert(0, new ListItem("-- Select Current Grade --", ""));
        }
        catch (Exception ex)
        {
            ShowNotification("Error loading academic grades: " + ex.Message, false);
        }
        finally
        {
            if (DL.Conn_OASIS.State == ConnectionState.Open) DL.Conn_OASIS.Close();
        }
    }

    private void PopulateNationalityDropdown()
    {
        string selectNatQuery = "SELECT TOP (200) ser_no, nat_name_en FROM reg_nationality where ser_no not in (0,1000) ORDER BY nat_name_en ASC;";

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

    // --- ENHANCED: Strict Email Verification ---
    private bool IsEmailAlreadyRegistered(string email)
    {
        bool exists = false;
        // LOWER() ensures that 'John@Doe.com' matches 'john@doe.com'
        string query = "SELECT COUNT(1) FROM [Oasis].[oasisHub].[reg_student_OS] WHERE LOWER(std_email) = LOWER(@email)";

        try
        {
            if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
            using (SqlCommand cmd = new SqlCommand(query, DL.Conn_OASIS))
            {
                cmd.Parameters.Add("@email", SqlDbType.NVarChar, 150).Value = email;
                int count = Convert.ToInt32(cmd.ExecuteScalar());
                exists = count > 0;
            }
        }
        catch (Exception ex)
        {
            ShowNotification("Error validating email: " + ex.Message, false);
            exists = true; // Block registration if validation fails to prevent accidental duplicates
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
            return builder.ToString(); // Always returns exactly 64 characters
        }
    }

    // Utility method to safely truncate strings before they hit the database
    private string SafeTruncate(string value, int maxLength)
    {
        if (string.IsNullOrEmpty(value)) return value;
        return value.Length <= maxLength ? value : value.Substring(0, maxLength);
    }

    protected void btnRegister_Click(object sender, EventArgs e)
    {
        // 1. Structural Dropdown Completeness Validation
        if (string.IsNullOrEmpty(ddlGrades.SelectedValue) || string.IsNullOrEmpty(ddlNationality.SelectedValue))
        {
            ShowNotification("Please fill out complete profile dropdown parameter nodes.", false);
            return;
        }

        // 2. Safe Date Parsing
        DateTime parsedBirthDate;
        if (!DateTime.TryParse(txtBirthDate.Text, out parsedBirthDate))
        {
            ShowNotification("Invalid birth date format.", false);
            return;
        }

        // 3. Email Verification & Strict Formatting
        // Trim spaces and convert to lowercase to guarantee unique matching
        string emailInput = SafeTruncate(txtEmail.Text.Trim().ToLower(), 150);
        string emailPattern = @"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$";

        if (!Regex.IsMatch(emailInput, emailPattern))
        {
            ShowNotification("Invalid email format. Please enter a valid email address.", false);
            return;
        }

        if (IsEmailAlreadyRegistered(emailInput))
        {
            ShowNotification("This email is already registered in the system. Please use a different one.", false);
            return;
        }

        // 4. Password Validation Core Check
        string absoluteInputPwd = txtPassword.Text;
        bool passesComplexityCheck =
            absoluteInputPwd.Length >= 8 &&
            Regex.IsMatch(absoluteInputPwd, @"[A-Z]") &&
            Regex.IsMatch(absoluteInputPwd, @"[a-z]") &&
            Regex.IsMatch(absoluteInputPwd, @"[0-9]") &&
            Regex.IsMatch(absoluteInputPwd, @"[^A-Za-z0-9]");

        if (!passesComplexityCheck)
        {
            ShowNotification("Password does not meet required policy! Must contain 8+ characters, including upper, lower, numbers, and symbols.", false);
            return;
        }

        string hashedPassword = HashPassword(absoluteInputPwd);

        // 5. Safely extract and truncate user inputs to prevent SQL Truncation Errors
        string fatherName = SafeTruncate(txtFatherName.Text.Trim(), 250);
        string stdFirstName = SafeTruncate(txtStdFirstName.Text.Trim(), 100);
        string stdFirstNameA = SafeTruncate(txtStdFirstNameA.Text.Trim(), 100);

        // --- DATABASE INSERTION QUERIES ---
        string insertParentQuery = @"
        INSERT INTO [Oasis].[oasisHub].[reg_parent_OS] ([father_fullname]) 
        VALUES (@father_fullname);
        SELECT SCOPE_IDENTITY();";

        string insertStudentQuery = @"
        INSERT INTO [Oasis].[oasisHub].[reg_student_OS] 
        ([std_firstname], [std_firstname_a], [std_sex], [std_birthdate], [father_id], [student_pwd], [std_email], [std_nationality1]) 
        VALUES (@std_firstname, @std_firstname_a, @std_sex, @std_birthdate, @father_id, @student_pwd, @std_email, @std_nationality1);
        SELECT SCOPE_IDENTITY();";

        string insertGradeQuery = @"
        INSERT INTO [Oasis].[oasisHub].[reg_studgrade_OS] 
        ([school_year], [father_id], [std_id], [old_grade], [current_grade]) 
        VALUES (@school_year, @father_id, @std_id, @old_grade, @current_grade);";

        // --- TRANSACTION EXECUTION ---
        if (DL.Conn_OASIS.State == ConnectionState.Closed) DL.Conn_OASIS.Open();
        SqlTransaction transaction = DL.Conn_OASIS.BeginTransaction();

        try
        {
            int newFatherId = 0;
            int newStudentId = 0;

            // Step 1: Save Parent Node
            using (SqlCommand cmdParent = new SqlCommand(insertParentQuery, DL.Conn_OASIS, transaction))
            {
                cmdParent.Parameters.Add("@father_fullname", SqlDbType.NVarChar, 250).Value = fatherName;
                object result = cmdParent.ExecuteScalar();
                if (result != null) newFatherId = Convert.ToInt32(result);
            }

            // Step 2: Save Complex Authenticated Student Profile
            if (newFatherId > 0)
            {
                using (SqlCommand cmdStudent = new SqlCommand(insertStudentQuery, DL.Conn_OASIS, transaction))
                {
                    cmdStudent.Parameters.Add("@std_firstname", SqlDbType.NVarChar, 100).Value = stdFirstName;
                    cmdStudent.Parameters.Add("@std_firstname_a", SqlDbType.NVarChar, 100).Value = stdFirstNameA;
                    cmdStudent.Parameters.Add("@std_sex", SqlDbType.Char, 1).Value = ddlGender.SelectedValue;
                    cmdStudent.Parameters.Add("@std_birthdate", SqlDbType.Date).Value = parsedBirthDate;
                    cmdStudent.Parameters.Add("@father_id", SqlDbType.Int).Value = newFatherId;
                    cmdStudent.Parameters.Add("@student_pwd", SqlDbType.NVarChar, 256).Value = hashedPassword;
                    cmdStudent.Parameters.Add("@std_email", SqlDbType.NVarChar, 150).Value = emailInput;
                    cmdStudent.Parameters.Add("@std_nationality1", SqlDbType.Int).Value = Convert.ToInt32(ddlNationality.SelectedValue);

                    object result = cmdStudent.ExecuteScalar();
                    if (result != null) newStudentId = Convert.ToInt32(result);
                }
            }
            else
            {
                throw new Exception("Parent record generation failed.");
            }

            // Step 3: Run School-Year Tracker Persistence Engine
            if (newStudentId > 0)
            {
                int currentYear = DateTime.Now.Year;
                string dynamicSchoolYear = DateTime.Now.Month >= 8
                    ? string.Format("{0}{1}", currentYear, currentYear + 1)
                    : string.Format("{0}{1}", currentYear - 1, currentYear);

                int selectedGrade = Convert.ToInt32(ddlGrades.SelectedValue);

                using (SqlCommand cmdGrade = new SqlCommand(insertGradeQuery, DL.Conn_OASIS, transaction))
                {
                    cmdGrade.Parameters.Add("@school_year", SqlDbType.NVarChar, 50).Value = dynamicSchoolYear;
                    cmdGrade.Parameters.Add("@father_id", SqlDbType.Int).Value = newFatherId;
                    cmdGrade.Parameters.Add("@std_id", SqlDbType.Int).Value = newStudentId;
                    cmdGrade.Parameters.Add("@old_grade", SqlDbType.Int).Value = selectedGrade;
                    cmdGrade.Parameters.Add("@current_grade", SqlDbType.Int).Value = selectedGrade;

                    cmdGrade.ExecuteNonQuery();
                }

                transaction.Commit();
                ShowNotification("Account secured & created successfully! Systems updated cleanly.", true);
                ClearFormFields();
            }
            else
            {
                throw new Exception("Student record generation failed.");
            }
        }
        catch (Exception ex)
        {
            transaction.Rollback();
            // This will show you exactly what is failing if the issue persists
            ShowNotification("Operation aborted: " + ex.Message, false);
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
        txtFatherName.Text = string.Empty;
        txtStdFirstName.Text = string.Empty;
        txtStdFirstNameA.Text = string.Empty;
        txtBirthDate.Text = string.Empty;
        txtEmail.Text = string.Empty;
        txtPassword.Text = string.Empty;
        ddlGender.SelectedIndex = 0;
        if (ddlGrades.Items.Count > 0) ddlGrades.SelectedIndex = 0;
        if (ddlNationality.Items.Count > 0) ddlNationality.SelectedIndex = 0;
    }
}
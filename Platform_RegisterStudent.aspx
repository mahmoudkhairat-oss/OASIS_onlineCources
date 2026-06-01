<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_RegisterStudent.aspx.cs" Inherits="Platform_RegisterStudent" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>ISMART | Advanced Student Registration</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet" />
    <style>
        :root {
            --primary: #3b82f6; --primary-light: rgba(59, 130, 246, 0.1); --primary-hover: #1e40af;
            --red: #ef4444; --yellow: #f59e0b; --green: #10b981; --orange: #f97316;
            --success: var(--green); --error: var(--red);
            --bg-main: #f1f5f9; --card-bg: #ffffff;
            --text-dark: #1f2937; --text-muted: #64748b; --border-color: #e2e8f0;
        }
        body {
            font-family: 'Poppins', sans-serif; background: var(--bg-main);
            min-height: 100vh; display: flex; align-items: center; justify-content: center; margin: 0; padding: 40px 0;
            overflow-x: hidden; position: relative;
        }

        /* Ambient Fluid Multi-Colored Light Spheres */
        .color-shape { position: absolute; border-radius: 50%; filter: blur(100px); opacity: 0.2; z-index: 0; animation: float 15s infinite alternate; }
        .shape-1 { width: 500px; height: 500px; background: var(--primary); top: -200px; right: -100px; }
        .shape-2 { width: 400px; height: 400px; background: var(--yellow); bottom: -150px; left: -100px; animation-delay: 3s; }
        .shape-3 { width: 300px; height: 300px; background: var(--red); top: 30%; left: 10%; animation-delay: 6s; }

        @keyframes float { from { transform: translate(0, 0); } to { transform: translate(30px, 50px); } }

        /* Premium Glassmorphism Container Card */
        .reg-card {
            background: rgba(255, 255, 255, 0.95); border-radius: 30px; 
            box-shadow: 0 25px 60px -15px rgba(0, 0, 0, 0.08);
            backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px);
            width: 900px; max-width: 95%; padding: 50px; box-sizing: border-box; 
            position: relative; z-index: 1; border: 1px solid rgba(255,255,255,0.4);
        }

        .header-area { margin-bottom: 40px; }
        .header-area h2 { color: var(--text-dark); margin: 0 0 10px 0; font-weight: 700; font-size: 32px; letter-spacing: -1px; }
        .header-area p { color: var(--text-muted); margin: 0; font-size: 16px; }

        /* Colorful Accent Divider Line */
        .colorful-divider { height: 6px; width: 100%; display: flex; margin: 25px 0; border-radius: 10px; overflow: hidden; }
        .c1 { background: var(--red); flex: 1; } .c2 { background: var(--yellow); flex: 1; }
        .c3 { background: var(--green); flex: 1; } .c4 { background: var(--orange); flex: 1; }

        .section-title {
            font-size: 16px; font-weight: 600; color: var(--primary); text-transform: uppercase;
            letter-spacing: 1.5px; margin: 35px 0 20px 0; display: flex; align-items: center; gap: 10px;
        }
        .section-title i { font-size: 18px; }
        
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 25px; }
        .span-full { grid-column: span 2; }
        
        .input-wrapper { display: flex; flex-direction: column; position: relative; }
        .input-wrapper label { font-size: 13px; font-weight: 600; color: var(--text-dark); margin-bottom: 9px; display: flex; justify-content: space-between; align-items: center; }
        
        .field-container { position: relative; display: flex; align-items: center; }
        .field-container i { position: absolute; left: 18px; color: var(--text-muted); font-size: 18px; transition: all 0.3s ease; }
        
        .form-input {
            padding: 16px 18px 16px 52px; border: 2px solid var(--border-color); border-radius: 16px;
            font-size: 15px; color: var(--text-dark); transition: all 0.3s ease; background: var(--card-bg);
            width: 100%; box-sizing: border-box; font-family: inherit;
        }
        .form-input:focus { border-color: var(--primary); outline: none; box-shadow: 0 0 0 5px var(--primary-light); }
        .form-input:focus + i { color: var(--primary); }
        
        /* Custom Custom Dropdown arrow handling */
        select.form-input { appearance: none; -webkit-appearance: none; -moz-appearance: none; background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%2364748b'%3E%3Cpath stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='M19 9l-7 7-7-7'/%3E%3C/svg%3E"); background-repeat: no-repeat; background-position: right 18px center; background-size: 18px; }
        
        /* Password Strength Track Elements */
        .password-strength-container { margin-top: 10px; }
        .strength-meter { height: 6px; background: var(--border-color); border-radius: 3px; overflow: hidden; display: flex; }
        .strength-bar { height: 100%; width: 0%; transition: width 0.4s ease, background-color 0.4s ease; border-radius: 3px; }
        .strength-label { font-size: 12px; font-weight: 600; }

        .btn-submit {
            background: var(--primary); color: white; border: none; width: 100%;
            padding: 18px; border-radius: 16px; font-size: 17px; font-weight: 700;
            cursor: pointer; transition: all 0.3s ease; margin-top: 45px;
            box-shadow: 0 10px 25px rgba(59, 130, 246, 0.25); font-family: inherit;
        }
        .btn-submit:hover { background: var(--primary-hover); transform: translateY(-3px); box-shadow: 0 15px 30px rgba(59, 130, 246, 0.35); }
        
        /* Error and Success Toast system UI tags */
        .msg-toast { padding: 18px 25px; border-radius: 18px; margin-bottom: 30px; font-size: 15px; display: flex; align-items: center; gap: 15px; font-weight: 600; }
        .msg-error { background: rgba(239, 68, 68, 0.1); color: var(--error); border: 2px solid rgba(239, 68, 68, 0.3); }
        .msg-success { background: rgba(16, 185, 129, 0.1); color: var(--success); border: 2px solid rgba(16, 185, 129, 0.3); }
    </style>
</head>
<body>
    <div class="color-shape shape-1"></div>
    <div class="color-shape shape-2"></div>
    <div class="color-shape shape-3"></div>

    <form id="form1" runat="server">
        <div class="reg-card">
            <div class="header-area">
                <h2>Create Student Account</h2>
                <p>Initialize parental controls and educational routing node parameters.</p>
                <div class="colorful-divider">
                    <div class="c1"></div><div class="c2"></div><div class="c3"></div><div class="c4"></div>
                </div>
            </div>

            <asp:Panel ID="pnlMessage" runat="server" Visible="false">
                <div class="<%= pnlMessage.CssClass %>">
                    <i class="fas <%= pnlMessage.CssClass.Contains("msg-success") ? "fa-check-circle" : "fa-exclamation-circle" %>"></i>
                    <asp:Label ID="lblMessage" runat="server" />
                </div>
            </asp:Panel>

            <div class="section-title"><i class="fas fa-shield-alt" style="color: var(--orange);"></i> Parent / Guardian Setup</div>
            <div class="form-grid">
                <div class="input-wrapper span-full">
                    <label>Father's Full Name (Legal Name)</label>
                    <div class="field-container">
                        <asp:TextBox ID="txtFatherName" runat="server" CssClass="form-input" placeholder="e.g. Abdullah Rahman Al-Farsi" required="required"></asp:TextBox>
                        <i class="fas fa-user-tie"></i>
                    </div>
                </div>
            </div>

            <div class="section-title"><i class="fas fa-user-graduate" style="color: var(--primary);"></i> Student Educational Profile</div>
            <div class="form-grid">
                <div class="input-wrapper">
                    <label>First Name (English)</label>
                    <div class="field-container">
                        <asp:TextBox ID="txtStdFirstName" runat="server" CssClass="form-input" placeholder="e.g. Omar" required="required"></asp:TextBox>
                        <i class="fas fa-id-card"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>First Name (Arabic)</label>
                    <div class="field-container">
                        <asp:TextBox ID="txtStdFirstNameA" runat="server" CssClass="form-input" placeholder="e.g. عمر" required="required" dir="rtl"></asp:TextBox>
                        <i class="fas fa-signature"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>Gender</label>
                    <div class="field-container">
                        <asp:DropDownList ID="ddlGender" runat="server" CssClass="form-input">
                            <asp:ListItem Value="1">Male</asp:ListItem>
                            <asp:ListItem Value="2">Female</asp:ListItem>
                        </asp:DropDownList>
                        <i class="fas fa-venus-mars"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>Birth Date</label>
                    <div class="field-container">
                        <asp:TextBox ID="txtBirthDate" runat="server" CssClass="form-input" TextMode="Date" required="required"></asp:TextBox>
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>Nationality</label>
                    <div class="field-container">
                        <asp:DropDownList ID="ddlNationality" runat="server" CssClass="form-input" required="required"></asp:DropDownList>
                        <i class="fas fa-flag"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>Current Academic Grade</label>
                    <div class="field-container">
                        <asp:DropDownList ID="ddlGrades" runat="server" CssClass="form-input" required="required"></asp:DropDownList>
                        <i class="fas fa-layer-group"></i>
                    </div>
                </div>
            </div>

            <div class="section-title"><i class="fas fa-lock" style="color: var(--green);"></i> Authentication & Security Portal</div>
            <div class="form-grid">
                <div class="input-wrapper">
                    <label>Student Email Address</label>
                    <div class="field-container">
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-input" TextMode="Email" placeholder="student.omar@oasis.edu" required="required"></asp:TextBox>
                        <i class="fas fa-envelope"></i>
                    </div>
                </div>
                <div class="input-wrapper">
                    <label>
                        Account Password 
                        <span id="pwdLabel" class="strength-label text-muted">A-z, 0-9, @</span>
                    </label>
                    <div class="field-container">
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-input" TextMode="Password" placeholder="••••••••" required="required" onkeyup="checkPwdStrength(this.value);"></asp:TextBox>
                        <i class="fas fa-key"></i>
                    </div>
                    <div class="password-strength-container">
                        <div class="strength-meter">
                            <div id="strengthBar" class="strength-bar"></div>
                        </div>
                    </div>
                </div>
            </div>

            <asp:Button ID="btnRegister" runat="server" Text="Register & Secure Account" CssClass="btn-submit" OnClick="btnRegister_Click" />
        </div>
    </form>

    <script type="text/javascript">
        // Real-Time Front-end Visual Password Analysis Mechanism
        function checkPwdStrength(pwd) {
            var bar = document.getElementById("strengthBar");
            var label = document.getElementById("pwdLabel");
            var score = 0;

            if (!pwd) {
                bar.style.width = "0%";
                label.innerText = "A-z, 0-9, @";
                label.style.color = "var(--text-muted)";
                return;
            }

            if (pwd.length >= 8) score++;
            if (/[A-Z]/.test(pwd)) score++;
            if (/[a-z]/.test(pwd)) score++;
            if (/[0-9]/.test(pwd)) score++;
            if (/[^A-Za-z0-9]/.test(pwd)) score++;

            switch (score) {
                case 1:
                case 2:
                    bar.style.width = "33%"; bar.style.backgroundColor = "var(--red)";
                    label.innerText = "Weak Security Profile"; label.style.color = "var(--red)";
                    break;
                case 3:
                case 4:
                    bar.style.width = "66%"; bar.style.backgroundColor = "var(--yellow)";
                    label.innerText = "Medium Security Profile"; label.style.color = "var(--yellow)";
                    break;
                case 5:
                    bar.style.width = "100%"; bar.style.backgroundColor = "var(--green)";
                    label.innerText = "Excellent Complex Password"; label.style.color = "var(--green)";
                    break;
            }
        }
    </script>
</body>
</html>
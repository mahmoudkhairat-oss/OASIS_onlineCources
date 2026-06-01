<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_login.aspx.cs" Inherits="Platform_login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>ISMART | Student & Teacher Portal</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet" />
    <style>
        :root {
            --red: #ef4444; --blue: #3b82f6; --green: #10b981; 
            --yellow: #f59e0b; --orange: #f97316; --dark: #1f2937;
        }
        
        body {
            font-family: 'Poppins', sans-serif;
            background: #f8fafc;
            height: 100vh; display: flex; align-items: center; justify-content: center; 
            margin: 0; overflow: hidden; position: relative;
        }

        /* Decorative Background Elements to fill white space */
        .shape {
            position: absolute; border-radius: 50%; filter: blur(80px); z-index: 0; opacity: 0.35; animation: float 12s infinite alternate;
        }
        .shape-1 { width: 400px; height: 400px; background: var(--blue); top: -100px; right: -50px; }
        .shape-2 { width: 350px; height: 350px; background: var(--yellow); bottom: -100px; left: -50px; animation-delay: 2s; }
        .shape-3 { width: 250px; height: 250px; background: var(--green); top: 20%; left: 5%; animation-delay: 4s; }
        .shape-4 { width: 200px; height: 200px; background: var(--red); bottom: 15%; right: 10%; animation-delay: 1s; }

        @keyframes float {
            from { transform: translate(0, 0) scale(1); }
            to { transform: translate(40px, 60px) scale(1.1); }
        }

        .login-card {
            background: rgba(255, 255, 255, 0.85); 
            backdrop-filter: blur(15px);
            -webkit-backdrop-filter: blur(15px);
            border-radius: 30px; 
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.15);
            display: flex; overflow: hidden; width: 1050px; max-width: 95%; min-height: 680px;
            z-index: 1; border: 1px solid rgba(255,255,255,0.4);
        }

        /* Brand/Image Side */
        .brand-side {
            background: var(--blue); color: white; width: 42%;
            padding: 50px; display: flex; flex-direction: column; justify-content: space-between;
            background-image: linear-gradient(135deg, #3b82f6 0%, #1e40af 100%);
            position: relative;
        }

        .brand-content h1 { font-size: 42px; margin: 0; font-weight: 700; letter-spacing: -1.5px; }
        .brand-content p { font-size: 18px; opacity: 0.9; margin-top: 5px; }

        .features-list { margin-top: 40px; }
        .feature-item { 
            display: flex; align-items: center; margin-bottom: 25px; 
            background: rgba(255,255,255,0.1); padding: 20px; border-radius: 20px;
            transition: 0.3s; cursor: default;
        }
        .feature-item:hover { background: rgba(255,255,255,0.18); transform: translateX(10px); }
        .feature-item i { font-size: 22px; margin-right: 20px; width: 50px; height: 50px; 
                                  background: white; display: flex; align-items: center; justify-content: center; border-radius: 15px; }
        
        /* Form Side */
        .form-side { width: 58%; padding: 60px; box-sizing: border-box; background: white; display: flex; flex-direction: column; }
        .form-header h2 { color: var(--dark); margin: 0; font-weight: 600; font-size: 34px; }
        
        .color-bar { height: 6px; width: 100%; display: flex; margin: 20px 0 35px 0; border-radius: 10px; overflow: hidden; }
        .c1 { background: var(--red); flex: 1; } .c2 { background: var(--yellow); flex: 1; }
        .c3 { background: var(--green); flex: 1; } .c4 { background: var(--orange); flex: 1; }

        /* Role Picker */
        .role-selector { display: flex; gap: 15px; margin-bottom: 30px; }
        .role-card { flex: 1; cursor: pointer; }
        .role-card input { display: none; }
        .role-content {
            display: flex; flex-direction: column; align-items: center; padding: 20px 10px;
            background: #f8fafc; border: 2px solid #f1f5f9; border-radius: 20px; transition: 0.4s;
        }
        .role-content i { font-size: 28px; margin-bottom: 12px; }
        .role-content span { font-size: 13px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; color: #64748b; }

        .role-card input:checked + .role-content { 
            transform: translateY(-8px); 
            box-shadow: 0 15px 30px rgba(0,0,0,0.1);
            border-color: var(--blue);
            background: white;
        }
        .role-card input:checked + .role-content span { color: var(--dark); }

        /* Inputs */
        .input-group { margin-bottom: 20px; }
        .input-wrapper { position: relative; }
        .input-wrapper i { position: absolute; left: 18px; top: 50%; transform: translateY(-50%); color: var(--blue); font-size: 18px; }
        .form-control {
            width: 100%; padding: 16px 15px 16px 52px; border: 2px solid #f1f5f9;
            border-radius: 18px; font-size: 16px; transition: 0.3s; background: #f8fafc; box-sizing: border-box;
        }
        .form-control:focus { border-color: var(--blue); background: white; outline: none; box-shadow: 0 0 0 5px rgba(59, 130, 246, 0.1); }

        .btn-login {
            background: var(--blue); color: white; border: none; width: 100%;
            padding: 18px; border-radius: 18px; font-size: 18px; font-weight: 600;
            cursor: pointer; transition: 0.3s; margin-top: 10px;
            box-shadow: 0 10px 25px rgba(59, 130, 246, 0.25);
        }
        .btn-login:hover { background: #1e40af; transform: translateY(-3px); box-shadow: 0 15px 30px rgba(59, 130, 246, 0.35); }

        /* New Registration Styling */
        .register-divider {
            display: flex; align-items: center; text-align: center; color: #94a3b8; font-size: 13px; margin: 25px 0 15px 0;
        }
        .register-divider::before, .register-divider::after {
            content: ''; flex: 1; border-bottom: 1px dashed #cbd5e1;
        }
        .register-divider:not(:empty)::before { margin-right: .5em; }
        .register-divider:not(:empty)::after { margin-left: .5em; }

        .register-links-container {
            display: flex; gap: 15px; margin-bottom: 25px;
        }
        .btn-register-link {
            flex: 1; padding: 12px; border: 2px solid #e2e8f0; border-radius: 15px;
            background: white; color: #475569; font-size: 13px; font-weight: 600;
            text-decoration: none; display: flex; align-items: center; justify-content: center;
            gap: 8px; transition: 0.3s;
        }
        .btn-register-link i { font-size: 14px; }
        .btn-register-link.student-reg:hover { border-color: var(--blue); color: var(--blue); background: #f0f9ff; }
        .btn-register-link.teacher-reg:hover { border-color: var(--green); color: var(--green); background: #f0fdf4; }

        /* Motivation Section */
        .motivator-box {
            margin-top: auto; padding: 20px; border-radius: 20px;
            background: #f0fdf4; border: 1px dashed var(--green);
            display: flex; align-items: center; gap: 15px;
        }
    </style>
</head>
<body>
    <div class="shape shape-1"></div>
    <div class="shape shape-2"></div>
    <div class="shape shape-3"></div>
    <div class="shape shape-4"></div>

    <form id="form1" runat="server">
        <div class="login-card">
            <div class="brand-side">
                <div class="brand-top">
                    <div class="brand-content">
                        <h1>ISMART </h1>
                        <p>Fundamental Language Learn</p>
                    </div>
                    
                    <div class="features-list">
                        <div class="feature-item">
                            <i class="fas fa-home" style="color: var(--yellow);"></i>
                            <div><strong>HomeWork Helping</strong><br /><small>Your personalized dashboard</small></div>
                        </div>
                        <div class="feature-item">
                            <i class="fas fa-laptop-code" style="color: var(--orange);"></i>
                            <div><strong>Learn Language</strong><br /><small>Assignments & Progress</small></div>
                        </div>
                        <div class="feature-item">
                            <i class="fas fa-graduation-cap" style="color: var(--green);"></i>
                            <div><strong>Fundamentals</strong><br /><small>Master the Fundamentals</small></div>
                        </div>
                    </div>
                </div>

                <div class="brand-footer" style="background: rgba(0,0,0,0.15); padding: 20px; border-radius: 20px; font-size: 14px;">
                    <i class="fas fa-lightbulb" style="color: var(--yellow); margin-right: 10px;"></i>
                    Unlock your potential through consistent daily learning.
                </div>
            </div>

            <div class="form-side">
                <div class="form-header">
                    <h2>Welcome Back!</h2>
                    <p style="color: #64748b; margin-top: 5px;">Sign in to continue your journey</p>
                    <div class="color-bar">
                        <div class="c1"></div><div class="c2"></div><div class="c3"></div><div class="c4"></div>
                    </div>
                </div>

                <asp:Panel ID="pnlError" runat="server" Visible="false" style="background: #fff1f2; color: #e11d48; padding: 15px; border-radius: 15px; margin-bottom: 20px; border-left: 6px solid #e11d48; font-size: 14px;">
                    <i class="fas fa-exclamation-circle" style="margin-right: 10px;"></i>
                    <asp:Label ID="lblError" runat="server" />
                </asp:Panel>

                <div class="role-selector">
                    <label class="role-card">
                        <input type="radio" name="RoleGroup" value="Student" checked="checked" onclick="document.getElementById('ddlRole').value = 'Student'" />
                        <div class="role-content">
                            <i class="fas fa-user-graduate" style="color: var(--blue);"></i>
                            <span>Student</span>
                        </div>
                    </label>

                    <label class="role-card">
                        <input type="radio" name="RoleGroup" value="Teacher" onclick="document.getElementById('ddlRole').value = 'Teacher'" />
                        <div class="role-content">
                            <i class="fas fa-chalkboard-teacher" style="color: var(--green);"></i>
                            <span>Teacher</span>
                        </div>
                    </label>

                    <label class="role-card">
                        <input type="radio" name="RoleGroup" value="Moderator" onclick="document.getElementById('ddlRole').value = 'Moderator'" />
                        <div class="role-content">
                            <i class="fas fa-user-shield" style="color: var(--orange);"></i>
                            <span>Moderator</span>
                        </div>
                    </label>
                </div>
                
                <asp:HiddenField ID="ddlRole" runat="server" Value="Student" ClientIDMode="Static" />

                <div class="input-group">
                    <div class="input-wrapper">
                        <i class="fas fa-envelope"></i>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="Email Address"></asp:TextBox>
                    </div>
                </div>

                <div class="input-group">
                    <div class="input-wrapper">
                        <i class="fas fa-lock"></i>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Password"></asp:TextBox>
                    </div>
                </div>

                <asp:Button ID="btnLogin" runat="server" Text="Start Learning Now" CssClass="btn-login" OnClick="btnLogin_Click" />
                
                <div class="register-divider">New to ISMART? Create an account</div>
                <div class="register-links-container">
                    <asp:HyperLink ID="lnkRegisterStudent" runat="server" NavigateUrl="~/Platform_RegisterStudent.aspx" Target="_blank" CssClass="btn-register-link student-reg">
                        <i class="fas fa-user-graduate"></i> Student Signup
                    </asp:HyperLink>
                    <asp:HyperLink ID="lnkRegisterTeacher" runat="server" NavigateUrl="~/Platform_RegisterTeacher.aspx" Target="_blank" CssClass="btn-register-link teacher-reg">
                        <i class="fas fa-chalkboard-teacher"></i> Teacher Signup
                    </asp:HyperLink>
                </div>

                <div class="motivator-box">
                    <div style="background: var(--green); color: white; width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                        <i class="fas fa-seedling"></i>
                    </div>
                    <div style="font-size: 13px; color: #166534; line-height: 1.4;">
                        <strong>Pro Tip:</strong> Don't fear the fundamentals; they are the roots that allow your knowledge to grow tall and strong <strong> Language Learn </strong>  
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
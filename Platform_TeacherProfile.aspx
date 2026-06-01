<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_TeacherProfile.aspx.cs" Inherits="Platform_TeacherProfile" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Mentor Career Overview</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --primary-blue: #0056b3;
            --primary-dark: #003d80;
            --accent-light: #e7f1ff;
            --accent-border: #b3d7ff;
            --dark: #2d3436;
            --white: #ffffff;
            --shadow: 0 10px 30px rgba(0,0,0,0.08);
        }

        body { 
            font-family: 'Inter', 'Segoe UI', Arial, sans-serif; 
            background: #f0f4f8; 
            margin: 0; 
            padding: 0; 
            color: var(--dark); 
        }
        
        .profile-card { 
            max-width: 850px; 
            margin: 60px auto; 
            background: var(--white); 
            border-radius: 24px; 
            overflow: hidden; 
            box-shadow: var(--shadow);
            border: 1px solid rgba(0,0,0,0.05);
        }
        
        /* HEADER SECTION */
        .header-bg { 
            background: linear-gradient(135deg, var(--primary-blue), var(--primary-dark)); 
            padding: 80px 20px 60px; /* More vertical breathing room */
            text-align: center; 
            position: relative; 
        }

        .back-link { 
            position: absolute; 
            top: 30px; 
            left: 30px; 
            color: rgba(255,255,255,0.8); 
            text-decoration: none; 
            font-size: 0.75rem; 
            font-weight: 700; 
            text-transform: uppercase;
            letter-spacing: 1.2px;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .back-link:hover { 
            color: var(--white); 
            transform: translateX(-4px);
        }
        
        /* THE ENLARGED PHOTO CYCLE */
        .profile-img { 
            width: 200px; 
            height: 200px; 
            border-radius: 50%; 
            border: 7px solid rgba(255,255,255,0.25); 
            background: #fff; 
            object-fit: cover; 
            box-shadow: 0 12px 28px rgba(0,0,0,0.25); 
            transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .profile-img:hover {
            transform: scale(1.05);
            border-color: rgba(255,255,255,0.4);
        }

        .name-title { 
            color: var(--white); 
            margin: 25px 0 10px; 
            font-size: 2.6rem; 
            font-weight: 800;
            letter-spacing: -0.8px;
        }

        .badge { 
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(255,255,255,0.15); 
            backdrop-filter: blur(8px);
            color: var(--white); 
            padding: 8px 20px; 
            border-radius: 50px; 
            font-size: 0.75rem; 
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1.5px; 
            border: 1px solid rgba(255,255,255,0.1);
        }

        /* CONTENT SECTIONS */
        .info-section { padding: 50px; }

        .section-group { margin-bottom: 45px; }

        .section-label { 
            font-weight: 800; 
            color: var(--primary-blue); 
            text-transform: uppercase; 
            font-size: 0.8rem; 
            margin-bottom: 20px; 
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .section-label::after {
            content: "";
            height: 2px;
            background: #f0f3f6;
            flex-grow: 1;
        }

        .bio-content { 
            line-height: 1.85; 
            color: #444; 
            font-size: 1.05rem;
            text-align: justify;
        }
        
        /* SKILL TAGS */
        .skill-container { 
            display: flex; 
            flex-wrap: wrap; 
            gap: 12px; 
        }

        .skill-tag { 
            background: var(--accent-light); 
            color: var(--primary-blue); 
            padding: 10px 22px; 
            border-radius: 12px; 
            font-size: 0.95rem; 
            font-weight: 600; 
            border: 1px solid var(--accent-border);
            transition: all 0.3s ease;
        }

        .skill-tag:hover {
            background: var(--primary-blue);
            color: var(--white);
            transform: translateY(-3px);
            box-shadow: 0 6px 15px rgba(0, 86, 179, 0.2);
            border-color: var(--primary-blue);
        }

        /* RESPONSIVE FIXES */
        @media (max-width: 600px) {
            .profile-card { margin: 0; border-radius: 0; }
            .info-section { padding: 30px 20px; }
            .name-title { font-size: 1.8rem; }
            .profile-img { width: 160px; height: 160px; }
            .header-bg { padding: 60px 15px 40px; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="profile-card">
            <div class="header-bg">
                <a href="javascript:history.back()" class="back-link">
                    <i class="fa fa-arrow-left"></i> Return to List
                </a>
                
                <asp:Image ID="imgProfile" runat="server" CssClass="profile-img" 
                     onerror="this.src='https://api.dicebear.com/7.x/avataaars/svg?seed=Mentor';" />
                
                <h1 class="name-title"><asp:Literal ID="litName" runat="server" /></h1>
                
                <div class="badge">
                    <i class="fa fa-certificate"></i> Verified Expert Mentor
                </div>
            </div>

            <div class="info-section">
                <div class="section-group">
                    <span class="section-label">Professional Summary</span>
                    <div class="bio-content">
                        <asp:Literal ID="litBio" runat="server" />
                    </div>
                </div>

                <div class="section-group" style="margin-bottom: 0;">
                    <span class="section-label">Core Competencies</span>
                    <div class="skill-container">
                        <asp:Literal ID="litSkills" runat="server" />
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
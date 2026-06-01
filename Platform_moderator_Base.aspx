<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_moderator_Base.aspx.cs" Inherits="Platform_moderator_Base" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Moderator Control Center</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap" rel="stylesheet" />
    <style>
        body { background: #f1f5f9; font-family: 'Poppins', sans-serif; margin: 0; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
        .hub-container { width: 100%; max-width: 1100px; padding: 20px; text-align: center; }
        .hub-title { color: #1e293b; margin-bottom: 40px; font-weight: 800; font-size: 2.2rem; letter-spacing: -1px; }
        
        /* Updated to 3 columns to accommodate the new tab */
        .section-wrapper { display: grid; grid-template-columns: repeat(3, 1fr); gap: 25px; }

        .nav-card {
            background: white; padding: 40px 25px; border-radius: 28px;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.08);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); border: 2px solid transparent;
            cursor: pointer; text-decoration: none; display: flex; flex-direction: column; height: 100%; box-sizing: border-box;
        }
        .nav-card:hover { transform: translateY(-12px); border-color: #4f46e5; box-shadow: 0 25px 30px -5px rgba(79, 70, 229, 0.15); }
        
        .icon-circle {
            width: 75px; height: 75px; border-radius: 50%; 
            display: flex; align-items: center; justify-content: center;
            margin: 0 auto 20px; font-size: 2rem;
        }
        
        .bg-blue { background: #e0e7ff; color: #4f46e5; }
        .bg-green { background: #dcfce7; color: #10b981; }
        .bg-purple { background: #f3e8ff; color: #9333ea; } /* New Color for Review */

        .nav-card h3 { margin: 10px 0; color: #1e293b; font-size: 1.3rem; font-weight: 700; }
        .nav-card p { color: #64748b; font-size: 0.85rem; line-height: 1.6; margin: 0; flex-grow: 1; }
        
        .external-hint { font-size: 0.75rem; opacity: 0.4; margin-left: 5px; }

        @media (max-width: 900px) {
            .section-wrapper { grid-template-columns: 1fr 1fr; }
        }
        @media (max-width: 600px) {
            .section-wrapper { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="hub-container">
            <h1 class="hub-title">Management Portal</h1>
            
            <div class="section-wrapper">
                <a href="Platform_moderator_Review.aspx" target="_blank" class="nav-card">
                    <div class="icon-circle bg-purple">
                        <i class="fa fa-clipboard-check"></i>
                    </div>
                    <h3>Review & Publish <i class="fa fa-arrow-up-right-from-square external-hint"></i></h3>
                    <p>Approve pending teacher packages, verify content, and publish them to the live platform.</p>
                </a>

                <a href="Platform_moderator_Access.aspx" target="_blank" class="nav-card">
                    <div class="icon-circle bg-blue">
                        <i class="fa fa-star-half-stroke"></i>
                    </div>
                    <h3>Audit classes <i class="fa fa-arrow-up-right-from-square external-hint"></i></h3>
                    <p>Audit student sessions, join live classes, and manage quality ratings for existing sessions.</p>
                </a>

                <a href="Platform_moderator.aspx" target="_blank" class="nav-card">
                    <div class="icon-circle bg-green">
                        <i class="fa fa-chart-line"></i>
                    </div>
                    <h3>Quality Control <i class="fa fa-arrow-up-right-from-square external-hint"></i></h3>
                    <p>View overall teacher performance stats and aggregated analytics in a new window.</p>
                </a>
            </div>
            
            <div style="margin-top: 60px;">
                <asp:LinkButton ID="btnLogout" runat="server" OnClick="btnLogout_Click" style="color: #ef4444; text-decoration: none; font-weight: 700; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 1px;">
                    <i class="fa fa-power-off"></i> Secure Logout
                </asp:LinkButton>
            </div>
        </div>
    </form>
</body>
</html>
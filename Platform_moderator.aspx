<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_moderator.aspx.cs" Inherits="Platform_moderator" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Moderator Dashboard | Quality Control</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap" rel="stylesheet">
    <style>
        :root {
            /* NEW COLOR PALETTE */
            --primary: #4f46e5;       /* Indigo */
            --primary-dark: #3730a3;  /* Deep Indigo */
            --bg-body: #f8fafc;       /* Light Slate */
            --card-bg: #ffffff;
            --text-main: #1e293b;
            --text-muted: #64748b;
            
            /* RATING COLORS */
            --success: #10b981;       /* Emerald Green */
            --warning: #f59e0b;       /* Amber */
            --danger: #ef4444;        /* Rose Red */
        }

        body { 
            background: var(--bg-body); 
            font-family: 'Poppins', sans-serif; 
            margin: 0; 
            padding: 30px; 
            color: var(--text-main); 
        }

        /* HEADER SECTION */
        .dashboard-header { 
            background: linear-gradient(135deg, var(--primary-dark), var(--primary)); 
            color: white; 
            padding: 40px; 
            border-radius: 24px; 
            margin-bottom: 30px; 
            box-shadow: 0 10px 25px -5px rgba(79, 70, 229, 0.2);
        }
        
        .header-content { display: flex; justify-content: space-between; align-items: center; }

        .stats-container { display: flex; gap: 20px; margin-top: 20px; }
        .stat-box { 
            background: rgba(255, 255, 255, 0.15); 
            padding: 12px 24px; 
            border-radius: 16px; 
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            font-size: 0.9rem;
        }

        /* FILTER BAR */
        .filter-section { 
            background: var(--card-bg); 
            padding: 24px; 
            border-radius: 20px; 
            margin-bottom: 25px; 
            display: flex; 
            gap: 20px; 
            align-items: flex-end; 
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); 
        }
        .filter-group { display: flex; flex-direction: column; gap: 8px; }
        .filter-group label { font-size: 0.75rem; font-weight: 800; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; }
        
        select { 
            padding: 12px; 
            border-radius: 12px; 
            border: 1px solid #e2e8f0; 
            min-width: 220px; 
            font-family: inherit; 
            background-color: #f1f5f9;
            color: var(--text-main);
            outline: none;
            transition: 0.2s;
        }
        select:focus { border-color: var(--primary); background-color: #fff; }

        /* GRID / TABLE */
        .grid-card { 
            background: var(--card-bg); 
            border-radius: 24px; 
            overflow: hidden; 
            box-shadow: 0 20px 25px -5px rgba(0,0,0,0.05); 
        }
        .m-grid { width: 100%; border-collapse: collapse; }
        .m-grid th { 
            background: #f8fafc; 
            padding: 20px; 
            text-align: left; 
            font-size: 0.75rem; 
            color: var(--text-muted); 
            border-bottom: 2px solid #f1f5f9;
            text-transform: uppercase;
        }
        .m-grid td { padding: 20px; border-bottom: 1px solid #f8fafc; font-size: 0.9rem; }

        /* RATING BADGES */
        .rating-badge {
            display: inline-block; width: 32px; height: 32px; line-height: 32px; 
            text-align: center; border-radius: 10px; font-weight: 800; font-size: 0.85rem;
            transition: 0.3s;
        }
        .rank-high { background: #ecfdf5; color: var(--success); border: 1px solid #d1fae5; }
        .rank-mid { background: #fffbeb; color: var(--warning); border: 1px solid #fef3c7; }
        .rank-low { background: #fff1f2; color: var(--danger); border: 1px solid #ffe4e6; }

        /* FEEDBACK STYLE */
        .comment-bubble { 
            background: #f1f5f9; 
            padding: 12px 16px; 
            border-radius: 14px; 
            font-style: italic; 
            font-size: 0.85rem; 
            color: #475569; 
            border-left: 5px solid #cbd5e1;
            line-height: 1.5;
        }

        .legend-footer {
            background: #f8fafc;
            padding: 20px;
            display: flex;
            gap: 20px;
            font-size: 0.75rem;
            color: var(--text-muted);
            border-top: 1px solid #f1f5f9;
        }
        .legend-item b { color: var(--primary); }

        .btn-update {
            background: white; color: var(--primary); border: none; padding: 12px 24px;
            border-radius: 12px; font-weight: 700; cursor: pointer; transition: 0.3s;
        }
        .btn-update:hover { background: #f1f5f9; transform: translateY(-2px); }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-header">
            <div class="header-content">
                <div>
                    <h1 style="margin:0; font-size: 1.8rem;"><i class="fa fa-chart-pie"></i> Quality Monitor</h1>
                    <p style="margin: 5px 0 0; opacity: 0.8;">Analyze teacher performance and session quality</p>
                </div>
                <asp:Button ID="btnRefresh" runat="server" Text="Refresh Data" OnClick="LoadModeratorData" CssClass="btn-update" />
            </div>
            
            <div class="stats-container">
                <div class="stat-box">
                    <i class="fa fa-comments"></i> Reviews: <strong><asp:Literal ID="litTotal" runat="server" /></strong>
                </div>
                <div class="stat-box">
                    <i class="fa fa-heart"></i> Score: <strong><asp:Literal ID="litHealth" runat="server" /></strong>
                </div>
            </div>
        </div>

        <div class="filter-section">
            <div class="filter-group">
                <label>Expert Teacher</label>
                <asp:DropDownList ID="ddlTeacherFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="LoadModeratorData"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <label>Quick Analysis</label>
                <asp:DropDownList ID="ddlScoreFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="LoadModeratorData">
                    <asp:ListItem Text="Show All Feedback" Value="0" />
                    <asp:ListItem Text="⚠️ Critical Alerts (< 3)" Value="1" />
                    <asp:ListItem Text="🌟 Top Rated (5/5)" Value="2" />
                </asp:DropDownList>
            </div>
        </div>

        <div class="grid-card">
            <asp:GridView ID="gvModerator" runat="server" AutoGenerateColumns="False" CssClass="m-grid" GridLines="None" ShowHeaderWhenEmpty="true">
                <Columns>
                    <asp:TemplateField HeaderText="Teacher & Lesson">
                        <ItemTemplate>
                            <div style="display:flex; align-items:center; gap:15px;">
                                <img src='<%# ResolveUrl("~/" + Eval("emp_pic")) %>' style="width:45px; height:45px; border-radius:14px; object-fit: cover; border: 2px solid #e2e8f0;" onerror="this.src='https://ui-avatars.com/api/?background=4f46e5&color=fff&name=<%# Eval("emp_name") %>';" />
                                <div>
                                    <div style="font-weight:700; color: var(--text-main);"><%# Eval("emp_name") %></div>
                                    <div style="font-size:0.75rem; color: var(--primary); font-weight: 600;"><%# Eval("Mat_name") %></div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Metrics (T|R|P|C|O)">
                        <ItemTemplate>
                            <div style="display: flex; gap: 6px;">
                                <span title="Teacher Score" class='rating-badge <%# GetClass(Eval("q_teacher")) %>'><%# Eval("q_teacher") %></span>
                                <span title="Resources Score" class='rating-badge <%# GetClass(Eval("q_resources")) %>'><%# Eval("q_resources") %></span>
                                <span title="Platform Score" class='rating-badge <%# GetClass(Eval("q_platform")) %>'><%# Eval("q_platform") %></span>
                                <span title="Clarity Score" class='rating-badge <%# GetClass(Eval("q_clarity")) %>'><%# Eval("q_clarity") %></span>
                                <span title="Overall Satisfaction" class='rating-badge <%# GetClass(Eval("q_overall")) %>'><%# Eval("q_overall") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                            <asp:TemplateField HeaderText="Student Name">
                        <ItemTemplate>
                            <div style="display: flex; gap: 6px;">
                        <%# string.IsNullOrEmpty(Eval("nom").ToString()) ? "<span style='color:#cbd5e1;'>No written feedback.</span>" : Eval("nom") %>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Student Insights">
                        <ItemTemplate>
                            <div class="comment-bubble">
                                <%# string.IsNullOrEmpty(Eval("student_comment").ToString()) ? "<span style='color:#cbd5e1;'>No written feedback.</span>" : Eval("student_comment") %>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:BoundField DataField="rating_date" HeaderText="Date" DataFormatString="{0:MMM dd}" ItemStyle-Font-Bold="true" />
                </Columns>
            </asp:GridView>
            
            <div class="legend-footer">
                <div class="legend-item"><b>T:</b> Teacher</div>
                <div class="legend-item"><b>R:</b> Resources</div>
                <div class="legend-item"><b>P:</b> Platform</div>
                <div class="legend-item"><b>C:</b> Clarity</div>
                <div class="legend-item"><b>O:</b> Overall</div>
            </div>
        </div>
    </form>
</body>
</html>
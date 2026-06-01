<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_TeacherAvailability.aspx.cs" Inherits="Platform_TeacherAvailability" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Teacher Scheduler | Orion Premium</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* Modern Design System Tokens */
        :root { 
            --step1: #ef4444; 
            --step2: #10b981; 
            --step3: #6366f1; 
            --step4: #f59e0b; 
            --accent: #4f46e5; 
            --accent-light: #eeebff;
            --bg: #f8fafc; 
            --surface: #ffffff;
            --text-main: #0f172a;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            --radius-lg: 20px;
            --radius-md: 12px;
            --shadow-sm: 0 1px 3px rgba(0,0,0,0.05), 0 1px 2px rgba(0,0,0,0.02);
            --shadow-md: 0 4px 6px -1px rgba(15, 23, 42, 0.05), 0 2px 4px -2px rgba(15, 23, 42, 0.05);
            --shadow-lg: 0 20px 25px -5px rgba(15, 23, 42, 0.08), 0 8px 10px -6px rgba(15, 23, 42, 0.08);
        }

        body { 
            margin: 0; 
            font-family: 'Plus Jakarta Sans', sans-serif; 
            background-color: var(--bg); 
            color: var(--text-main); 
            padding: 24px; 
            min-height: 100vh;
            -webkit-font-smoothing: antialiased;
        }

        .dashboard-wrapper { max-width: 1440px; margin: 0 auto; }

        /* Component: Smart Header */
        .smart-header { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            padding: 20px 32px; 
            background: var(--surface); 
            border-radius: var(--radius-lg); 
            margin-bottom: 24px; 
            box-shadow: var(--shadow-sm);
            border: 1px solid var(--border-color);
        }
        .header-profile { display: flex; align-items: center; gap: 16px; }
        .header-avatar { width: 48px; height: 48px; border-radius: var(--radius-md); object-fit: cover; border: 2px solid var(--border-color); }
        .header-title h3 { margin: 0; font-size: 1.15rem; font-weight: 700; color: var(--text-main); }
        .header-title span { font-size: 0.7rem; color: var(--text-muted); font-weight: 800; letter-spacing: 0.5px; }
        .brand-logo { font-weight: 800; font-size: 1.3rem; color: var(--accent); letter-spacing: -0.5px; }

        /* Layout: Step Flow Grid */
        .flow-container { 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); 
            gap: 24px; 
            margin-bottom: 24px; 
        }

        /* Component: Flow Step Cards */
        .flow-card { 
            background: var(--surface); 
            border-radius: var(--radius-lg); 
            padding: 24px; 
            border: 1px solid var(--border-color); 
            display: flex; 
            flex-direction: column; 
            min-height: 620px; 
            position: relative; 
            box-shadow: var(--shadow-sm);
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }
        .flow-card:hover { transform: translateY(-2px); box-shadow: var(--shadow-md); }
        
        .step-tag { 
            position: absolute; 
            top: -12px; 
            left: 24px; 
            padding: 6px 14px; 
            border-radius: 50px; 
            color: white; 
            font-size: 0.65rem; 
            font-weight: 800; 
            letter-spacing: 0.5px;
        }

        /* Lists & Selection Adjustments */
        .scroll-area { overflow-y: auto; flex-grow: 1; padding-right: 4px; margin-bottom: 16px; margin-top: 12px;}
        .scroll-area::-webkit-scrollbar { width: 5px; }
        .scroll-area::-webkit-scrollbar-track { background: transparent; }
        .scroll-area::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 10px; }

        /* Form Controls Overhaul */
        .list-item-style table { width: 100%; border-collapse: separate; border-spacing: 0 8px; }
        .list-item-style td { padding: 0; }
        .list-item-style input[type="radio"] { display: none; }
        .list-item-style label { 
            display: block; 
            padding: 14px; 
            background: #f8fafc; 
            border: 1px solid var(--border-color); 
            border-radius: var(--radius-md); 
            cursor: pointer; 
            font-size: 0.8rem; 
            font-weight: 600; 
            text-align: center; 
            transition: all 0.2s ease;
            color: #475569;
        }
        .list-item-style label:hover { background: #f1f5f9; border-color: #cbd5e1; }

        /* Dynamic Colors for Custom Selection Blocks */
        .card-mode input:checked + label { background: #fef2f2; color: var(--step1); border-color: var(--step1); font-weight: 700; box-shadow: 0 2px 4px rgba(239, 68, 68, 0.05); }
        .card-target input:checked + label { background: #eef2ff; color: var(--step3); border-color: var(--step3); font-weight: 700; box-shadow: 0 2px 4px rgba(99, 102, 241, 0.05); }
        .card-topic input:checked + label { background: #fffbeb; color: var(--step4); border-color: var(--step4); font-weight: 700; box-shadow: 0 2px 4px rgba(245, 158, 11, 0.05); }

        /* Configuration Subboxes */
        .setting-box { background: #f8fafc; padding: 16px; border-radius: var(--radius-md); border: 1px solid var(--border-color); margin-bottom: 12px; }
        .setting-box:last-child { margin-bottom: 0; }
        .setting-title { font-size: 0.65rem; font-weight: 800; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; display: block; margin-bottom: 8px; }

        /* ASP Radio Inline Horizon Groups Styling */
        .setting-box table { margin-bottom: 8px; }
        .setting-box table td { padding-right: 12px; }
        .setting-box table input[type="radio"] { display: inline-block; margin-right: 4px; vertical-align: middle; }
        .setting-box table label { background: transparent !important; border: none !important; padding: 0 !important; display: inline-block !important; font-size: 0.8rem !important; font-weight: 500 !important; color: var(--text-main) !important; cursor: pointer; }

        .smart-input-modern { 
            width: 100%; 
            border: 1px solid var(--border-color); 
            border-radius: 8px; 
            padding: 10px 12px; 
            font-size: 0.8rem; 
            box-sizing: border-box; 
            outline: none; 
            background: white; 
            font-family: inherit;
            color: var(--text-main);
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .smart-input-modern:focus { border-color: var(--accent); box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.15); }

        /* Action Panel */
        .action-bar { background: white; padding: 24px; border-radius: var(--radius-lg); border: 1px solid var(--border-color); margin-bottom: 32px; box-shadow: var(--shadow-sm); }
        .btn-publish { background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); color: white; border: none; padding: 16px 40px; border-radius: var(--radius-md); font-weight: 700; font-size: 0.9rem; cursor: pointer; text-transform: uppercase; letter-spacing: 0.5px; transition: all 0.2s ease; }
        .btn-publish:hover { transform: translateY(-1px); box-shadow: 0 8px 20px rgba(79, 70, 229, 0.3); }

        /* Package Container Structures */
        .package-card { background: white; border-radius: var(--radius-lg); border: 1px solid var(--border-color); margin-bottom: 24px; overflow: hidden; box-shadow: var(--shadow-md); }
        .package-header { background: #f1f5f9; padding: 24px 32px; border-bottom: 1px solid var(--border-color); display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px; }
        .package-badge-container { display: flex; align-items: center; gap: 8px; margin-bottom: 6px; }
        .badge { padding: 4px 10px; border-radius: 6px; font-size: 0.65rem; font-weight: 800; text-transform: uppercase; display: inline-flex; align-items: center; gap: 6px; }
        .badge-published { background: #dcfce7; color: #166534; }
        .badge-pending { background: #fef9c3; color: #854d0e; }
        .badge-students { background: #e0f2fe; color: #0369a1; }
        .package-title { margin: 0; font-size: 1.2rem; font-weight: 800; color: var(--text-main); }
        
        .action-buttons { display: flex; gap: 8px; }
        .btn-action { display: inline-flex; align-items: center; gap: 6px; padding: 10px 16px; border-radius: 8px; font-size: 0.75rem; font-weight: 700; text-decoration: none; transition: all 0.2s; }
        .btn-attendance { background: #fee2e2; color: #991b1b; }
        .btn-attendance:hover { background: #fca5a5; }
        .btn-homework { background: #e0e7ff; color: #3730a3; }
        .btn-homework:hover { background: #c7d2fe; }
        .btn-materials { background: #dcfce7; color: #166534; }
        .btn-materials:hover { background: #bbf7d0; }

        .details-strip { background: #fafafa; padding: 12px 32px; border-bottom: 1px solid var(--border-color); display: flex; gap: 24px; flex-wrap: wrap; font-size: 0.78rem; font-weight: 600; color: var(--text-muted); }
        .details-strip span { display: inline-flex; align-items: center; gap: 6px; }

        .package-body { padding: 24px 32px; }
        .package-layout-grid { display: grid; grid-template-columns: 1fr 1.2fr; gap: 32px; }
        @media(max-width: 768px) { .package-layout-grid { grid-template-columns: 1fr; } }

        .syllabus-block { border-left: 3px solid var(--accent); padding-left: 16px; }
        .block-title { margin: 0 0 8px 0; color: var(--text-muted); font-size: 0.7rem; font-weight: 800; text-transform: uppercase; letter-spacing: 0.5px; }
        .syllabus-text { font-size: 0.85rem; color: #475569; line-height: 1.6; margin: 0; }

        /* Colorful Data Grids */
        .gv-style-colorful { width: 100%; border-collapse: collapse; }
        .gv-style-colorful th { text-align: left; font-size: 0.65rem; color: var(--text-muted); padding: 8px 0; border-bottom: 2px solid #f1f5f9; font-weight: 800; letter-spacing: 0.5px; }
        .gv-style-colorful td { padding: 12px 0; font-size: 0.85rem; border-bottom: 1px solid #f8fafc; color: var(--text-main); }
        .time-slot { color: var(--accent); font-weight: 600; background: var(--accent-light); padding: 2px 8px; border-radius: 4px; display: inline-block; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-wrapper">
            
            <div class="smart-header">
                <div class="header-profile">
                    <asp:Image ID="imgTeacher" runat="server" CssClass="header-avatar" />
                    <div class="header-title">
                        <h3><asp:Literal ID="litTeacherName" runat="server" /></h3>
                        <span>ORION INSTRUCTOR PANEL</span>
                    </div>
                </div>
                <div class="brand-logo">iSMART PREMIUM</div>
            </div>

            <div class="flow-container">
                
                <div class="flow-card card-mode" style="border-top: 4px solid var(--step1);">
                    <span class="step-tag" style="background:var(--step1)">01. Mode</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblTasks" runat="server" AutoPostBack="true" OnSelectedIndexChanged="rblSelection_Changed" />
                    </div>
                    
                    <div class="setting-box">
                        <span class="setting-title">Session Type</span>
                        <asp:RadioButtonList ID="rblType" runat="server" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblType_SelectedIndexChanged">
                            <asp:ListItem Value="Individual" Selected="True">Individual</asp:ListItem>
                            <asp:ListItem Value="Group">Group</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:Panel ID="pnlGroupSet" runat="server" Visible="false" style="display:grid; grid-template-columns: 1fr 1fr; gap:8px; margin-top: 8px;">
                            <asp:TextBox ID="txtMin" runat="server" placeholder="Min" CssClass="smart-input-modern" Text="1" />
                            <asp:TextBox ID="txtMax" runat="server" placeholder="Max" CssClass="smart-input-modern" Text="10" />
                        </asp:Panel>
                    </div>
                    
                    <div class="setting-box">
                        <span class="setting-title">Location</span>
                        <asp:RadioButtonList ID="rblLocation" runat="server" RepeatDirection="Horizontal">
                            <asp:ListItem Value="1" Selected="True">In-Site</asp:ListItem>
                            <asp:ListItem Value="2">Online</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:TextBox ID="txtOnlineLink" runat="server" CssClass="smart-input-modern" placeholder="Meeting Link..." style="margin-top: 8px;" />
                    </div>

                    <div class="setting-box">
                        <span class="setting-title">Students Scope</span>
                        <asp:RadioButtonList ID="rblStudents" runat="server" RepeatDirection="Horizontal">
                            <asp:ListItem Value="1" Selected="True">OASIS</asp:ListItem>
                            <asp:ListItem Value="2">External</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:TextBox ID="TextBox1" runat="server" CssClass="smart-input-modern" placeholder="Access Scope details..." style="margin-top: 8px;" />
                    </div>
                </div>

                <div class="flow-card" style="border-top: 4px solid var(--step2);">
                    <span class="step-tag" style="background:var(--step2)">02. Timing</span>
                    <div class="setting-box" style="margin-top:12px;">
                        <span class="setting-title">Package Batch Slots</span>
                        <asp:RadioButtonList ID="rblPackage" runat="server" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblPackage_SelectedIndexChanged">
                            <asp:ListItem Value="1" Selected="True">1 Slot</asp:ListItem>
                            <asp:ListItem Value="4">4 Slots</asp:ListItem>
                            <asp:ListItem Value="8">8 Slots</asp:ListItem>
                        </asp:RadioButtonList>
                    </div>
                    <div class="scroll-area">
                        <asp:Repeater ID="rptSessions" runat="server">
                            <ItemTemplate>
                                <div style="background:#f8fafc; border:1px solid #e2e8f0; padding:12px; border-radius:12px; margin-bottom:12px;">
                                    <div style="font-weight:800; font-size:0.65rem; color:var(--step2); margin-bottom:8px;">SESSION #<%# Container.ItemIndex + 1 %></div>
                                    <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="smart-input-modern" style="margin-bottom:8px;" />
                                    <asp:DropDownList ID="ddlTime" runat="server" CssClass="smart-input-modern">
                                        <asp:ListItem Value="16:00">04:00 PM</asp:ListItem>
                                        <asp:ListItem Value="17:00">05:00 PM</asp:ListItem>
                                        <asp:ListItem Value="18:00">06:00 PM</asp:ListItem>
                                        <asp:ListItem Value="19:00">07:00 PM</asp:ListItem>
                                        <asp:ListItem Value="20:00">08:00 PM</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <div class="flow-card card-target" style="border-top: 4px solid var(--step3);">
                    <span class="step-tag" style="background:var(--step3)">03. Target</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblGrades" runat="server" AutoPostBack="true" OnSelectedIndexChanged="rblSelection_Changed" />
                    </div>
                </div>

                <div class="flow-card card-topic" style="border-top: 4px solid var(--step4);">
                    <span class="step-tag" style="background:var(--step4)">04. Topic</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblTopics" runat="server" />
                    </div>
                </div>
            </div>

            <div class="action-bar">
                <div class="setting-box" style="background: #fffbeb; border-color: #fef08a;">
                    <span class="setting-title" style="color:#b45309;">Session Description (Topic details)</span>
                    <asp:TextBox ID="txtTopicDesc" runat="server" TextMode="MultiLine" Rows="3" CssClass="smart-input-modern" placeholder="Provide detailed agenda notes for this class syllabus segment..." style="margin-top:8px;" />
                </div>
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;">
                    <asp:Panel ID="pnlStatus" runat="server" Visible="false" style="padding:12px 24px; border-radius:12px; flex-grow:1;">
                        <asp:Label ID="lblStatus" runat="server" Font-Bold="true" />
                    </asp:Panel>
                    <asp:Button ID="btnSave" runat="server" Text="Confirm & Save All Slots" CssClass="btn-publish" OnClick="btnSave_Click" />
                </div>
            </div>

            <asp:Repeater ID="rptPackages" runat="server" OnItemDataBound="rptPackages_ItemDataBound">
                <ItemTemplate>
                    <div class="package-card">
                        
                        <div class="package-header">
                            <div>
                                <div class="package-badge-container">
                                    <span class='badge <%# Eval("package_published").ToString() == "Published" ? "badge-published" : "badge-pending" %>'>
                                        <i class="fa-solid fa-circle-check"></i> <%# Eval("package_published") %>
                                    </span>
                                    <span class="badge badge-students">
                                        <i class="fa-solid fa-users"></i> <%# Eval("ParticipantCount") %> Students
                                    </span>
                                </div>
                                <h4 class="package-title"><%# Eval("Mat_name") %></h4>
                              
                            </div>
                            
                            <div class="action-buttons">
                                <a href='Platform_Teacher_attendance.aspx?pkg=<%# Eval("package_id") %>' target="_blank" class="btn-action btn-attendance">
                                    <i class="fa-solid fa-clipboard-list"></i> Attendance
                                </a>
                                <a href='Platform_Homework.aspx?pkg=<%# Eval("package_id") %>' target="_blank" class="btn-action btn-homework">
                                    <i class="fa-solid fa-book-open"></i> Homework
                                </a>
                                <a href='Platform_material.aspx?id=<%# Eval("Mat_no") %>&pkg=<%# Eval("package_id") %>' target="_blank" class="btn-action btn-materials">
                                    <i class="fa-solid fa-file-arrow-up"></i> Materials
                                </a>
                            </div>
                        </div>

                        <div class="details-strip">
                            <span><i class="fa-solid fa-tag" style="color: var(--step4);"></i> <%# Eval("topic_desc") %></span>
                            <span><i class="fa-solid <%# Eval("loc_id").ToString() == "2" ? "fa-video" : "fa-location-dot" %>" style="color: var(--step1);"></i> <%# Eval("loc_id").ToString() == "2" ? "ONLINE" : "IN-SITE" %></span>
                            <span><i class="fa-solid fa-users-rectangle" style="color: var(--step3);"></i> <%# Eval("session_type") %></span>
                                <span><i class="fa-solid fa-users-rectangle" style="color: var(--step3);"></i> <%# Eval("student_scope") %></span>
                        
                        </div>

                        <div class="package-body">
                            <div class="package-layout-grid">
                                
                                <div class="syllabus-block">
                                    <h5 class="block-title">Course Syllabus</h5>
                                    <p class="syllabus-text">
                                        <%# string.IsNullOrEmpty(Eval("Topic_details").ToString()) ? "No additional structure notes provided." : Eval("Topic_details") %>
                                    </p>
                                </div>

                                <div>
                                    <h5 class="block-title" style="color: var(--step2)">Session Schedule</h5>
                                    <asp:GridView ID="gvPackageSlots" runat="server" AutoGenerateColumns="False" 
                                        DataKeyNames="avail_id" OnRowDeleting="gvAvailability_RowDeleting" 
                                        CssClass="gv-style-colorful" GridLines="None" Width="100%">
                                        <Columns>
                                            <asp:BoundField DataField="avail_date" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" ItemStyle-Font-Bold="true" />
                                            <asp:TemplateField HeaderText="Time Window">
                                                <ItemTemplate>
                                                    <span class="time-slot"><%# Eval("start_time") %> - <%# Eval("end_time") %></span>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                            <asp:TemplateField ItemStyle-HorizontalAlign="Right">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="btnDel" runat="server" CommandName="Delete" 
                                                        OnClientClick="return confirm('Are you sure you want to drop this allocation slot?');" style="color:#ef4444; font-size: 1.1rem; transition: color 0.2s;">
                                                        <i class="fa-solid fa-trash-can"></i>
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                            </asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </div>

                            </div>
                        </div>

                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </form>
</body>
</html>
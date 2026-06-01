<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_StudentMain.aspx.cs" Inherits="Platform_StudentMain" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Smart Academy | Student Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root { 
            --primary: #4f46e5; --secondary: #ec4899; --success: #10b981; 
            --glass: rgba(255, 255, 255, 0.9); --text-main: #1e293b;
            --gcal-gray: #70757a; --gcal-line: #dadce0; --gcal-blue: #1a73e8;
        }

        body { margin: 0; background: #f8fafc; font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: var(--text-main); }
        
        /* Navigation */
        .top-nav { position: sticky; top: 20px; z-index: 1000; margin: 0 40px; background: var(--glass); backdrop-filter: blur(10px); border-radius: 20px; padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: 1px solid rgba(255,255,255,0.3); }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--primary); letter-spacing: -0.5px; }
        .grade-badge { background: #e0e7ff; color: #4338ca; padding: 4px 12px; border-radius: 20px; font-size: 0.8rem; font-weight: 700; margin-left: 10px; }

        .dashboard-container { max-width: 1100px; margin: 50px auto; padding: 0 20px; }

        /* Hero Section */
        .welcome-hero { display: flex; align-items: center; justify-content: space-between; background: white; border-radius: 30px; padding: 40px; margin-bottom: 40px; box-shadow: 0 10px 25px rgba(0,0,0,0.02); }
        .hero-text h1 { font-size: 2.2rem; margin: 0; }
        .hero-img img { width: 120px; height: 120px; border-radius: 50%; border: 4px solid #fff; box-shadow: 0 5px 15px rgba(0,0,0,0.1); }

        /* Section Titles */
        .section-title { font-size: 1.4rem; font-weight: 700; margin: 40px 0 20px; display: flex; align-items: center; gap: 12px; color: #334155; }

        /* Learning Track Cards */
        .cards-wrapper { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 25px; margin-bottom: 40px; }
        .edu-card { background: white; border-radius: 24px; overflow: hidden; border: 1px solid #e2e8f0; transition: 0.3s; position: relative; }
        .edu-card:hover { transform: translateY(-8px); box-shadow: 0 15px 30px rgba(0,0,0,0.08); }
        .card-visual { height: 140px; position: relative; }
        .card-badge { position: absolute; bottom: -20px; left: 30px; background: white; width: 50px; height: 50px; border-radius: 15px; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(0,0,0,0.1); font-size: 1.2rem; }
        .card-body { padding: 30px 25px 25px; }
        .card-body h3 { margin: 10px 0; font-size: 1.2rem; }
        .btn-glow { display: block; text-align: center; padding: 12px; border-radius: 12px; font-weight: 600; color: white !important; text-decoration: none; margin-top: 15px; font-size: 0.9rem; }
        .bg-p { background: var(--primary); } .bg-s { background: var(--success); } .bg-w { background: var(--secondary); }

        /* Google Calendar UI Section */
        .gcal-container { background: white; border: 1px solid var(--gcal-line); border-radius: 12px; overflow: hidden; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        .gcal-header { padding: 20px 30px; border-bottom: 1px solid var(--gcal-line); display: flex; align-items: center; }
        .gcal-day-box { text-align: center; margin-right: 30px; }
        .gcal-day-name { font-size: 0.75rem; font-weight: 600; color: var(--gcal-gray); text-transform: uppercase; display: block; }
        .gcal-day-num { font-size: 1.75rem; font-weight: 500; width: 45px; height: 45px; display: flex; align-items: center; justify-content: center; margin-top: 4px; }
        .today-circle { background: var(--gcal-blue); color: white; border-radius: 50%; }

        .gcal-grid { padding: 10px 0; }
        .gcal-row { display: flex; align-items: flex-start; padding: 8px 25px; position: relative; }
        .gcal-time { width: 70px; font-size: 0.8rem; color: var(--gcal-gray); text-align: right; padding-top: 12px; margin-right: 25px; font-weight: 500; }
        
        .gcal-event { 
            flex-grow: 1; background: #f1f3f4; border-radius: 8px; padding: 12px 20px; 
            display: flex; justify-content: space-between; align-items: center; 
            cursor: pointer; border-left: 4px solid var(--primary); transition: 0.2s;
        }
        .gcal-event:hover { background: #e8eaed; box-shadow: 0 1px 3px rgba(60,64,67,0.3); }
        .event-title { font-size: 0.95rem; font-weight: 600; color: #1f2937; margin: 0; }
        .event-meta { font-size: 0.8rem; color: #64748b; margin-top: 4px; display: flex; gap: 15px; }
        .event-meta i { color: #94a3b8; }
        
        .status-pill { font-size: 0.7rem; font-weight: 700; padding: 4px 10px; border-radius: 6px; text-transform: uppercase; }
        .pill-active { background: #dcfce7; color: #15803d; }
        .pill-cancelled { background: #fee2e2; color: #b91c1c; }

        .btn-rate-icon { color: #f59e0b; font-size: 1.2rem; text-decoration: none; transition: 0.2s; }
        .btn-rate-icon:hover { transform: scale(1.2); }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="top-nav">
            <div class="logo"><i class="fas fa-graduation-cap"></i> SMART ACADEMY&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                <asp:Label ID="lbl_source" runat="server"></asp:Label>
            </div>
            <div class="user-info">
                <strong>Hi, <asp:Literal ID="lblStudentName" runat="server" />!</strong> 
                <span class="grade-badge"><asp:Literal ID="lblGrade" runat="server" /></span>
            </div>
        </div>

        <div class="dashboard-container">
            <div class="welcome-hero">
                <div class="hero-text">
                    <h1>Ready to Level Up? 🌟</h1>
                    <p>Welcome back! You have upcoming sessions today. Check your schedule below.</p>
                </div>
                <div class="hero-img">
                    <asp:Image ID="imgStudent" runat="server" />
                </div>
            </div>

            <h2 class="section-title"><i class="fas fa-layer-group"></i> Learning Tracks</h2>
            <div class="cards-wrapper">
                <asp:Repeater ID="rptTasks" runat="server">
                    <ItemTemplate>
                        <div class="edu-card">
                            <div class="card-visual" style='<%# "background: url(" + ResolveUrl("~/" + Eval("task_image")) + ") center/cover;" %>'>
                                <div class="card-badge" style='<%# "color:" + GetIconColor(Container.ItemIndex) %>'>
                                    <i class='<%# GetIcon(Eval("task_name").ToString()) %>'></i>
                                </div>
                            </div>
                            <div class="card-body">
                                <h3><%# Eval("task_name") %></h3>
                                <p style="font-size: 0.85rem; color: #64748b; line-height: 1.5;"><%# Eval("task_desc") %></p>
                                <asp:LinkButton ID="btnTask" runat="server" Text="Explore Section" CssClass='<%# GetButtonClass(Container.ItemIndex) %>' 
                                    OnClientClick='<%# string.Format("window.open(\"Platform_details.aspx?Main_task={0}\", \"_blank\"); return false;", Eval("Main_task")) %>'>
                                </asp:LinkButton>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <h2 class="section-title"><i class="fas fa-book-reader"></i> My Registered Courses</h2>
        <div class="cards-wrapper">
    <asp:Repeater ID="rptRegisteredCourses" runat="server">
        <ItemTemplate>
            <div class="edu-card" style="border-top: 4px solid var(--primary);">
                <div class="card-body" style="padding-top: 20px;">
                    <span class="status-pill pill-active" style="background:#dcfce7; color:#15803d;">Enrolled</span>
                    
                    <h3 style="margin-top: 15px;"><%# Eval("Mat_name") %></h3>
                    
                    <p style="font-size: 0.8rem; color: #64748b; margin-bottom: 5px;">
                        <i class="fas fa-chalkboard-teacher"></i> <strong><%# Eval("emp_name") %></strong>
                    </p>
                    <p style="font-size: 0.8rem; color: #64748b;">
                        <i class="fas fa-bookmark"></i> <%# Eval("topic_desc") %>
                    </p>

                    <asp:HyperLink runat="server" CssClass="btn-glow bg-p" 
                        NavigateUrl='<%# "Platform_Stdmaterial.aspx?id=" + Eval("Mat_no") %>' 
                        Style="margin-bottom: 10px;">View Materials</asp:HyperLink>

             <div style="display: flex; gap: 10px; margin-top: 10px;">
    <%-- Start Button: Now Green --%>
    <asp:HyperLink runat="server" 
        ID="lnkStart"
        CssClass="status-pill" 
        Visible='<%# Eval("Online_Link") != DBNull.Value && !string.IsNullOrEmpty(Convert.ToString(Eval("Online_Link"))) %>'
        NavigateUrl='<%# Eval("Online_Link") %>' 
        Target="_blank"
        Style="background:#10b981; color:white; text-decoration:none; flex: 1; text-align:center; padding: 8px 0; font-weight: bold;">
        <i class="fas fa-play-circle"></i> Start
    </asp:HyperLink>

    <%-- Rate Button --%>
    <asp:HyperLink runat="server" 
        CssClass="status-pill" 
        NavigateUrl='<%# "RateSession.aspx?id=" + Eval("booking_id") %>'
        Style="background:#f59e0b; color:white; text-decoration:none; flex: 1; text-align:center; padding: 8px 0; font-weight: bold;">
        <i class="fas fa-star"></i> Rate
    </asp:HyperLink>
</div>
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>
</div>


    <div class="gcal-viewport">


    <div class="gcal-grid-container">
        <div class="gcal-grid-lines">
            <%# Eval("task_name") %>
                <div class="grid-line"></div>
            <%# Eval("task_desc") %>
        </div>

        <asp:Repeater ID="rptCalendar" runat="server">
            <ItemTemplate>
                <div class="gcal-event-chip" style='<%# "border-left: 4px solid " + GetIconColor(Container.ItemIndex) %>'>
                    <div class="gcal-chip-content">
                        <div class="chip-time">
                            <%# Eval("booking_date", "{0:HH:mm}") %> - <%# Eval("session_type") %>
                        </div>
                        <div class="chip-title"><%# Eval("topic_desc") %></div>
                        <div class="chip-meta">
                            <span><i class="far fa-user-circle"></i> <%# Eval("emp_name") %></span>
                            <span class="chip-subject"><%# Eval("Mat_name") %></span>
                        </div>
                    </div>
                    <div class="chip-actions">
                         <span class='<%# "status-dot " + (Eval("booking_status").ToString() == "1" ? "dot-active" : "dot-cancelled") %>'></span>
                         <asp:HyperLink runat="server" NavigateUrl='<%# "RateSession.aspx?id=" + Eval("booking_id") %>' 
                            CssClass="chip-rate">
                            <i class="fas fa-star"></i>
                        </asp:HyperLink>
                    </div>
                </div>
            </ItemTemplate>

        </asp:Repeater>
    </div>

    </form>
</body>
</html>
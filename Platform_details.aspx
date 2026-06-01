<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_details.aspx.cs" Inherits="Platform_details" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartKids | Learning Portal</title> 
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Fredoka:wght@400;600;700&family=Poppins:wght@400;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        :root { --red: #ff4757; --green: #2ed573; --blue: #1e90ff; --yellow: #ffa502; --purple: #9c88ff; --dark: #2f3542; --sky: #f0f7ff; --accent: #4f46e5; }
        
        body, input, select, button, .filter-input, .price-tag span { 
            font-family: 'Poppins', sans-serif; 
            color: var(--dark);
        }

        body { background: var(--sky); margin: 0; font-size: 0.9rem; }
        
        .hero-section { background: linear-gradient(135deg, #1e90ff, #9c88ff), url('https://www.transparenttextures.com/patterns/kids-icons.png'); padding: 35px 5%; color: white; text-align: center; border-bottom: 6px solid var(--yellow); border-radius: 0 0 40px 40px; box-shadow: 0 10px 30px rgba(30,144,255,0.2); }
        .logo-container { display: flex; justify-content: space-between; align-items: center; max-width: 1200px; margin: 0 auto 15px; }
        
        .brand-logo, h1, .month-divider, .btn-book { font-family: 'Fredoka', sans-serif; }

        .brand-logo { background: white; padding: 8px 20px; border-radius: 12px; font-weight: 700; color: var(--blue); box-shadow: 4px 4px 0px var(--dark); }
        .student-chip { background: rgba(255, 255, 255, 0.2); padding: 6px 15px; border-radius: 50px; display: flex; align-items: center; gap: 10px; border: 2px solid white; backdrop-filter: blur(5px); }
        .student-chip img { width: 32px; height: 32px; border-radius: 50%; border: 2px solid white; }

        .filter-section { max-width: 1200px; margin: -35px auto 20px; padding: 25px; display: flex; gap: 20px; flex-wrap: wrap; background: white; border-radius: 25px; box-shadow: 0 15px 35px rgba(0,0,0,0.1); position: relative; z-index: 10; }
        .filter-input { width: 100%; padding: 12px; border-radius: 14px; border: 2.5px solid #f1f5f9; font-weight: 700; background: #f8fafc; color: var(--blue); }

        .container { padding: 40px 5%; max-width: 1200px; margin: 0 auto; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 30px; }

        .card { background: white; border-radius: 30px; padding: 25px; position: relative; transition: 0.3s; border: 3px solid #eee; display: flex; flex-direction: column; height: 580px; } /* Fixed Height to keep grid uniform */
        .card:nth-child(4n+1) { border-color: var(--yellow); }
        .card:nth-child(4n+2) { border-color: var(--blue); }
        .card:nth-child(4n+3) { border-color: var(--purple); }
        .card:nth-child(4n+4) { border-color: var(--red); }
        
        .loc-badge { position: absolute; top: -18px; left: 25px; padding: 8px 18px; border-radius: 15px; color: white; font-size: 0.8rem; font-weight: 800; z-index: 5; border: 3px solid white; font-family: 'Fredoka'; }
        .loc-site { background: #00b894; } .loc-online { background: #6c5ce7; }

        .price-tag { position: absolute; top: 15px; right: 20px; text-align: right; background: #fffbeb; padding: 8px 12px; border-radius: 15px; border: 2px solid var(--yellow); }
        .price-val { color: #b45309; font-weight: 800; font-size: 0.95rem; display: block; }
        .price-sub { color: #d97706; font-weight: 800; font-size: 0.8rem; display: block; opacity: 0.8; }

        .teacher-box { display: flex; align-items: center; gap: 15px; margin: 30px 0 10px; }
        .teacher-box img { width: 60px; height: 60px; border-radius: 50%; border: 3px solid var(--sky); object-fit: cover; }
        
        .content-box { background: #f8fafc; padding: 15px; border-radius: 22px; margin-bottom: 10px; border: 1px solid #f1f5f9; }
        .subject-line { font-weight: 800; color: var(--accent); font-size: 0.8rem; margin-bottom: 5px; }

        .availability-row { display: flex; justify-content: space-between; align-items: center; margin: 8px 0; padding: 8px 12px; background: white; border-radius: 12px; border: 2px dashed #e2e8f0; }
        .availability-text { font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; }
        .seat-badge { background: #ecfdf5; border: 2px solid var(--green); padding: 3px 10px; border-radius: 10px; display: flex; align-items: center; gap: 5px; }
        .seat-num { font-size: 1rem; font-weight: 800; color: var(--green); }
        .seat-full { background: #fef2f2; border-color: var(--red); }
        .seat-full .seat-num { color: var(--red); }

        .topic-bubble { background: white; padding: 10px 12px; border-radius: 12px; box-shadow: inset 4px 0 0 var(--red); font-size: 0.85rem; font-weight: 700; margin: 8px 0; border: 1px solid #eee; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

        /* --- SESSIONS SCROLL AREA --- */
        .session-scroll-container { 
            flex-grow: 1; 
            overflow-y: auto; 
            margin-bottom: 15px; 
            padding-right: 5px;
            max-height: 150px; /* Limits the height */
        }
        /* Custom scrollbar for a cleaner look */
        .session-scroll-container::-webkit-scrollbar { width: 5px; }
        .session-scroll-container::-webkit-scrollbar-track { background: #f1f1f1; border-radius: 10px; }
        .session-scroll-container::-webkit-scrollbar-thumb { background: #ccc; border-radius: 10px; }

        .session-item { display: flex; justify-content: space-between; background: white; margin-bottom: 6px; padding: 8px 12px; border-radius: 10px; font-size: 0.75rem; border: 1px solid #f1f5f9; font-weight: 700; }
        
        .see-more-hint { text-align: center; font-size: 0.65rem; color: #94a3b8; font-weight: 700; margin-bottom: 5px; text-transform: uppercase; }

        .btn-book { width: 100%; padding: 15px; background: var(--green); color: white; border: none; border-radius: 20px; font-weight: 700; font-size: 1rem; cursor: pointer; box-shadow: 0 5px 0px #1b914f; text-transform: uppercase; transition: 0.2s; }
        .btn-book:hover { background: #26c467; }
        .btn-book:active:not([disabled]) { transform: translateY(4px); box-shadow: 0 1px 0px #1b914f; }
        .btn-book[disabled] { background: #cbd5e1; box-shadow: 0 5px 0px #94a3b8; cursor: not-allowed; }

        .month-divider { grid-column: 1 / -1; margin: 40px 0 20px; font-weight: 700; font-size: 2rem; color: var(--purple); border-left: 10px solid var(--purple); padding-left: 20px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="hero-section">
            <div class="logo-container">
                <div class="brand-logo">🚀 SMARTKIDS</div>
                <div class="student-chip">
                    <asp:Image ID="imgStudentHeader" runat="server" />
                    <span style="font-weight: 700;">Hi, <asp:Literal ID="litStudentName" runat="server" />!</span>
                    <asp:LinkButton ID="btnLogout" runat="server" OnClick="Logout_Click" style="color:white; margin-left:10px;"><i class="fa fa-sign-out-alt"></i></asp:LinkButton>
                </div>
            </div>
            <h1 style="font-size: 2.5rem; margin-top: 10px;"><asp:Literal ID="litTaskNameLarge" runat="server" /></h1>
            <p style="font-weight: 600; opacity: 0.9;">Grade: <asp:Literal ID="litStudentGrade" runat="server" /> • Discover your next adventure!</p>
        </div>

        <div class="filter-section">
            <div class="filter-group">
                <asp:DropDownList ID="ddlTeacher" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="filter-input"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <asp:DropDownList ID="ddlSubject" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="filter-input"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <asp:DropDownList ID="ddlLocation" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="filter-input">
                    <asp:ListItem Text="🌍 All Locations" Value=""></asp:ListItem>
                    <asp:ListItem Text="Campus 🏫" Value="1"></asp:ListItem>
                    <asp:ListItem Text="Online 💻" Value="2"></asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <div class="container">
            <div class="grid">
                <asp:Repeater ID="rptSlots" runat="server" OnItemDataBound="rptSlots_ItemDataBound">
                    <ItemTemplate>
                        <%# GetMonthHeader(Eval("StartDate")) %>
                        <div class="card">
                            <div class="loc-badge <%# Eval("loc_id").ToString() == "1" ? "loc-site" : "loc-online" %>">
                                <i class='fa <%# Eval("loc_id").ToString() == "1" ? "fa-school" : "fa-laptop" %>'></i>
                                <%# Eval("loc_id").ToString() == "1" ? "Campus" : "Online" %>
                            </div>

                            <div class="price-tag">
                                <span class="price-val"><%# Eval("Package_price_LE") %> LE</span>
                                <span class="price-val"><%# Eval("Package_price_dollar") %> $</span>
                            </div>

                            <div class="teacher-box">
                                <img src='<%# ResolveUrl("~/" + Eval("emp_pic").ToString().Replace("\\", "/")) %>' onerror="this.src='https://ui-avatars.com/api/?name=Teacher&background=random';" />
                                <div class="teacher-info">
                                    <div style="font-weight:800; font-size: 1rem; color: var(--dark);"><%# Eval("emp_name") %></div>
                                    <span style="font-size:0.7rem; color:var(--blue); font-weight:700;"><i class="fa fa-globe"></i> <%# Eval("NationalityDescriptionFR") %></span>
                                </div>
                            </div>

                            <div class="content-box">
                                <div class="subject-line">
                                    <i class="fa fa-star" style="color: var(--yellow);"></i> <%# Eval("TASK") %>
                                </div>
                                
                                <div class="topic-bubble" title='<%# Eval("mat_name") %>'><%# Eval("mat_name") %></div>

                                <div class="availability-row">
                                    <span class="availability-text">Seats left</span>
                                    <div class='seat-badge <%# Convert.ToInt32(Eval("BookedCount")) >= Convert.ToInt32(Eval("max_students")) ? "seat-full" : "" %>'>
                                        <i class="fa fa-user-plus"></i>
                                        <span class="seat-num"><%# Convert.ToInt32(Eval("max_students")) - Convert.ToInt32(Eval("BookedCount")) %></span>
                                        <span style="font-size:0.65rem; color:#94a3b8; font-weight: 800;">/<%# Eval("max_students") %></span>
                                    </div>
                                </div>
                            </div>

                            <div class="see-more-hint"><i class="fa fa-chevron-down"></i> Scroll sessions</div>
                            <div class="session-scroll-container">
                                <asp:Repeater ID="rptSessionList" runat="server">
                                    <ItemTemplate>
                                        <div class="session-item">
                                            <span><i class="fa fa-calendar-check" style="color: var(--blue);"></i> <%# Eval("avail_date", "{0:ddd, MMM dd}") %></span>
                                            <span style="color:var(--purple)"><%# Eval("start_time") %></span>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>

                            <asp:Button ID="btnReserve" runat="server" Text="Register Now! 🚀" CssClass="btn-book" 
                                OnClick="Reserve_Click" CommandArgument='<%# Eval("package_id") %>' />
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </form>
</body>
</html>
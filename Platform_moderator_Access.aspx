<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_moderator_Access.aspx.cs" Inherits="Platform_moderator_Access" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Session Audit | Moderator View</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap" rel="stylesheet" />
    <style>
        body { background: #f1f5f9; font-family: 'Poppins', sans-serif; margin: 0; padding: 20px; color: #1e293b; }
        .container { max-width: 900px; margin: 0 auto; }
        
        /* Banner */
        .mod-banner { 
            background: linear-gradient(135deg, #1e293b, #4f46e5); 
            color: white; padding: 30px; border-radius: 24px; 
            margin-bottom: 25px; display: flex; align-items: center; justify-content: space-between;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.1);
        }

        /* Filter Section */
        .filter-card {
            background: white; padding: 20px; border-radius: 20px; margin-bottom: 25px;
            display: flex; gap: 15px; align-items: flex-end; flex-wrap: wrap;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }
        .filter-group { display: flex; flex-direction: column; gap: 5px; }
        .filter-group label { font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase; }
        .form-input { padding: 10px; border-radius: 10px; border: 1px solid #e2e8f0; font-family: inherit; background: #f8fafc; outline: none; }
        .form-input:focus { border-color: #4f46e5; background: #fff; }

        /* Agenda Items */
        .agenda-card {
            display: flex; align-items: center; background: white; padding: 20px;
            margin-bottom: 15px; border-radius: 20px; border-left: 6px solid #4f46e5;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05); transition: transform 0.2s;
        }
        .agenda-card:hover { transform: scale(1.01); }
        .border-0 { border-left-color: #4f46e5; }
        .border-1 { border-left-color: #f43f5e; }
        .border-2 { border-left-color: #10b981; }
        .border-3 { border-left-color: #f59e0b; }

        .date-badge {
            background: #f1f5f9; min-width: 70px; height: 70px; border-radius: 16px;
            display: flex; flex-direction: column; align-items: center; justify-content: center; border: 1px solid #e2e8f0;
        }
        .date-badge .day { font-size: 1.5rem; font-weight: 800; color: #1e293b; line-height: 1; }

        /* Status & Buttons */
        .status-tag { padding: 6px 12px; border-radius: 20px; font-size: 0.7rem; font-weight: 800; text-transform: uppercase; }
        .active-tag { background: #dcfce7; color: #15803d; }
        .cancel-tag { background: #fee2e2; color: #b91c1c; }
        
        .btn-apply { background: #1e293b; color: white; padding: 10px 25px; border-radius: 12px; font-weight: 600; border: none; cursor: pointer; }
        .btn-join { background: #4f46e5; color: white !important; padding: 10px 18px; border-radius: 12px; text-decoration: none; font-size: 0.85rem; font-weight: 600; }
        .btn-audit { background: #f59e0b; color: white !important; padding: 10px 18px; border-radius: 12px; text-decoration: none; font-size: 0.85rem; font-weight: 600; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="mod-banner">
                <div>
                    <h1 style="margin:0; font-size: 1.5rem;"><i class="fa fa-user-shield"></i> Session Audit Mode</h1>
                    <p style="margin:5px 0 0; opacity: 0.8;">Verifying quality standards for Student ID: <asp:Literal ID="litStudentID" runat="server" /></p>
                </div>
                <i class="fa fa-chart-line fa-2x" style="opacity: 0.3;"></i>
            </div>

            <div class="filter-card">
                <div class="filter-group">
                    <label>Teacher</label>
                    <asp:DropDownList ID="ddlTeacher" runat="server" CssClass="form-input" min-width="180px"></asp:DropDownList>
                </div>
                <div class="filter-group">
                    <label>Type</label>
                    <asp:DropDownList ID="ddlLocation" runat="server" CssClass="form-input">
                        <asp:ListItem Text="All Sessions" Value="0" />
                        <asp:ListItem Text="On-site" Value="1" />
                        <asp:ListItem Text="Online" Value="2" />
                    </asp:DropDownList>
                </div>
                <div class="filter-group">
                    <label>Starting From</label>
                    <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="form-input"></asp:TextBox>
                </div>
                <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn-apply" OnClick="btnFilter_Click" />
                <asp:LinkButton ID="btnReset" runat="server" OnClick="btnReset_Click" Style="color: #64748b; font-size: 0.8rem; margin-left: 10px;">Reset Filters</asp:LinkButton>
            </div>

            <asp:Repeater ID="rptCalendar" runat="server">
                <ItemTemplate>
                    <div class='<%# "agenda-card border-" + (Container.ItemIndex % 4) %>'>
                        <div class="date-badge">
                            <span style="font-size: 0.65rem; color: #64748b; font-weight: 800; text-transform: uppercase;"><%# Eval("avail_date", "{0:MMM}") %></span>
                            <span class="day"><%# Eval("avail_date", "{0:dd}") %></span>
                        </div>

                        <div style="flex-grow:1; margin-left: 20px;">
                            <h4 style="margin:0; color: #1e293b;"><%# Eval("FullTaskName") %></h4>
                            <div style="font-size:0.85rem; color:#64748b; margin-top: 5px;">
                                <i class="fa fa-book-open" style="color: #4f46e5;"></i> <%# Eval("Mat_name") %> 
                                <span style="margin:0 10px; color: #e2e8f0;">|</span>
                                <i class="fa fa-location-arrow"></i> <%# Eval("LocationName") %>
                            </div>
                            <div style="display:flex; align-items:center; margin-top:12px;">
                                <img src='<%# !string.IsNullOrEmpty(Eval("emp_pic").ToString()) ? ResolveUrl("~/" + Eval("emp_pic")) : "https://ui-avatars.com/api/?background=4f46e5&color=fff&name=" + Eval("emp_name") %>' style="width:35px; height:35px; border-radius:50%; margin-right:10px; border: 2px solid white; box-shadow: 0 2px 4px rgba(0,0,0,0.1);" />
                                <span style="font-size:0.9rem; font-weight: 600;"><%# Eval("emp_name") %></span>
                                <span style="margin-left: 10px; color: #4f46e5; font-weight: 800;"><%# Eval("start_time") %> - <%# Eval("end_time") %></span>
                            </div>
                        </div>

                        <div style="text-align: right; min-width: 150px;">
                            <div style="margin-bottom: 15px;">
                                <span class='<%# "status-tag " + (Eval("StatusName").ToString() == "Active" ? "active-tag" : "cancel-tag") %>'>
                                    <%# Eval("StatusName") %>
                                </span>
                            </div>
                            <div style="display: flex; gap: 8px; justify-content: flex-end;">
                                <asp:HyperLink runat="server" 
                                    NavigateUrl='<%# Eval("Online_Link") %>' 
                                    Visible='<%# Eval("LocationName").ToString() == "Online" && Eval("StatusName").ToString() == "Active" %>'
                                    Target="_blank" CssClass="btn-join">
                                    <i class="fa fa-video"></i> Join
                                </asp:HyperLink>

                                <asp:HyperLink runat="server" NavigateUrl='<%# "RateSession.aspx?id=" + Eval("booking_id") %>' CssClass="btn-audit">
                                    <i class="fa fa-star"></i> Audit
                                </asp:HyperLink>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </form>
</body>
</html>
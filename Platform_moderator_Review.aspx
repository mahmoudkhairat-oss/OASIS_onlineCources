<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_moderator_Review.aspx.cs" Inherits="Platform_moderator_Review" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Moderator Review & Calendar | Orion Platform</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@6.1.8/index.global.min.js"></script>

    <style>
        :root { --primary: #4f46e5; --navy: #1e293b; --bg-page: #f1f5f9; --amber: #f59e0b; --emerald: #10b981; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background-color: var(--bg-page); margin: 0; padding: 20px; }
        .container { max-width: 1400px; margin: 0 auto; }
        
        .mod-header { 
            background: linear-gradient(135deg, var(--navy) 0%, var(--primary) 100%); 
            padding: 30px; border-radius: 20px; color: white; margin-bottom: 25px;
            display: flex; justify-content: space-between; align-items: center;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.1); border-bottom: 5px solid var(--amber);
        }

        #calendar-container { background: white; padding: 25px; border-radius: 24px; margin-bottom: 40px; border: 1px solid #e2e8f0; }
        .fc-event-pending { background-color: var(--amber) !important; border: none !important; cursor: pointer; }
        .fc-event-published { background-color: var(--emerald) !important; border: none !important; cursor: pointer; }

        .package-card { background: white; border-radius: 20px; padding: 25px; margin-bottom: 25px; border: 1px solid #e2e8f0; transition: 0.3s; }
        .package-card:hover { border-color: var(--primary); box-shadow: 0 10px 20px rgba(0,0,0,0.05); }
        
        .package-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 15px; border-bottom: 1px solid #f1f5f9; }
        .badge-level { background: #e0e7ff; color: #4338ca; padding: 4px 10px; border-radius: 6px; font-size: 0.75rem; font-weight: 700; }
        .badge-grade { background: #f5f3ff; color: #7e22ce; padding: 4px 10px; border-radius: 6px; font-size: 0.75rem; font-weight: 700; }
        .price-tag { background: #fffbeb; color: #b45309; padding: 6px 12px; border-radius: 8px; font-weight: 800; font-size: 0.85rem; }

        .btn-approve { background: var(--navy); color: white; padding: 12px 24px; border-radius: 12px; font-weight: 700; text-decoration: none; font-size: 0.85rem; display: inline-flex; align-items: center; gap: 8px; }
        .btn-approve:hover { background: var(--emerald); }
        .btn-revert { background: #fff1f2; color: #e11d48; padding: 10px 20px; border-radius: 12px; font-weight: 700; text-decoration: none; font-size: 0.8rem; }
        .status-badge-live { color: var(--emerald); font-weight: 800; border: 2px solid #dcfce7; padding: 6px 18px; border-radius: 12px; background: #f0fdf4; }

        .gv-sessions { width: 100%; border-collapse: collapse; margin-top: 15px; }
        .gv-sessions th { text-align: left; font-size: 0.75rem; color: #64748b; padding: 10px; background: #f8fafc; }
        .gv-sessions td { padding: 12px; border-bottom: 1px solid #f1f5f9; font-size: 0.9rem; }
        
        .alert { padding: 15px 25px; border-radius: 12px; font-weight: 700; display: block; border-left: 5px solid; margin-bottom: 20px; }
        .alert-success { background: #dcfce7; color: #166534; border-color: var(--emerald); }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="mod-header">
                <div>
                    <h1 style="margin:0;">Moderator Control Center</h1>
                    <p style="margin:5px 0 0 0; opacity:0.8;">Visual scheduling & publication management</p>
                </div>
                <asp:Label ID="lblStatus" runat="server" CssClass="alert" Visible="false" />
            </div>

            <div id="calendar-container">
                <div style="margin-bottom: 15px; display: flex; gap: 20px; font-size: 0.85rem; font-weight: 700;">
                    <span><i class="fa-solid fa-circle" style="color:var(--amber)"></i> Pending Package</span>
                    <span><i class="fa-solid fa-circle" style="color:var(--emerald)"></i> Published Live</span>
                </div>
                <div id="calendar"></div>
            </div>

            <asp:Repeater ID="rptPackages" runat="server" OnItemCommand="rptPackages_ItemCommand" OnItemDataBound="rptPackages_ItemDataBound">
                <ItemTemplate>
                    <div id='pkg_<%# Eval("package_id") %>'>
                        <asp:Panel ID="pnlPackageCard" runat="server" CssClass="package-card">
                            <div class="package-header">
                                <div>
                                    <h2 style="margin: 0; color: var(--navy); font-weight:800;">
                                        <%# Eval("Mat_name") %> <small style="color:#94a3b8; font-weight:400;">#<%# Eval("package_id") %></small>
                                    </h2>
                                    <div style="margin-top: 10px; display: flex; gap: 10px; align-items: center; flex-wrap: wrap;">
                                        <span class="badge-level"><%# Eval("Mat_level") %></span>
                                        <span class="badge-grade"><%# Eval("grade_desc") %></span>
                                        <span style="font-weight:700; color:#475569"><i class="fa-solid fa-user-tie"></i> <%# Eval("emp_name") %></span>
                                        <span class="price-tag"><i class="fa-solid fa-tags"></i> <%# Eval("Package_price_LE") %> LE / <%# Eval("Package_price_dollar") %> $</span>
                                    </div>
                                </div>
                                <div style="display:flex; gap:10px; align-items:center;">
                                    <asp:LinkButton ID="btnRevert" runat="server" Visible='<%# Eval("package_published").ToString() == "Published" %>'
                                        CommandName="Revert" CommandArgument='<%# Eval("package_id") %>' CssClass="btn-revert">Revert</asp:LinkButton>
                                    <asp:LinkButton ID="btnPublish" runat="server" Visible='<%# Eval("package_published").ToString() != "Published" %>'
                                        CommandName="Approve" CommandArgument='<%# Eval("package_id") %>' CssClass="btn-approve">
                                        <i class="fa-solid fa-check"></i> Approve & Publish
                                    </asp:LinkButton>
                                    <asp:Label runat="server" ID="lblLive" Visible='<%# Eval("package_published").ToString() == "Published" %>' CssClass="status-badge-live">LIVE</asp:Label>
                                </div>
                            </div>

                            <asp:GridView ID="gvSessions" runat="server" AutoGenerateColumns="false" CssClass="gv-sessions" GridLines="None" DataSource='<%# GetSessionDates(Eval("package_id")) %>'>
                                <Columns>
                                    <asp:BoundField DataField="avail_date" HeaderText="Session Date" DataFormatString="{0:dd MMM yyyy}" />
                                    <asp:BoundField DataField="start_time" HeaderText="Start" />
                                    <asp:BoundField DataField="end_time" HeaderText="End" />
                             
                                </Columns>
                            </asp:GridView>
                        </asp:Panel>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </form>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            var calendarEl = document.getElementById('calendar');
            var calendar = new FullCalendar.Calendar(calendarEl, {
                initialView: 'dayGridMonth',
                headerToolbar: { left: 'prev,next today', center: 'title', right: 'dayGridMonth,timeGridWeek' },
                events: function(fetchInfo, successCallback, failureCallback) {
                    fetch('Platform_moderator_Review.aspx/GetCalendarEvents', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' }
                    })
                    .then(response => response.json())
                    .then(data => { successCallback(JSON.parse(data.d)); });
        },
            eventClick: function(info) {
                var element = document.getElementById('pkg_' + info.event.id);
                if(element) {
                    element.scrollIntoView({ behavior: "smooth", block: "center" });
                    element.style.backgroundColor = "#fff9c4"; 
                    setTimeout(() => { element.style.backgroundColor = "white"; }, 1500);
            }
        }
        });
        calendar.render();
        });
    </script>
</body>
</html>
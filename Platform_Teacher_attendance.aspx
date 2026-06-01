<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_Teacher_attendance.aspx.cs" Inherits="Platform_Teacher_attendance" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Attendance Registry | Orion</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f8fafc; padding: 20px; color: #1e293b; }
        .container { max-width: 1000px; margin: 0 auto; }
        
        .page-header { background: #3b82f6; color: white; padding: 30px; border-radius: 20px; margin-bottom: 25px; box-shadow: 0 10px 15px -3px rgba(59, 130, 246, 0.2); }
        .control-panel { background: #fefce8; border: 2px solid #eab308; padding: 20px; border-radius: 20px; margin-bottom: 25px; display: flex; align-items: center; gap: 20px; }
        
        .student-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 15px; margin-bottom: 100px; min-height: 200px; }
        .student-card { background: white; border: 1px solid #e2e8f0; padding: 15px; border-radius: 15px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }

        .rbl-toggle td { padding: 0 5px; }
        .rbl-toggle input[type="radio"] { display: none; }
        .rbl-toggle label { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 0.7rem; font-weight: 800; cursor: pointer; transition: 0.2s; text-transform: uppercase; border: 1px solid transparent; }

        /* Status Colors */
        .rbl-toggle input[value="0"] + label { background: #fee2e2; color: #dc2626; border-color: #fecaca; }
        .rbl-toggle input[value="0"]:checked + label { background: #ef4444; color: white; border-color: #dc2626; }
        .rbl-toggle input[value="1"] + label { background: #dcfce7; color: #16a34a; border-color: #bbf7d0; }
        .rbl-toggle input[value="1"]:checked + label { background: #22c55e; color: white; border-color: #16a34a; }
        
        .save-bar { position: fixed; bottom: 20px; left: 50%; transform: translateX(-50%); background: white; padding: 15px 40px; border-radius: 50px; box-shadow: 0 10px 25px rgba(0,0,0,0.2); border: 2px solid #3b82f6; z-index: 100; display: <%= rptStudents.Items.Count > 0 ? "block" : "none" %>; }
        .btn-save { background: #3b82f6; color: white; border: none; padding: 12px 30px; border-radius: 12px; font-weight: 800; cursor: pointer; transition: 0.3s; }
        
        .empty-state { text-align: center; padding: 50px; color: #94a3b8; grid-column: 1 / -1; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="page-header">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <div>
                        <h2 style="margin:0;"><i class="fa-solid fa-clipboard-user"></i> Attendance Registry</h2>
                        <p style="margin:5px 0 0 0; opacity:0.9; font-weight:600;">
                            <asp:Literal ID="litCourseName" runat="server" /> 
                            <span style="margin-left:15px; background:rgba(255,255,255,0.2); padding:2px 10px; border-radius:5px;">PKG ID: <asp:Literal ID="litPkgID" runat="server" /></span>
                        </p>
                    </div>
                    <a href="Platform_TeacherAvailability.aspx" style="color:white; text-decoration:none; font-weight:800;"><i class="fa-solid fa-circle-arrow-left"></i> BACK</a>
                </div>
            </div>

            <div class="control-panel">
                <div style="flex-grow:1;">
                    <label style="font-weight:800; color:#854d0e; font-size:0.75rem; display:block; margin-bottom:5px;">1. SELECT SESSION DATE</label>
                    <asp:DropDownList ID="ddlSessions" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSessions_SelectedIndexChanged"
                        style="width:100%; padding:12px; border-radius:12px; border:2px solid #eab308; font-weight:700; color:#854d0e; cursor:pointer;">
                    </asp:DropDownList>
                </div>
                <div style="text-align:right; min-width:120px;">
                    <span style="display:block; font-size:0.65rem; font-weight:800; color:#854d0e;">STUDENTS</span>
                    <span style="font-size:1.8rem; font-weight:900; color:#eab308;"><asp:Literal ID="litCount" runat="server" Text="0" /></span>
                </div>
            </div>

            <div class="student-grid">
                <asp:Repeater ID="rptStudents" runat="server">
                    <ItemTemplate>
                        <div class="student-card">
                            <div style="display:flex; align-items:center; gap:12px;">
                                <div style="width:45px; height:45px; background:#eff6ff; border-radius:12px; display:flex; align-items:center; justify-content:center; color:#3b82f6; font-weight:800;">
                                    <%# Container.ItemIndex + 1 %>
                                </div>
                                <div>
                                    <div style="font-weight:800; font-size:0.95rem; color:#0f172a;"><%# Eval("emp_name") %></div>
                                    <div style="font-size:0.7rem; color:#64748b; font-weight:600;">STD: <%# Eval("std_id") %></div>
                                </div>
                            </div>
                            <asp:HiddenField ID="hdnBookingID" runat="server" Value='<%# Eval("booking_id") %>' />
                            <asp:RadioButtonList ID="rblAttendance" runat="server" RepeatDirection="Horizontal" CssClass="rbl-toggle">
                                <asp:ListItem Value="1" Selected="True">Present</asp:ListItem>
                                <asp:ListItem Value="0">Absent</asp:ListItem>
                            </asp:RadioButtonList>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate>
                        <%# rptStudents.Items.Count == 0 ? "<div class='empty-state'><i class='fa-solid fa-calendar-day' style='font-size:3rem; margin-bottom:10px;'></i><br/>Please select a session date to load the student list.</div>" : "" %>
                    </FooterTemplate>
                </asp:Repeater>
            </div>

            <asp:Panel ID="pnlSave" runat="server" CssClass="save-bar" Visible="false">
                <asp:Button ID="btnSaveAttendance" runat="server" Text="SAVE ATTENDANCE NOW" CssClass="btn-save" OnClick="btnSaveAttendance_Click" />
            </asp:Panel>
        </div>
    </form>
</body>
</html>
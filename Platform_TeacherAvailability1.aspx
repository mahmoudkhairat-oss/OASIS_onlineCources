<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_TeacherAvailability1.aspx.cs" Inherits="Platform_TeacherAvailability1" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Teacher Scheduler | Orion Premium</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --step1: #ef4444; --step2: #10b981; --step3: #6366f1; --step4: #f59e0b; --accent: #6366f1; --bg: #f1f5f9; }
        body { margin: 0; font-family: 'Plus Jakarta Sans', sans-serif; background: var(--bg); color: #334155; padding: 20px; }
        .dashboard-wrapper { max-width: 1400px; margin: 0 auto; }
        .smart-header { display: flex; justify-content: space-between; align-items: center; padding: 20px 35px; background: white; border-radius: 24px; margin-bottom: 25px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1); }
        .flow-container { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 25px; }
        .flow-card { background: white; border-radius: 24px; padding: 20px; border: 1px solid #e2e8f0; display: flex; flex-direction: column; height: 750px; position: relative; }
        .step-tag { position: absolute; top: -12px; left: 25px; padding: 6px 16px; border-radius: 50px; color: white; font-size: 0.7rem; font-weight: 800; text-transform: uppercase; }
        .list-item-style ul { list-style: none; padding: 0; margin: 0; }
        .list-item-style input { display: none; }
        .list-item-style label { display: block; padding: 12px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 14px; margin-bottom: 8px; cursor: pointer; font-size: 0.75rem; font-weight: 700; text-align: center; transition: 0.2s; }
        .card-mode input:checked + label { background: #fef2f2; color: #ef4444; border-color: #ef4444; }
        .card-target input:checked + label { background: #eef2ff; color: #6366f1; border-color: #6366f1; }
        .card-topic input:checked + label { background: #fffbeb; color: #f59e0b; border-color: #f59e0b; }
        .scroll-area { overflow-y: auto; flex-grow: 1; padding-right: 8px; margin-bottom: 10px; }
        .setting-box { background: #f8fafc; padding: 12px; border-radius: 16px; border: 1px solid #e2e8f0; }
        .smart-input-modern { width: 100%; border: 2px solid #e2e8f0; border-radius: 12px; padding: 10px; font-size: 0.8rem; box-sizing: border-box; outline: none; background: white; font-family: inherit; }
        .btn-publish { background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); color: white; border: none; padding: 18px 55px; border-radius: 18px; font-weight: 800; cursor: pointer; text-transform: uppercase; transition: 0.3s; }
        .btn-publish:hover { transform: translateY(-2px); box-shadow: 0 10px 15px -3px rgba(99, 102, 241, 0.4); }
        .gv-style { width: 100%; border-collapse: collapse; background: white; }
        .gv-style th { background: #f8fafc; padding: 15px 25px; text-align: left; font-size: 0.7rem; color: #64748b; font-weight: 800; border-bottom: 1px solid #f1f5f9; text-transform: uppercase; }
        .gv-style td { padding: 18px 25px; border-bottom: 1px solid #f1f5f9; font-size: 0.85rem; color: #1e293b; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-wrapper">
            <div class="smart-header">
                <div style="display:flex; align-items:center; gap:15px;">
                    <asp:Image ID="imgTeacher" runat="server" style="width:50px; height:50px; border-radius:15px; object-fit:cover; border: 2px solid #e2e8f0;" />
                    <div>
                        <h3 style="margin:0; font-size: 1.1rem;"><asp:Literal ID="litTeacherName" runat="server" /></h3>
                        <span style="font-size: 0.7rem; color: #64748b; font-weight: 700;">ORION INSTRUCTOR PANEL</span>
                    </div>
                </div>
                <div style="font-weight:900; font-size: 1.4rem; color: var(--accent); letter-spacing: -1px;">iSMART PREMIUM</div>
            </div>

            <div class="flow-container">
                <div class="flow-card card-mode" style="border-top: 6px solid var(--step1);">
                    <span class="step-tag" style="background:var(--step1)">01. MODE</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblTasks" runat="server" AutoPostBack="true" OnSelectedIndexChanged="rblSelection_Changed" />
                    </div>
                    <div class="setting-box" style="margin-bottom: 10px;">
                        <span style="font-size:0.65rem; font-weight:900; color:#64748b;">SESSION TYPE</span>
                        <asp:RadioButtonList ID="rblType" runat="server" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblType_SelectedIndexChanged">
                            <asp:ListItem Value="Individual" Selected="True">Individual</asp:ListItem>
                            <asp:ListItem Value="Group">Group</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:Panel ID="pnlGroupSet" runat="server" Visible="false" style="display:grid; grid-template-columns: 1fr 1fr; gap:8px;">
                            <asp:TextBox ID="txtMin" runat="server" placeholder="Min" CssClass="smart-input-modern" Text="1" />
                            <asp:TextBox ID="txtMax" runat="server" placeholder="Max" CssClass="smart-input-modern" Text="10" />
                        </asp:Panel>
                    </div>
                    <div class="setting-box">
                        <span style="font-size:0.65rem; font-weight:900; color:#64748b;">LOCATION</span>
                        <asp:RadioButtonList ID="rblLocation" runat="server" RepeatDirection="Horizontal">
                            <asp:ListItem Value="1" Selected="True">In-Site</asp:ListItem>
                            <asp:ListItem Value="2">Online</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:TextBox ID="txtOnlineLink" runat="server" CssClass="smart-input-modern" placeholder="Meeting Link..." />
                    </div>
                </div>

                <div class="flow-card" style="border-top: 6px solid var(--step2);">
                    <span class="step-tag" style="background:var(--step2)">02. TIMING</span>
                    <div style="background:#f1f5f9; padding:12px; border-radius:14px; margin-bottom:15px;">
                        <asp:RadioButtonList ID="rblPackage" runat="server" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblPackage_SelectedIndexChanged">
                            <asp:ListItem Value="1" Selected="True">1 Slot</asp:ListItem>
                            <asp:ListItem Value="4">4 Slots</asp:ListItem>
                            <asp:ListItem Value="8">8 Slots</asp:ListItem>
                        </asp:RadioButtonList>
                    </div>
                    <div class="scroll-area">
                        <asp:Repeater ID="rptSessions" runat="server">
                            <ItemTemplate>
                                <div style="background:#f8fafc; border:1px solid #e2e8f0; padding:12px; border-radius:15px; margin-bottom:12px;">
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

                <div class="flow-card card-target" style="border-top: 6px solid var(--step3);">
                    <span class="step-tag" style="background:var(--step3)">03. TARGET</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblGrades" runat="server" AutoPostBack="true" OnSelectedIndexChanged="rblSelection_Changed" />
                    </div>
                </div>

                <div class="flow-card card-topic" style="border-top: 6px solid var(--step4);">
                    <span class="step-tag" style="background:var(--step4)">04. TOPIC</span>
                    <div class="scroll-area list-item-style">
                        <asp:RadioButtonList ID="rblTopics" runat="server" />
                    </div>
                </div>
            </div>

            <div class="action-bar" style="background: white; padding: 25px; border-radius: 24px; border: 1px solid #e2e8f0; margin-bottom: 30px;">
                <div class="setting-box" style="background: #fffbeb; margin-bottom: 20px;">
                    <span style="font-size:0.65rem; font-weight:900; color:#b45309;">SESSION DESCRIPTION (Topic_details)</span>
                    <asp:TextBox ID="txtTopicDesc" runat="server" TextMode="MultiLine" Rows="3" CssClass="smart-input-modern" placeholder="Explain what will be covered..." style="margin-top:8px;" />
                </div>
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <asp:Panel ID="pnlStatus" runat="server" Visible="false" style="padding:12px 25px; border-radius:15px; flex-grow:1; margin-right:20px;">
                        <asp:Label ID="lblStatus" runat="server" Font-Bold="true" />
                    </asp:Panel>
                    <asp:Button ID="btnSave" runat="server" Text="Confirm & Save All Slots" CssClass="btn-publish" OnClick="btnSave_Click" />
                </div>
            </div>

<asp:Repeater ID="rptPackages" runat="server" OnItemDataBound="rptPackages_ItemDataBound">
    <ItemTemplate>
        <div style="background: white; border-radius: 24px; border: 1px solid #e2e8f0; margin-bottom: 30px; overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">
            
            <div style="background: linear-gradient(135deg, #6366f1 0%, #a855f7 100%); padding: 20px 30px; color: white; display: flex; justify-content: space-between; align-items: center;">
                <div>
                    <div style="display:flex; align-items:center; gap:10px; margin-bottom:5px;">
                        <span style='<%# Eval("package_published").ToString() == "Published" ? "background:#22c55e;" : "background:#f59e0b;" %> padding: 4px 12px; border-radius: 50px; font-size: 0.6rem; font-weight: 800; text-transform: uppercase; color: white; border: 1px solid rgba(255,255,255,0.3);'>
                            <%# Eval("package_published") %>
                        </span>
                        <span style="background: rgba(255,255,255,0.2); padding: 4px 12px; border-radius: 50px; font-size: 0.6rem; font-weight: 800; color: white; border: 1px solid rgba(255,255,255,0.3);">
                            <i class="fa-solid fa-location-dot"></i> <%# Eval("loc_id").ToString() == "2" ? "ONLINE" : "IN-SITE" %>
                        </span>
                        <span style="font-size: 0.7rem; font-weight: 800; opacity: 0.8;">REF #<%# Eval("package_id") %></span>
                    </div>
                    
                    <h4 style="margin: 5px 0 0 0; font-size: 1.2rem;"><%# Eval("Mat_name") %></h4>
                    
                    <div style="font-size: 0.75rem; margin-top: 8px; opacity: 0.9; display: flex; gap: 15px; flex-wrap: wrap;">
                        <span><i class="fa-solid fa-user-tie"></i> <%# Eval("emp_name") %></span>
                        <span><i class="fa-solid fa-book-open"></i> <%# Eval("topic_desc") %></span>
                        <span><i class="fa-solid fa-users"></i> <%# Eval("session_type") %></span>
                        <span style="background: rgba(255,255,255,0.2); padding: 2px 8px; border-radius: 6px;">
                            <i class="fa-solid fa-graduation-cap"></i> <%# Eval("min_students") %> - <%# Eval("max_students") %> Seats
                        </span>
                    </div>
                </div>
                
                <div style="text-align: right;">
                    <div style="font-size: 0.65rem; font-weight: 800; opacity: 0.8;">CREATED</div>
                    <div style="font-weight: 700;"><%# Eval("creation_date", "{0:dd MMM yyyy}") %></div>
                </div>
            </div>

            <%# Eval("loc_id").ToString() == "2" ? @"
            <div style='padding: 10px 30px; background: #fff1f2; border-bottom: 1px solid #fecdd3; display: flex; align-items: center; gap: 10px;'>
                <i class='fa-solid fa-video' style='color:#e11d48;'></i>
                <span style='font-size: 0.75rem; font-weight: 700; color:#e11d48;'>MEETING LINK:</span>
                <a href='" + Eval("Online_Link") + @"' target='_blank' style='font-size: 0.75rem; color:#e11d48; text-decoration: underline;'>" + Eval("Online_Link") + @"</a>
            </div>" : "" %>

            <div style="padding: 15px 30px; background: #f8fafc; border-bottom: 1px solid #f1f5f9;">
                <div style="font-size: 0.65rem; font-weight: 800; color: #6366f1; text-transform: uppercase; margin-bottom: 5px;">Topic Overview</div>
                <div style="font-size: 0.85rem; color: #475569; line-height: 1.5;">
                    <%# string.IsNullOrEmpty(Eval("Topic_details").ToString()) ? "<i style='color:#94a3b8'>No details provided.</i>" : Eval("Topic_details") %>
                </div>
            </div>

            <div style="padding: 20px;">
                <asp:GridView ID="gvPackageSlots" runat="server" AutoGenerateColumns="False" 
                    DataKeyNames="avail_id" OnRowDeleting="gvAvailability_RowDeleting" 
                    CssClass="gv-style" GridLines="None" Width="100%">
                    <Columns>
                        <asp:BoundField DataField="avail_date" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                        <asp:BoundField DataField="start_time" HeaderText="Starts" />
                        <asp:BoundField DataField="end_time" HeaderText="Ends" />
                        <asp:TemplateField ItemStyle-HorizontalAlign="Right">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnDel" runat="server" CommandName="Delete" 
                                    OnClientClick="return confirm('Delete this slot?');" style="color:#ef4444;">
                                    <i class="fa-solid fa-trash"></i>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </ItemTemplate>
</asp:Repeater>
        </div>
    </form>
</body>
</html>
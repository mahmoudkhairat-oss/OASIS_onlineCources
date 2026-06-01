<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_Homework.aspx.cs" Inherits="Platform_Homework" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Homework Management | Orion Premium</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root { --primary: #6366f1; --primary-dark: #4f46e5; --bg: #f8fafc; --accent: #f59e0b; --danger: #ef4444; --text-main: #1e293b; --text-muted: #64748b; }
        body { margin: 0; font-family: 'Plus Jakarta Sans', sans-serif; background: var(--bg); color: var(--text-main); padding: 40px 20px; line-height: 1.6; }
        .hw-container { max-width: 950px; margin: 0 auto; }
        .hw-card { background: white; border-radius: 30px; padding: 45px; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.05); border: 1px solid rgba(226, 232, 240, 0.8); margin-bottom: 40px; position: relative; overflow: hidden; }
        .hw-card::before { content: ""; position: absolute; top: 0; left: 0; right: 0; height: 8px; background: linear-gradient(90deg, var(--primary), var(--accent)); }
        .header-section { margin-bottom: 35px; }
        .header-section h2 { font-size: 1.8rem; font-weight: 800; margin: 0; color: var(--text-main); letter-spacing: -1px; }
        .pkg-badge { background: #eef2ff; color: var(--primary); padding: 4px 12px; border-radius: 8px; font-weight: 800; font-size: 0.75rem; }
        .form-group { margin-bottom: 25px; }
        label { display: block; font-size: 0.7rem; font-weight: 900; color: var(--text-muted); text-transform: uppercase; margin-bottom: 10px; letter-spacing: 1px; }
        .smart-input { width: 100%; border: 2px solid #f1f5f9; border-radius: 16px; padding: 14px 20px; font-size: 0.95rem; box-sizing: border-box; outline: none; transition: all 0.3s ease; background: #f8fafc; font-family: inherit; color: var(--text-main); }
        .smart-input:focus { border-color: var(--primary); background: white; box-shadow: 0 0 0 5px rgba(99, 102, 241, 0.1); }
        .file-upload-wrapper { border: 2px dashed #cbd5e1; border-radius: 20px; padding: 40px; text-align: center; background: #f8fafc; cursor: pointer; transition: all 0.3s ease; }
        .file-upload-wrapper:hover { border-color: var(--primary); background: #f5f7ff; transform: scale(1.01); }
        .btn-save { background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%); color: white; border: none; padding: 18px 40px; border-radius: 18px; font-weight: 800; cursor: pointer; width: 100%; font-size: 1.1rem; transition: all 0.3s ease; text-transform: uppercase; letter-spacing: 1px; box-shadow: 0 10px 15px -3px rgba(99, 102, 241, 0.3); }
        .btn-save:hover { transform: translateY(-3px); box-shadow: 0 20px 25px -5px rgba(99, 102, 241, 0.4); }
        .gv-style-modern { width: 100%; border-collapse: separate; border-spacing: 0 12px; }
        .gv-style-modern th { text-align: left; padding: 10px 25px; font-size: 0.65rem; color: var(--text-muted); text-transform: uppercase; }
        .gv-style-modern td { background: white; padding: 25px; font-size: 0.9rem; font-weight: 600; border-top: 1px solid #f1f5f9; border-bottom: 1px solid #f1f5f9; }
        .gv-style-modern tr td:first-child { border-left: 1px solid #f1f5f9; border-top-left-radius: 20px; border-bottom-left-radius: 20px; }
        .gv-style-modern tr td:last-child { border-right: 1px solid #f1f5f9; border-top-right-radius: 20px; border-bottom-right-radius: 20px; }
        .btn-view { color: var(--primary); text-decoration: none; font-weight: 800; font-size: 0.75rem; border: 2px solid var(--primary); padding: 8px 16px; border-radius: 10px; transition: 0.2s; }
        .btn-view:hover { background: var(--primary); color: white; }
        .status-msg { margin-top: 25px; padding: 18px; border-radius: 16px; font-weight: 800; font-size: 0.9rem; text-align: center; }
    </style>
</head>
<body>
    <form id="form1" runat="server" enctype="multipart/form-data">
        <div class="hw-container">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:30px;">
                <div style="font-weight:900; font-size:1.5rem; color:var(--primary); letter-spacing:-1px;">Assign <span style="color:var(--text-main)">HOMEWORK</span></div>
                <a href="javascript:window.close();" style="text-decoration:none; color:var(--text-muted); font-weight:700; font-size:0.8rem;"><i class="fa-solid fa-circle-xmark"></i> EXIT</a>
            </div>

            <div class="hw-card">
                <div class="header-section">
                    <h2>Assign New Task</h2>
                    <span class="pkg-badge">PACKAGE #<asp:Literal ID="litPackageID" runat="server" /></span>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:25px;">
                    <div class="form-group">
                        <label>Task Title</label>
                        <asp:TextBox ID="txtTitle" runat="server" CssClass="smart-input" placeholder="e.g. Midterm Worksheet" />
                    </div>
                    <div class="form-group">
                        <label>Due Date</label>
                        <asp:TextBox ID="txtDueDate" runat="server" TextMode="DateTimeLocal" CssClass="smart-input" />
                    </div>
                </div>

                <div class="form-group">
                    <label>Attachment</label>
                    <div class="file-upload-wrapper" onclick="document.getElementById('<%= fuAttachment.ClientID %>').click();">
                        <i class="fa-solid fa-cloud-arrow-up" style="font-size: 2rem; color: var(--primary); margin-bottom: 10px;"></i>
                        <div style="font-weight:700;">Click to upload document</div>
                        <asp:FileUpload ID="fuAttachment" runat="server" style="display:none;" />
                    </div>
                </div>

                <div class="form-group">
                    <label>Instructions</label>
                    <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="3" CssClass="smart-input" placeholder="Additional notes for students..." />
                </div>

                <asp:Button ID="btnSubmit" runat="server" Text="Publish Homework" CssClass="btn-save" OnClick="btnSubmit_Click" />

                <asp:Panel ID="pnlStatus" runat="server" Visible="false">
                    <div class="status-msg" id="divStatus" runat="server">
                        <asp:Label ID="lblStatus" runat="server" />
                    </div>
                </asp:Panel>
            </div>

            <h3 style="margin-bottom:20px;"><i class="fa-solid fa-clock-rotate-left" style="color:var(--accent)"></i> History</h3>
            <asp:GridView ID="gvHistory" runat="server" AutoGenerateColumns="False" CssClass="gv-style-modern" GridLines="None">
                <Columns>
                    <asp:TemplateField HeaderText="Assignment Detail">
                        <ItemTemplate>
                            <div style="font-weight:800;"><%# Eval("hw_title") %></div>
                            <div style="font-size:0.7rem; color:var(--text-muted);"><%# Eval("hw_instructions") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Deadline">
                        <ItemTemplate>
                            <div style="color:var(--danger); font-weight:700;"><%# Eval("hw_due_date", "{0:dd MMM, hh:mm tt}") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Action" ItemStyle-HorizontalAlign="Right">
                        <ItemTemplate>
                            <asp:HyperLink runat="server" NavigateUrl='<%# Eval("hw_file_path", "~/{0}") %>' Target="_blank" 
                                Visible='<%# !string.IsNullOrEmpty(Eval("hw_file_path").ToString()) %>' CssClass="btn-view">VIEW FILE</asp:HyperLink>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
                <EmptyDataTemplate>
                    <div style="text-align:center; padding:40px; background:white; border-radius:20px; color:var(--text-muted);">No records found.</div>
                </EmptyDataTemplate>
            </asp:GridView>
        </div>
    </form>
</body>
</html>
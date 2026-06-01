<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_Stdmaterial.aspx.cs" Inherits="Platform_Stdmaterial" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Student Learning Portal</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet" />
    <style>
        :root { --primary: #6366f1; --accent: #f59e0b; --bg: #f8fafc; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background-color: var(--bg); margin: 0; padding: 40px 20px; }
        .container { max-width: 1100px; margin: 0 auto; }
        .grid-layout { display: grid; grid-template-columns: 1fr 1fr; gap: 30px; margin-top: 20px; }
        .section-card { background: white; border-radius: 20px; padding: 25px; box-shadow: 0 10px 15px -3px rgba(0,0,0,0.05); border: 1px solid #e2e8f0; }
        .full-width { grid-column: span 2; border-top: 5px solid var(--primary); }
        .section-header { font-size: 1.2rem; font-weight: 800; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        .item-box { display: flex; justify-content: space-between; align-items: center; padding: 12px; border-bottom: 1px solid #f1f5f9; }
        .btn-action { background: #f1f5f9; color: #475569; padding: 8px 15px; border-radius: 10px; text-decoration: none; font-size: 0.75rem; font-weight: 700; transition: 0.3s; border:none; cursor: pointer; }
        .btn-action:hover { background: var(--primary); color: white; }
        .upload-zone { background: #f8fafc; padding: 20px; border-radius: 15px; display: grid; grid-template-columns: 1fr 1fr 150px; gap: 20px; align-items: flex-end; }
        label { font-size: 0.7rem; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 5px; display: block; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <h2 style="letter-spacing:-1px;">My Course <span style="color:var(--primary)">Portal</span></h2>
            <p>Package ID: <asp:Label ID="lblPackageID" runat="server" Font-Bold="true" /></p>

            <div class="grid-layout">
                <div class="section-card">
                    <div class="section-header" style="color: var(--primary);"><i class="fa-solid fa-file-lines"></i> Materials</div>
                    <asp:Repeater ID="rptMaterials" runat="server">
                        <ItemTemplate>
                            <div class="item-box">
                                <span><%# Eval("material_title") %></span>
                                <a href='<%# Eval("material_path") %>' target="_blank" class="btn-action">VIEW</a>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div class="section-card">
                    <div class="section-header" style="color: var(--accent);"><i class="fa-solid fa-book"></i> Assignments</div>
                    <asp:Repeater ID="rptHomework" runat="server">
                        <ItemTemplate>
                            <div class="item-box">
                                <span><%# Eval("hw_title") %></span>
                                <a href='<%# Eval("hw_file_path") %>' target="_blank" class="btn-action">TASK</a>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div class="section-card full-width">
                    <div class="section-header"><i class="fa-solid fa-upload"></i> Turn In Work</div>
                    <div class="upload-zone">
                        <div>
                            <label>Assignment</label>
                            <asp:DropDownList ID="ddlAssignments" runat="server" CssClass="btn-action" style="width:100%; height:38px;"></asp:DropDownList>
                        </div>
                        <div>
                            <label>File Submission</label>
                            <asp:FileUpload ID="fuSubmission" runat="server" />
                        </div>
                        <asp:Button ID="btnUploadSubmit" runat="server" Text="SUBMIT" OnClick="btnUploadSubmit_Click" CssClass="btn-action" style="background:var(--primary); color:white; height:38px;" />
                    </div>
                    <div style="margin-top:10px; text-align:center;">
                        <asp:Label ID="lblUploadStatus" runat="server" Font-Bold="true" />
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
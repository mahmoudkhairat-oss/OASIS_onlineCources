<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_material.aspx.cs" Inherits="Platform_material" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Course Materials | Orion</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f8fafc; padding: 20px; color: #1e293b; }
        .container { max-width: 1100px; margin: 0 auto; }
        
        /* Header: Blue Theme */
        .page-header { background: #3b82f6; color: white; padding: 30px; border-radius: 20px; margin-bottom: 25px; display: flex; justify-content: space-between; align-items: center; }
        
        /* Input Section: Yellow Theme */
        .upload-section { background: #fefce8; border: 2px solid #eab308; padding: 25px; border-radius: 20px; margin-bottom: 30px; display: grid; grid-template-columns: 1fr 1fr 1fr auto; gap: 15px; align-items: end; }
        .form-group label { display: block; font-weight: 800; font-size: 0.7rem; color: #854d0e; margin-bottom: 5px; text-transform: uppercase; }
        .form-control { width: 100%; padding: 10px; border: 1px solid #fde047; border-radius: 10px; font-family: inherit; }
        
        /* Material Cards: Blue/Green/Red accents */
        .material-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 20px; }
        .material-card { background: white; border-radius: 15px; padding: 20px; border: 1px solid #e2e8f0; position: relative; transition: 0.3s; }
        .material-card:hover { transform: translateY(-5px); border-color: #3b82f6; box-shadow: 0 10px 15px -3px rgba(0,0,0,0.1); }
        
        .icon-box { width: 50px; height: 50px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; margin-bottom: 15px; }
        .type-video { background: #fee2e2; color: #ef4444; } /* Red */
        .type-file { background: #dcfce7; color: #22c55e; } /* Green */
        
        .btn-add { background: #22c55e; color: white; border: none; padding: 12px 25px; border-radius: 12px; font-weight: 800; cursor: pointer; height: 45px; }
        .btn-delete { color: #ef4444; position: absolute; top: 15px; right: 15px; border: none; background: none; cursor: pointer; font-size: 1.1rem; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="page-header">
                <div>
                    <h2 style="margin:0;"><i class="fa-solid fa-folder-plus"></i> Learning Materials</h2>
                    <p style="margin:5px 0 0 0; opacity:0.9; font-weight:600;">Package ID: <asp:Literal ID="litPkgID" runat="server" /></p>
                </div>
                <a href="Platform_TeacherAvailability.aspx" style="color:white; text-decoration:none; font-weight:800;"><i class="fa-solid fa-arrow-left"></i> BACK</a>
            </div>

            <div class="upload-section">
                <div class="form-group">
                    <label>Material Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="e.g. Introduction PDF"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>Type</label>
                    <asp:DropDownList ID="ddlType" runat="server" CssClass="form-control">
                        <asp:ListItem Value="File">Attached File (PDF/Word/IMG)</asp:ListItem>
                        <asp:ListItem Value="Video">Video URL (YouTube/Vimeo)</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <label>Upload / Link</label>
                    <asp:FileUpload ID="fileUpload" runat="server" CssClass="form-control" />
                    <asp:TextBox ID="txtURL" runat="server" CssClass="form-control" placeholder="Paste URL here" style="display:none;"></asp:TextBox>
                </div>
                <asp:Button ID="btnUpload" runat="server" Text="ADD MATERIAL" CssClass="btn-add" OnClick="btnUpload_Click" />
            </div>

            <div class="material-grid">
                <asp:Repeater ID="rptMaterials" runat="server" OnItemCommand="rptMaterials_ItemCommand">
                    <ItemTemplate>
                        <div class="material-card">
                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CommandArgument='<%# Eval("material_id") %>' CssClass="btn-delete" OnClientClick="return confirm('Remove this material?');">
                                <i class="fa-solid fa-trash-can"></i>
                            </asp:LinkButton>
                            
                            <div class='<%# "icon-box " + (Eval("material_type").ToString() == "Video" ? "type-video" : "type-file") %>'>
                                <i class='<%# Eval("material_type").ToString() == "Video" ? "fa-solid fa-play" : "fa-solid fa-file-lines" %>'></i>
                            </div>
                            
                            <h4 style="margin:0 0 5px 0; font-size:1rem; font-weight:800;"><%# Eval("material_title") %></h4>
                            <p style="font-size:0.7rem; color:#64748b; margin-bottom:15px;"><%# Eval("upload_date", "{0:dd MMM yyyy}") %></p>
                            
                            <a href='<%# Eval("material_path") %>' target="_blank" style="display:block; text-align:center; padding:10px; background:#eff6ff; color:#3b82f6; border-radius:10px; text-decoration:none; font-size:0.75rem; font-weight:800; border:1px solid #dbeafe;">
                                <i class="fa-solid fa-eye"></i> VIEW CONTENT
                            </a>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </form>

    <script>
        // Toggle between File upload and URL text box
        document.getElementById('<%= ddlType.ClientID %>').addEventListener('change', function () {
            var fileBox = document.getElementById('<%= fileUpload.ClientID %>');
            var urlBox = document.getElementById('<%= txtURL.ClientID %>');
            if (this.value === 'Video') {
                fileBox.style.display = 'none';
                urlBox.style.display = 'block';
            } else {
                fileBox.style.display = 'block';
                urlBox.style.display = 'none';
            }
        });
    </script>
</body>
</html>
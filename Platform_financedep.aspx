<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Platform_financedep.aspx.cs" Inherits="Platform_financedep" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Finance Dashboard | Orion Premium</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { 
            --primary-gradient: linear-gradient(135deg, #1e3a8a 0%, #3b82f6 100%); /* Royal Blue Head */
            --success: #10b981; 
            --warning: #f59e0b;
            --navy: #0f172a;
            --bg: #f8fafc;
        }

        body { font-family: 'Plus Jakarta Sans', sans-serif; background-color: var(--bg); margin: 0; padding: 30px; color: var(--navy); }
        .container { max-width: 1600px; margin: 0 auto; }
        
        /* THE UPDATED HEADER */
        .header-panel { 
            background: var(--primary-gradient); 
            padding: 35px 45px; 
            border-radius: 24px; 
            box-shadow: 0 15px 30px -10px rgba(30, 58, 138, 0.3); 
            margin-bottom: 35px; 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            color: white;
            border: 1px solid rgba(255,255,255,0.1);
        }
        .header-title h1 { margin: 0; font-size: 1.7rem; font-weight: 800; letter-spacing: -0.5px; }
        .header-title span { color: rgba(255,255,255,0.7); font-size: 0.8rem; font-weight: 600; text-transform: uppercase; letter-spacing: 2px; }

        /* DATA CARD & GRID */
        .data-card { background: white; border-radius: 24px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.03); border: 1px solid #e2e8f0; }
        .gv-finance { width: 100%; border-collapse: collapse; }
        .gv-finance th { background: #f8fafc; color: #64748b; text-align: left; padding: 20px; font-size: 0.75rem; text-transform: uppercase; font-weight: 800; border-bottom: 1px solid #e2e8f0; }
        .gv-finance td { padding: 20px; border-bottom: 1px solid #f1f5f9; font-size: 0.9rem; vertical-align: middle; }
        .gv-finance tr:hover { background-color: #fcfdfe; }

        /* UI COMPONENTS */
        .teacher-box { display: flex; align-items: center; gap: 14px; }
        .teacher-av { width: 42px; height: 42px; background: #eff6ff; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #2563eb; font-weight: 800; border: 1px solid #dbeafe; }
        
        .badge { padding: 5px 12px; border-radius: 8px; font-size: 0.75rem; font-weight: 700; display: inline-block; }
        .badge-level { background: #f0fdf4; color: #166534; border: 1px solid #dcfce7; }
        .badge-grade { background: #f5f3ff; color: #5b21b6; border: 1px solid #ede9fe; }
        .session-pill { background: #fffbeb; color: #92400e; border: 1px solid #fef3c7; padding: 5px 12px; border-radius: 8px; font-weight: 800; font-size: 0.75rem; }

        /* INPUTS & BUTTONS */
        .price-container { display: flex; gap: 12px; }
        .price-box { position: relative; }
        .price-box i { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); font-style: normal; font-weight: 800; font-size: 0.7rem; color: #94a3b8; }
        .price-input { border: 2px solid #e2e8f0; border-radius: 12px; padding: 10px 10px 10px 38px; width: 85px; font-weight: 700; transition: 0.2s; }
        .price-input:focus { border-color: #3b82f6; outline: none; box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.1); }
        
        .btn-publish { 
            background: var(--navy); color: white; border: none; padding: 12px 25px; border-radius: 14px; 
            font-weight: 700; cursor: pointer; text-decoration: none; font-size: 0.85rem; 
            transition: 0.3s; display: inline-flex; align-items: center; gap: 8px;
        }
        .btn-publish:hover { background: var(--success); transform: translateY(-2px); box-shadow: 0 10px 20px rgba(16, 185, 129, 0.2); }
        
        .alert-banner { padding: 18px 25px; border-radius: 15px; font-weight: 700; margin-bottom: 25px; display: block; border-left: 6px solid; }
        .status-success { background: #dcfce7; color: #15803d; border-color: #22c55e; }
        .status-error { background: #fee2e2; color: #b91c1c; border-color: #ef4444; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="header-panel">
                <div class="header-title">
                    <span>Orion Financial Terminal</span>
                    <h1>Pending Package Audit</h1>
                </div>
                <asp:Label ID="lblStatus" runat="server" CssClass="alert-banner" Visible="false" />
            </div>

            <div class="data-card">
                <asp:GridView ID="gvFinance" runat="server" AutoGenerateColumns="False" 
                    CssClass="gv-finance" GridLines="None" DataKeyNames="package_id" OnRowCommand="gvFinance_RowCommand">
                    <Columns>
                        <asp:TemplateField HeaderText="Teacher Info">
                            <ItemTemplate>
                                <div class="teacher-box">
                                    <div class="teacher-av"><%# Eval("emp_name").ToString().Substring(0,1).ToUpper() %></div>
                                    <div>
                                        <div style="font-weight: 800; color: var(--navy);"><%# Eval("emp_name") %></div>
                                        <div style="font-size: 0.75rem; color: #64748b;">ID: #<%# Eval("emp_no") %></div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Course & Sessions">
                            <ItemTemplate>
                                <div style="font-weight: 700; color: #1e293b; margin-bottom: 6px;"><%# Eval("Mat_name") %></div>
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <span class="session-pill"><i class="fa-solid fa-play-circle"></i> <%# Eval("ActualSessionCount") %> Sessions</span>
                                    <span class="badge badge-level"><%# Eval("Mat_level") %></span>
                                    <span class="badge badge-grade"><%# Eval("grade_desc") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Registration Date">
                            <ItemTemplate>
                                <div style="font-weight: 700; color: #475569;"><%# Eval("creation_date", "{0:MMM dd, yyyy}") %></div>
                                <div style="font-size: 0.7rem; color: #94a3b8; font-weight: 600; text-transform: uppercase;"><%# Eval("topic_desc") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="Pricing (LE / USD)">
                            <ItemTemplate>
                                <div class="price-container">
                                    <div class="price-box"><i>LE</i><asp:TextBox ID="txtPriceLE" runat="server" CssClass="price-input" Text='<%# Eval("Package_price_LE") %>'></asp:TextBox></div>
                                    <div class="price-box"><i>$</i><asp:TextBox ID="txtPriceUSD" runat="server" CssClass="price-input" Text='<%# Eval("Package_price_dollar") %>'></asp:TextBox></div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField ItemStyle-HorizontalAlign="Right">
                            <ItemTemplate>
                                <asp:LinkButton ID="lnkPublish" runat="server" CommandName="Publish" 
                                    CommandArgument='<%# Container.DataItemIndex %>' CssClass="btn-publish">
                                    <i class="fa-solid fa-paper-plane"></i> Update Price
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div style="padding: 80px; text-align: center; color: #94a3b8;">
                            <i class="fa-solid fa-face-smile" style="font-size: 3rem; margin-bottom: 15px;"></i>
                            <p style="font-weight: 700; font-size: 1.2rem;">All clear! No pending packages.</p>
                        </div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </form>
</body>
</html>
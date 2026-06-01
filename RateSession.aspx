<%@ Page Language="C#" AutoEventWireup="true" CodeFile="RateSession.aspx.cs" Inherits="RateSession" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Rate Your Session! 🌟</title>
    <link href="https://fonts.googleapis.com/css2?family=Fredoka+One&family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body { background: #f0f7ff; font-family: 'Poppins', sans-serif; padding: 20px; }
        .rate-container { 
            max-width: 600px; margin: 0 auto; background: white; 
            padding: 30px; border-radius: 30px; border: 6px solid #1e90ff;
            box-shadow: 10px 10px 0px #fbbf24;
        }
        h1 { font-family: 'Fredoka One'; color: #1e90ff; text-align: center; }
        .question-box { margin-bottom: 25px; padding: 15px; background: #f8fafc; border-radius: 20px; }
        .question-text { font-weight: 800; color: #2d3436; display: block; margin-bottom: 10px; }
        
        /* Star/Emoji Rating Styling */
        .rating-group { display: flex; justify-content: space-between; direction: rtl; }
        .rating-group input { display: none; }
        .rating-group label { cursor: pointer; font-size: 30px; filter: grayscale(1); transition: 0.2s; }
        .rating-group input:checked ~ label, .rating-group label:hover ~ label, .rating-group label:hover {
            filter: grayscale(0); transform: scale(1.2);
        }

        .btn-submit {
            width: 100%; padding: 15px; background: #2ed573; color: white;
            border: none; border-radius: 20px; font-family: 'Fredoka One';
            font-size: 1.2rem; cursor: pointer; box-shadow: 0 5px 0px #1b914f;
        }
        .btn-submit:hover { background: #22c55e; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="rate-container">
            <h1>How was your Class?</h1>
            
            <div class="question-box">
                <span class="question-text">1. How awesome was your Teacher? 👨‍🏫</span>
                <asp:RadioButtonList ID="rblTeacher" runat="server" RepeatDirection="Horizontal" CssClass="rating-group">
                    <asp:ListItem Value="5">🤩</asp:ListItem>
                    <asp:ListItem Value="4">😊</asp:ListItem>
                    <asp:ListItem Value="3">😐</asp:ListItem>
                    <asp:ListItem Value="2">😟</asp:ListItem>
                    <asp:ListItem Value="1">😡</asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <div class="question-box">
                <span class="question-text">2. Were the resources/slides helpful? 📚</span>
                <asp:RadioButtonList ID="rblResources" runat="server" RepeatDirection="Horizontal" CssClass="rating-group">
                    <asp:ListItem Value="5">🤩</asp:ListItem><asp:ListItem Value="4">😊</asp:ListItem>
                    <asp:ListItem Value="3">😐</asp:ListItem><asp:ListItem Value="2">😟</asp:ListItem>
                    <asp:ListItem Value="1">😡</asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <div class="question-box">
                <span class="question-text">3. How smooth was the Platform/Video? 💻</span>
                <asp:RadioButtonList ID="rblPlatform" runat="server" RepeatDirection="Horizontal" CssClass="rating-group">
                    <asp:ListItem Value="5">🤩</asp:ListItem><asp:ListItem Value="4">😊</asp:ListItem>
                    <asp:ListItem Value="3">😐</asp:ListItem><asp:ListItem Value="2">😟</asp:ListItem>
                    <asp:ListItem Value="1">😡</asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <div class="question-box">
                <span class="question-text">4. Was the explanation clear? 📢</span>
                <asp:RadioButtonList ID="rblClarity" runat="server" RepeatDirection="Horizontal" CssClass="rating-group">
                    <asp:ListItem Value="5">🤩</asp:ListItem><asp:ListItem Value="4">😊</asp:ListItem>
                    <asp:ListItem Value="3">😐</asp:ListItem><asp:ListItem Value="2">😟</asp:ListItem>
                    <asp:ListItem Value="1">😡</asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <div class="question-box">
                <span class="question-text">5. Overall satisfaction? 🚀</span>
                <asp:RadioButtonList ID="rblOverall" runat="server" RepeatDirection="Horizontal" CssClass="rating-group">
                    <asp:ListItem Value="5">🤩</asp:ListItem><asp:ListItem Value="4">😊</asp:ListItem>
                    <asp:ListItem Value="3">😐</asp:ListItem><asp:ListItem Value="2">😟</asp:ListItem>
                    <asp:ListItem Value="1">😡</asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <asp:TextBox ID="txtComment" runat="server" TextMode="MultiLine" Rows="3" placeholder="Tell us more..." CssClass="filter-input" style="width:95%; margin-bottom:20px; border-radius:15px; padding:10px;"></asp:TextBox>

            <asp:Button ID="btnSubmit" runat="server" Text="Submit My Feedback! ✨" CssClass="btn-submit" OnClick="btnSubmit_Click" />
        </div>
    </form>
</body>
</html>
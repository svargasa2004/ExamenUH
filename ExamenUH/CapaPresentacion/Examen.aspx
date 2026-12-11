<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Examen.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Examen" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <h1>Examen</h1>
            <br />
        </div>
        <div>
            Pregunta:
            <br />
            <asp:Label ID="lblPregunta" runat="server" Text=""></asp:Label>
        </div>
        <div>
            Repuesta:
            <br /> 
            <asp:RadioButton ID="RadioButton1" GroupName="respuestas" runat="server" />
            <br />
            <asp:RadioButton ID="RadioButton2" GroupName="respuestas" runat="server" />
            <br />
            <asp:RadioButton ID="RadioButton3" GroupName="respuestas" runat="server" />
            <br />
            <asp:RadioButton ID="RadioButton4" GroupName="respuestas" runat="server" />
            <br />
        </div>
        
        <div>
            <asp:Button ID="btnanterior" runat="server" Text="Anterior" OnClick="btnanterior_Click" />
            &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
            <asp:Button ID="btnSiguiente" runat="server" Text="Siguiente" OnClick="btnSiguiente_Click" />
            
        </div>
    </form>
</body>
</html>

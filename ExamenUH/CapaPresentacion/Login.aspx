<%@ Page Title="Iniciar sesión" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="login">
        <div class="login-portada">
            <div>
                <h1>Ponga a prueba lo que sabe</h1>
                <p>Elija una materia, responda a su ritmo y vea su nota con la corrección de cada pregunta apenas termine.</p>
            </div>
            <div class="login-teclas" aria-hidden="true"><b>A</b><b>B</b><b>C</b><b>D</b></div>
            <div class="login-materias">
                <span>C#</span><span>Física</span><span>Historia</span>
            </div>
        </div>

        <div class="login-formulario">
            <h1>Iniciar sesión</h1>
            <p class="subtitulo">Entre con su correo institucional.</p>

            <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

            <asp:Panel ID="pnlLogin" runat="server" DefaultButton="btnEntrar" CssClass="formulario">
                <asp:Label runat="server" AssociatedControlID="txtCorreo" Text="Correo"></asp:Label>
                <asp:TextBox ID="txtCorreo" runat="server" TextMode="Email" MaxLength="120" placeholder="nombre.apellido@uh.ac.cr"></asp:TextBox>

                <asp:Label runat="server" AssociatedControlID="txtClave" Text="Clave"></asp:Label>
                <asp:TextBox ID="txtClave" runat="server" TextMode="Password"></asp:TextBox>

                <asp:Button ID="btnEntrar" runat="server" Text="Entrar" CssClass="btn btn-principal btn-ancho" OnClick="btnEntrar_Click" />
            </asp:Panel>
        </div>
    </div>
</asp:Content>

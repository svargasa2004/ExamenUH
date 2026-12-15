<%@ Page Title="Usuarios" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Usuarios.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.Usuarios" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <h1>Usuarios</h1>
        <p class="subtitulo">Primero registre a la persona en "Personas" y luego créele el usuario aquí.</p>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <asp:Panel ID="pnlFormulario" runat="server" DefaultButton="btnGuardar" CssClass="formulario formulario-columnas">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <div>
                <asp:Label runat="server" AssociatedControlID="ddlPersona" Text="Persona"></asp:Label>
                <asp:DropDownList ID="ddlPersona" runat="server"></asp:DropDownList>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="ddlRol" Text="Rol"></asp:Label>
                <asp:DropDownList ID="ddlRol" runat="server"></asp:DropDownList>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txtCorreo" Text="Correo"></asp:Label>
                <asp:TextBox ID="txtCorreo" runat="server" TextMode="Email" MaxLength="120"></asp:TextBox>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txtClave" Text="Clave"></asp:Label>
                <asp:TextBox ID="txtClave" runat="server" TextMode="Password"></asp:TextBox>
                <asp:Label ID="lblAyudaClave" runat="server" CssClass="ayuda" Text="Mínimo 8 caracteres."></asp:Label>
            </div>
            <div class="casilla">
                <asp:CheckBox ID="chkActivo" runat="server" Text="Activo (puede iniciar sesión)" Checked="true" />
            </div>
            <div class="acciones">
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-principal" OnClick="btnGuardar_Click" />
                <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-secundario" OnClick="btnCancelar_Click" />
            </div>
        </asp:Panel>

        <div class="tabla">
            <asp:GridView ID="gvDatos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="No hay usuarios registrados." OnRowCommand="gvDatos_RowCommand">
                <Columns>
                    <asp:BoundField DataField="NombreCompleto" HeaderText="Nombre" />
                    <asp:BoundField DataField="Correo" HeaderText="Correo" />
                    <asp:BoundField DataField="Rol" HeaderText="Rol" />
                    <asp:CheckBoxField DataField="Activo" HeaderText="Activo" />
                    <asp:BoundField DataField="UltimoAcceso" HeaderText="Último acceso" DataFormatString="{0:dd/MM/yyyy HH:mm}" NullDisplayText="Nunca" />
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Editar" CommandArgument='<%# Eval("IdUsuario") %>' Text="Editar" CssClass="enlace" />
                            <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdUsuario") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                OnClientClick="return confirm('¿Eliminar este usuario?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

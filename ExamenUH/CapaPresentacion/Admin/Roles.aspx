<%@ Page Title="Roles" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Roles.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.Roles" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <h1>Roles</h1>
        <p class="subtitulo">Administrador, Profesor y Alumno los usa el sistema para los permisos, por eso no se pueden cambiar.</p>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <asp:Panel ID="pnlFormulario" runat="server" DefaultButton="btnGuardar" CssClass="formulario">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <asp:Label runat="server" AssociatedControlID="txtNombre" Text="Nombre"></asp:Label>
            <asp:TextBox ID="txtNombre" runat="server" MaxLength="50"></asp:TextBox>
            <div class="acciones">
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-principal" OnClick="btnGuardar_Click" />
                <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-secundario" OnClick="btnCancelar_Click" />
            </div>
        </asp:Panel>

        <div class="tabla">
            <asp:GridView ID="gvDatos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="No hay roles registrados." OnRowCommand="gvDatos_RowCommand">
                <Columns>
                    <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Editar" CommandArgument='<%# Eval("IdRol") %>' Text="Editar" CssClass="enlace" />
                            <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdRol") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                OnClientClick="return confirm('¿Eliminar este rol?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Personas" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Personas.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.Personas" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <h1>Personas</h1>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <asp:Panel ID="pnlFormulario" runat="server" DefaultButton="btnGuardar" CssClass="formulario formulario-columnas">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <div>
                <asp:Label runat="server" AssociatedControlID="ddlTipo" Text="Tipo de identificación"></asp:Label>
                <asp:DropDownList ID="ddlTipo" runat="server"></asp:DropDownList>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txtIdentificacion" Text="Identificación"></asp:Label>
                <asp:TextBox ID="txtIdentificacion" runat="server" MaxLength="30"></asp:TextBox>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txtNombre" Text="Nombre"></asp:Label>
                <asp:TextBox ID="txtNombre" runat="server" MaxLength="60"></asp:TextBox>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txtApellidos" Text="Apellidos"></asp:Label>
                <asp:TextBox ID="txtApellidos" runat="server" MaxLength="80"></asp:TextBox>
            </div>
            <div class="acciones">
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-principal" OnClick="btnGuardar_Click" />
                <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-secundario" OnClick="btnCancelar_Click" />
            </div>
        </asp:Panel>

        <div class="tabla">
            <asp:GridView ID="gvDatos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="No hay personas registradas." OnRowCommand="gvDatos_RowCommand">
                <Columns>
                    <asp:BoundField DataField="Tipo" HeaderText="Tipo" />
                    <asp:BoundField DataField="Identificacion" HeaderText="Identificación" />
                    <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                    <asp:BoundField DataField="Apellidos" HeaderText="Apellidos" />
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Editar" CommandArgument='<%# Eval("IdPersona") %>' Text="Editar" CssClass="enlace" />
                            <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdPersona") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                OnClientClick="return confirm('¿Eliminar esta persona?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

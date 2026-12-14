<%@ Page Title="Tipos de identificación" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Tipos.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.Tipos" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <h1>Tipos de identificación</h1>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <asp:Panel ID="pnlFormulario" runat="server" DefaultButton="btnGuardar" CssClass="formulario">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <asp:Label runat="server" AssociatedControlID="txtDescripcion" Text="Descripción"></asp:Label>
            <asp:TextBox ID="txtDescripcion" runat="server" MaxLength="50"></asp:TextBox>
            <div class="acciones">
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-principal" OnClick="btnGuardar_Click" />
                <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-secundario" OnClick="btnCancelar_Click" />
            </div>
        </asp:Panel>

        <div class="tabla">
            <asp:GridView ID="gvDatos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="No hay tipos registrados." OnRowCommand="gvDatos_RowCommand">
                <Columns>
                    <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Editar" CommandArgument='<%# Eval("IdTipo") %>' Text="Editar" CssClass="enlace" />
                            <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdTipo") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                OnClientClick="return confirm('¿Eliminar este tipo?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

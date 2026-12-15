<%@ Page Title="Preguntas" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Preguntas.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.Preguntas" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <h1>Banco de preguntas</h1>
        <p class="subtitulo">Solo las preguntas en estado "Lista" salen en los exámenes nuevos.</p>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <div class="filtros">
            <div>
                <asp:Label runat="server" AssociatedControlID="ddlMateria" Text="Materia"></asp:Label>
                <asp:DropDownList ID="ddlMateria" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlMateria_SelectedIndexChanged"></asp:DropDownList>
            </div>
            <asp:HyperLink ID="lnkNueva" runat="server" NavigateUrl="~/CapaPresentacion/Admin/PreguntaEditar.aspx" CssClass="btn btn-principal">Nueva pregunta</asp:HyperLink>
        </div>

        <div class="tabla">
            <asp:GridView ID="gvDatos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="No hay preguntas registradas." OnRowCommand="gvDatos_RowCommand">
                <Columns>
                    <asp:BoundField DataField="Materia" HeaderText="Materia" />
                    <asp:BoundField DataField="Descripcion" HeaderText="Pregunta" />
                    <asp:BoundField DataField="CantidadOpciones" HeaderText="Opciones" />
                    <asp:BoundField DataField="Estado" HeaderText="Estado" />
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:HyperLink runat="server" NavigateUrl='<%# "~/CapaPresentacion/Admin/PreguntaEditar.aspx?id=" + Eval("IdPregunta") %>' Text="Editar" CssClass="enlace" />
                            <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdPregunta") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                OnClientClick="return confirm('¿Eliminar la pregunta y todas sus opciones?');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

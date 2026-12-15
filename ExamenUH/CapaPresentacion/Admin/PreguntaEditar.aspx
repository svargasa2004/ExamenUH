<%@ Page Title="Editar pregunta" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="PreguntaEditar.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Admin.PreguntaEditar" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-ancha">
        <asp:HyperLink ID="lnkVolver" runat="server" NavigateUrl="~/CapaPresentacion/Admin/Preguntas.aspx" CssClass="enlace">Volver a la lista de preguntas</asp:HyperLink>
        <h1><asp:Literal ID="litTitulo" runat="server"></asp:Literal></h1>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <%-- Maestro: la pregunta --%>
        <asp:Panel ID="pnlPregunta" runat="server" CssClass="formulario">
            <asp:Label runat="server" AssociatedControlID="ddlMateria" Text="Materia"></asp:Label>
            <asp:DropDownList ID="ddlMateria" runat="server"></asp:DropDownList>

            <asp:Label runat="server" AssociatedControlID="txtDescripcion" Text="Pregunta"></asp:Label>
            <%-- ValidateRequestMode="Disabled": permite escribir cosas como List<T> en el texto. --%>
            <asp:TextBox ID="txtDescripcion" runat="server" TextMode="MultiLine" Rows="3" MaxLength="500" ValidateRequestMode="Disabled"></asp:TextBox>

            <div class="acciones">
                <asp:Button ID="btnGuardarPregunta" runat="server" Text="Guardar pregunta" CssClass="btn btn-principal" OnClick="btnGuardarPregunta_Click" />
            </div>
        </asp:Panel>

        <%-- Detalle: sus opciones. Solo aparece cuando la pregunta ya existe. --%>
        <asp:Panel ID="pnlOpciones" runat="server">
            <h2>Opciones</h2>
            <asp:Label ID="lblEstado" runat="server"></asp:Label>

            <div class="tabla">
                <asp:GridView ID="gvOpciones" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                    EmptyDataText="Todavía no tiene opciones." OnRowCommand="gvOpciones_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="Descripcion" HeaderText="Opción" />
                        <asp:TemplateField HeaderText="Correcta">
                            <ItemTemplate><%# (bool)Eval("Correcta") ? "&#10003; Sí" : "" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField>
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CommandName="Editar" CommandArgument='<%# Eval("IdRespuesta") %>' Text="Editar" CssClass="enlace" />
                                <asp:LinkButton runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("IdRespuesta") %>' Text="Eliminar" CssClass="enlace enlace-peligro"
                                    OnClientClick="return confirm('¿Eliminar esta opción?');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <asp:Panel ID="pnlOpcion" runat="server" DefaultButton="btnGuardarOpcion" CssClass="formulario">
                <asp:HiddenField ID="hfIdOpcion" runat="server" Value="0" />
                <asp:Label runat="server" AssociatedControlID="txtOpcion" Text="Texto de la opción"></asp:Label>
                <asp:TextBox ID="txtOpcion" runat="server" MaxLength="300" ValidateRequestMode="Disabled"></asp:TextBox>
                <div class="casilla">
                    <asp:CheckBox ID="chkCorrecta" runat="server" Text="Es la respuesta correcta (las demás se desmarcan solas)" />
                </div>
                <div class="acciones">
                    <asp:Button ID="btnGuardarOpcion" runat="server" Text="Agregar opción" CssClass="btn btn-principal" OnClick="btnGuardarOpcion_Click" />
                    <asp:Button ID="btnCancelarOpcion" runat="server" Text="Cancelar" CssClass="btn btn-secundario" OnClick="btnCancelarOpcion_Click" />
                </div>
            </asp:Panel>
        </asp:Panel>
    </div>
</asp:Content>

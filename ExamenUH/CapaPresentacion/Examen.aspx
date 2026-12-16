<%@ Page Title="Examen" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Examen.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Examen" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <%-- pnlExamen recibe la clase tema-1, tema-2 o tema-3 según la materia. --%>
    <asp:Panel ID="pnlExamen" runat="server" CssClass="examen">
        <div class="examen-cabecera">
            <div class="examen-fila">
                <h1><asp:Literal ID="litMateria" runat="server"></asp:Literal></h1>
                <asp:Label ID="lblProgreso" runat="server"></asp:Label>
            </div>
            <div class="barra"><div id="relleno" runat="server" class="relleno"></div></div>
        </div>

        <div class="examen-cuerpo">
            <asp:Label ID="lblNumero" runat="server" CssClass="pregunta-numero"></asp:Label>
            <asp:Label ID="lblPregunta" runat="server" CssClass="pregunta"></asp:Label>

            <%-- Las opciones se agregan desde el código, sean 2, 4 o las que tenga la pregunta.
                 Las letras A, B, C… las pone la hoja de estilos. --%>
            <asp:RadioButtonList ID="rblOpciones" runat="server" RepeatLayout="UnorderedList" CssClass="opciones"></asp:RadioButtonList>

            <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

            <div class="acciones acciones-separadas">
                <asp:Button ID="btnAnterior" runat="server" Text="Anterior" CssClass="btn btn-secundario" OnClick="btnAnterior_Click" />
                <asp:Button ID="btnSiguiente" runat="server" Text="Siguiente" CssClass="btn btn-principal" OnClick="btnSiguiente_Click" />
            </div>

            <%-- Mapa de preguntas: permite saltar a cualquiera. Las respondidas se ven rellenas. --%>
            <div class="mapa">
                <div class="mapa-titulo">
                    <span>Ir a la pregunta</span>
                    <asp:Label ID="lblRespondidas" runat="server"></asp:Label>
                </div>
                <div class="mapa-puntos">
                    <asp:Repeater ID="rptMapa" runat="server" OnItemCommand="rptMapa_ItemCommand">
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Ir" CommandArgument='<%# Container.ItemIndex %>'
                                CssClass='<%# ClasePunto((int)Eval("IdRespuestaElegida"), Container.ItemIndex) %>'
                                ToolTip='<%# "Pregunta " + (Container.ItemIndex + 1) %>'
                                Text='<%# Container.ItemIndex + 1 %>' />
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>
    </asp:Panel>
</asp:Content>

<%@ Page Title="Inicio" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Inicio" %>
<%@ Import Namespace="ExamenUH.Entidades" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="pagina">
        <div class="saludo">
            <h1><asp:Literal ID="litSaludo" runat="server"></asp:Literal></h1>
            <asp:Label ID="lblIndicacion" runat="server" CssClass="subtitulo"></asp:Label>
        </div>

        <asp:Label ID="lblMensaje" runat="server" EnableViewState="false"></asp:Label>

        <%-- Alumno: una tarjeta por materia, cada una con su color. --%>
        <asp:Panel ID="pnlAlumno" runat="server">
            <div class="materias">
                <asp:Repeater ID="rptMaterias" runat="server" OnItemCommand="rptMaterias_ItemCommand">
                    <ItemTemplate>
                        <div class='materia <%# ClaseTema((int)Eval("IdMateria")) %>'>
                            <div class="materia-portada">
                                <span aria-hidden="true"><%# Server.HtmlEncode(Eval("Nombre").ToString().Substring(0, 1)) %></span>
                            </div>
                            <div class="materia-cuerpo">
                                <h2><%# Server.HtmlEncode(Eval("Nombre").ToString()) %></h2>
                                <p><%# Eval("CantidadPreguntas") %> preguntas. Necesita <%# NotaMinima %> para aprobar.</p>
                                <asp:Button runat="server" Text="Empezar examen" CssClass="btn btn-principal"
                                    CommandName="Empezar" CommandArgument='<%# Eval("IdMateria") %>' />
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </asp:Panel>

        <%-- Profesor y administrador: accesos rápidos. --%>
        <asp:Panel ID="pnlPersonal" runat="server">
            <div class="acciones">
                <asp:HyperLink ID="lnkHistorial" runat="server" NavigateUrl="~/CapaPresentacion/Historial.aspx" CssClass="btn btn-principal">Ver todas las notas</asp:HyperLink>
                <asp:HyperLink ID="lnkPreguntas" runat="server" NavigateUrl="~/CapaPresentacion/Admin/Preguntas.aspx" CssClass="btn btn-secundario">Administrar preguntas</asp:HyperLink>
            </div>
        </asp:Panel>

        <%-- Últimos exámenes: los propios (alumno) o los de todos (profesor y administrador). --%>
        <div class="recientes">
            <h2><asp:Literal ID="litRecientes" runat="server"></asp:Literal></h2>
            <asp:Repeater ID="rptRecientes" runat="server">
                <ItemTemplate>
                    <a class='reciente <%# ClaseTema(((cls_intento)Container.DataItem).IdMateria) %>'
                       href='<%# ResolveUrl("~/CapaPresentacion/Notafinal.aspx?id=" + Eval("IdIntento")) %>'>
                        <span class="reciente-marca" aria-hidden="true"></span>
                        <span class="reciente-texto">
                            <strong><%# Server.HtmlEncode(Eval("Materia").ToString()) %></strong>
                            <small><%# Server.HtmlEncode(DetalleReciente((cls_intento)Container.DataItem)) %></small>
                        </span>
                        <span class='<%# ClaseNota((cls_intento)Container.DataItem) %>'><%# TextoNota((cls_intento)Container.DataItem) %></span>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnlSinRecientes" runat="server" CssClass="vacio">
                Todavía no hay exámenes. Cuando termine uno, su nota aparecerá aquí.
            </asp:Panel>
        </div>
    </div>
</asp:Content>

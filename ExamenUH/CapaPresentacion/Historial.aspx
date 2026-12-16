<%@ Page Title="Historial" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Historial.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Historial" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="pagina">
        <h1><asp:Literal ID="litTitulo" runat="server"></asp:Literal></h1>
        <p class="subtitulo">Abra cualquier examen para ver la corrección pregunta por pregunta.</p>

        <div class="tabla">
            <asp:GridView ID="gvIntentos" runat="server" AutoGenerateColumns="false" CssClass="grid" GridLines="None"
                EmptyDataText="Todavía no hay exámenes registrados.">
                <Columns>
                    <asp:BoundField DataField="FechaInicio" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="Estudiante" HeaderText="Estudiante" />
                    <asp:BoundField DataField="Materia" HeaderText="Materia" />
                    <asp:TemplateField HeaderText="Nota">
                        <ItemTemplate>
                            <span class='<%# ClaseNota((ExamenUH.Entidades.cls_intento)Container.DataItem) %>'><%# TextoNota((ExamenUH.Entidades.cls_intento)Container.DataItem) %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="Estado" HeaderText="Estado" />
                    <asp:HyperLinkField Text="Ver detalle" DataNavigateUrlFields="IdIntento"
                        DataNavigateUrlFormatString="~/CapaPresentacion/Notafinal.aspx?id={0}" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

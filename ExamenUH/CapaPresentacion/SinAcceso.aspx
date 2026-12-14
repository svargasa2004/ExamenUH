<%@ Page Title="Sin acceso" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="SinAcceso.aspx.cs" Inherits="ExamenUH.CapaPresentacion.SinAcceso" %>

<asp:Content ID="Content1" ContentPlaceHolderID="Contenido" runat="server">
    <div class="tarjeta tarjeta-chica centro">
        <h1>Sin acceso</h1>
        <p class="subtitulo">Su usuario no tiene permiso para abrir esa página.</p>
        <asp:HyperLink ID="lnkInicio" runat="server" NavigateUrl="~/CapaPresentacion/Inicio.aspx" CssClass="btn btn-principal">Volver al inicio</asp:HyperLink>
    </div>
</asp:Content>

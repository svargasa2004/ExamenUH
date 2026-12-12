<%@ Page Language="C#" %>
<%-- Al abrir el sitio se manda al login (si ya hay sesión, el login lo pasa al inicio). --%>
<% Response.Redirect("~/CapaPresentacion/Login.aspx"); %>

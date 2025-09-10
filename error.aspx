<%@ Page Title="" Language="C#" MasterPageFile="~/MasterPages/UserMaster.Master" AutoEventWireup="true" CodeBehind="error.aspx.cs" Inherits="MovieTicketingSystem.error" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblError" runat="server" ForeColor="Red" Font-Size="Large"></asp:Label>
<br />
<asp:HyperLink ID="lnkHome" runat="server" NavigateUrl="~/Home.aspx" Text="Return to Home" />
</asp:Content>

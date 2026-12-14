<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String name = request.getParameter("username");
    String role = request.getParameter("role");
    session.setAttribute("user", name);

    if ("farmer".equals(role)) {
        response.sendRedirect("farmer.jsp");
    } else {
        response.sendRedirect("admin.jsp");
    }
%>

<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String errorMsg = "";
    boolean loggedIn = false;

    if (username != null && password != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://billing_mysql:3306/billing_db", "root", "root"
            );
            PreparedStatement ps = con.prepareStatement(
                "SELECT id, full_name, role FROM users WHERE username=? AND password=?"
            );
            ps.setString(1, username.trim());
            ps.setString(2, password.trim());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                session.setAttribute("user",      username);
                session.setAttribute("userFullName", rs.getString("full_name"));
                session.setAttribute("userRole",  rs.getString("role"));
                session.setAttribute("userId",    rs.getInt("id"));
                loggedIn = true;
            } else {
                errorMsg = "Invalid Employee ID or Terminal Key.";
            }
            con.close();
        } catch (Exception e) {
            errorMsg = "Database error: " + e.getMessage();
        }

        if (loggedIn) {
            response.sendRedirect("billing.html");
            return;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>McBilling | Staff Login</title>
    <link rel="stylesheet" href="style.css">
    <style>
        .error-banner {
            background: #fff0f0;
            border: 1.5px solid #ffb3b3;
            color: #c0392b;
            border-radius: 10px;
            padding: 12px 16px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 10px;
            text-align: left;
        }
    </style>
</head>
<body>
<div class="container">
    <div class="logo-container">
        <img src="logo.png" alt="McBilling Logo">
    </div>
    <h1>Welcome Back!</h1>
    <p class="subtitle">Log in to the POS terminal to start serving smiles.</p>

    <% if (!errorMsg.isEmpty()) { %>
    <div class="error-banner">⚠️ <%= errorMsg %></div>
    <% } %>

    <form action="login.jsp" method="post">
        <input type="text"     name="username" placeholder="Employee ID"   required autocomplete="off" value="<%= username != null ? username : "" %>">
        <input type="password" name="password" placeholder="Terminal Key"  required>
        <button type="submit">🔐 Order Up!</button>
    </form>
</div>
</body>
</html>

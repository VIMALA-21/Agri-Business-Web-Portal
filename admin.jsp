<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String dbUrl = "jdbc:oracle:thin:@localhost:1521:orcl";
    String dbUser = "scott";
    String dbPass = "tiger"; 

    String statusMsg = "";

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);

        if (request.getParameter("addBtn") != null) {
            String pName = request.getParameter("pName");
            String cat = request.getParameter("category");
            String type = request.getParameter("type");
            double price = Double.parseDouble(request.getParameter("price"));
            String guide = request.getParameter("guide");

            PreparedStatement ps = con.prepareStatement("INSERT INTO agri_products VALUES ((SELECT NVL(MAX(product_id),100)+1 FROM agri_products), ?, ?, ?, ?, ?)");
            ps.setString(1, pName);
            ps.setString(2, cat);
            ps.setString(3, type);
            ps.setDouble(4, price);
            ps.setString(5, guide);
            ps.executeUpdate();
            statusMsg = "New Product Added Successfully!";
        }

        if (request.getParameter("updateBtn") != null) {
            int id = Integer.parseInt(request.getParameter("pid"));
            double newPrice = Double.parseDouble(request.getParameter("newPrice"));

            PreparedStatement ps = con.prepareStatement("UPDATE agri_products SET price = ? WHERE product_id = ?");
            ps.setDouble(1, newPrice);
            ps.setInt(2, id);
            ps.executeUpdate();
            statusMsg = "Product Price Updated!";
        }

        if (request.getParameter("delBtn") != null) {
            int id = Integer.parseInt(request.getParameter("pid"));

            PreparedStatement ps = con.prepareStatement("DELETE FROM agri_products WHERE product_id = ?");
            ps.setInt(1, id);
            ps.executeUpdate();
            statusMsg = "Product Deleted!";
        }

        con.close();
    } catch (Exception e) {
        statusMsg = "Error: " + e.getMessage();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f6f7; padding: 20px; }
        .header { background: #1b5e20; color: white; padding: 15px; border-radius: 5px; }
        .card { background: white; padding: 15px; margin-top: 15px; border-radius: 5px; border: 1px solid #ddd; }
        input, select { padding: 6px; margin: 5px 0; width: 250px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
        th { background: #e8f5e9; }
        a { color: yellow; float: right; }
    </style>
</head>
<body>
    <div class="header">
        Admin Panel - Agri Business Portal
        <a href="home.html">Logout</a>
    </div>

    <% if (!statusMsg.isEmpty()) { %>
        <div class="card" style="color:green; font-weight:bold;"><%= statusMsg %></div>
    <% } %>

    <div class="card">
        <h3>1. Add New Seed / Medicine</h3>
        <form method="post">
            Product Name: <br><input type="text" name="pName" required><br>
            Category: <br>
            <select name="category">
                <option value="Vegetables">Vegetables</option>
                <option value="Cereals">Cereals</option>
                <option value="Cash Crops">Cash Crops</option>
                <option value="Fruits">Fruits</option>
            </select><br>
            Type: <br>
            <select name="type">
                <option value="Seed">Seed</option>
                <option value="Medicine">Medicine</option>
            </select><br>
            Price (Rs.): <br><input type="number" step="0.01" name="price" required><br>
            Dosage & Usage Guide: <br><input type="text" name="guide" style="width:400px;" required><br><br>
            <button type="submit" name="addBtn">Add Product</button>
        </form>
    </div>

    <div class="card">
        <h3>2. Manage Products (Update Price / Delete)</h3>
        <table>
            <tr>
                <th>ID</th>
                <th>Product Name</th>
                <th>Category</th>
                <th>Type</th>
                <th>Price (Rs.)</th>
                <th>Action</th>
            </tr>
            <%
                try {
                    Class.forName("oracle.jdbc.driver.OracleDriver");
                    Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery("SELECT * FROM agri_products ORDER BY product_id");
                    while (rs.next()) {
                        int pid = rs.getInt(1);
            %>
            <tr>
                <td><%= pid %></td>
                <td><%= rs.getString(2) %></td>
                <td><%= rs.getString(3) %></td>
                <td><%= rs.getString(4) %></td>
                <td>
                    <form method="post" style="margin:0;">
                        <input type="hidden" name="pid" value="<%= pid %>">
                        <input type="number" step="0.01" name="newPrice" value="<%= rs.getDouble(5) %>" style="width:80px;" required>
                        <button type="submit" name="updateBtn">Update</button>
                    </form>
                </td>
                <td>
                    <form method="post" style="margin:0;">
                        <input type="hidden" name="pid" value="<%= pid %>">
                        <button type="submit" name="delBtn">Delete</button>
                    </form>
                </td>
            </tr>
            <%
                    }
                    con.close();
                } catch (Exception e) {
                    out.println("<tr><td colspan='6'>DB Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>

    <div class="card">
        <h3>3. Customer Orders List</h3>
        <table>
            <tr>
                <th>Order ID</th>
                <th>Farmer Name</th>
                <th>Product Purchased</th>
                <th>Quantity</th>
                <th>Total Amount (Rs.)</th>
            </tr>
            <%
                try {
                    Class.forName("oracle.jdbc.driver.OracleDriver");
                    Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery("SELECT * FROM agri_orders ORDER BY order_id DESC");
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt(1) %></td>
                <td><%= rs.getString(2) %></td>
                <td><%= rs.getString(3) %></td>
                <td><%= rs.getInt(4) %></td>
                <td><%= rs.getDouble(5) %></td>
            </tr>
            <%
                    }
                    con.close();
                } catch (Exception e) {
                    out.println("<tr><td colspan='5'>DB Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>
</body>
</html>

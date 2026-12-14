<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String dbUrl = "jdbc:oracle:thin:@localhost:1521:orcl";
    String dbUser = "scott";
    String dbPass = "tiger"; 

    String farmerName = (String) session.getAttribute("user");
    if (farmerName == null) farmerName = "Farmer";

    String msg = "";
    String advice = "";

    if (request.getParameter("buyBtn") != null) {
        String pName = request.getParameter("pName");
        double price = Double.parseDouble(request.getParameter("price"));
        int qty = Integer.parseInt(request.getParameter("qty"));
        double total = price * qty;

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
            PreparedStatement ps = con.prepareStatement("INSERT INTO agri_orders VALUES ((SELECT NVL(MAX(order_id),0)+1 FROM agri_orders), ?, ?, ?, ?)");
            ps.setString(1, farmerName);
            ps.setString(2, pName);
            ps.setInt(3, qty);
            ps.setDouble(4, total);
            ps.executeUpdate();
            con.close();
            msg = "Order Confirmed! Product: " + pName + " | Quantity: " + qty + " | Total Bill: Rs." + total;
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        }
    }

    String soil = request.getParameter("soilType");
    if (soil != null) {
        if (soil.equalsIgnoreCase("Clay")) advice = "Recommended Crop: Paddy (Rice) | Use Hybrid Paddy Seeds.";
        else if (soil.equalsIgnoreCase("Red")) advice = "Recommended Crop: Tomato & Groundnut | Use Organic Seeds & Neem Bio-Pesticide.";
        else if (soil.equalsIgnoreCase("Black")) advice = "Recommended Crop: Cotton | Use Cotton Bollguard Seeds.";
    }

    String catFilter = request.getParameter("catFilter");
    if (catFilter == null) catFilter = "All";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Farmer Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f6f7; padding: 20px; }
        .header { background: #2e7d32; color: white; padding: 15px; border-radius: 5px; }
        .card { background: white; padding: 15px; margin-top: 15px; border-radius: 5px; border: 1px solid #ddd; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
        th { background: #e8f5e9; }
        .msg { color: green; font-weight: bold; }
        a { color: yellow; float: right; }
    </style>
</head>
<body>
    <div class="header">
        Welcome, <%= farmerName %> (Farmer Dashboard)
        <a href="home.html">Logout</a>
    </div>

    <% if (!msg.isEmpty()) { %>
        <div class="card msg"><%= msg %></div>
    <% } %>

    <div class="card">
        <h3>1. Crop Advisory (Search by Soil Type)</h3>
        <form method="get">
            Select Soil Type:
            <select name="soilType">
                <option value="Clay" <%= "Clay".equals(soil) ? "selected" : "" %>>Clay Soil</option>
                <option value="Red" <%= "Red".equals(soil) ? "selected" : "" %>>Red Soil</option>
                <option value="Black" <%= "Black".equals(soil) ? "selected" : "" %>>Black Soil</option>
            </select>
            <button type="submit">Get Advice</button>
        </form>
        <% if (!advice.isEmpty()) { %>
            <p><b>Result:</b> <%= advice %></p>
        <% } %>
    </div>

    <div class="card">
        <h3>2. Certified Seeds & Medicines Store (with Dosage Guidelines)</h3>
        <form method="get">
            Category:
            <select name="catFilter">
                <option value="All" <%= "All".equals(catFilter) ? "selected" : "" %>>All</option>
                <option value="Vegetables" <%= "Vegetables".equals(catFilter) ? "selected" : "" %>>Vegetables</option>
                <option value="Cereals" <%= "Cereals".equals(catFilter) ? "selected" : "" %>>Cereals</option>
                <option value="Cash Crops" <%= "Cash Crops".equals(catFilter) ? "selected" : "" %>>Cash Crops</option>
                <option value="Fruits" <%= "Fruits".equals(catFilter) ? "selected" : "" %>>Fruits</option>
            </select>
            <button type="submit">Search</button>
        </form>

        <table>
            <tr>
                <th>ID</th>
                <th>Product Name</th>
                <th>Category</th>
                <th>Type</th>
                <th>Price (Rs.)</th>
                <th>Dosage & Usage Guide</th>
                <th>Buy Product</th>
            </tr>
            <%
                try {
                    Class.forName("oracle.jdbc.driver.OracleDriver");
                    Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    PreparedStatement ps;
                    if ("All".equals(catFilter)) {
                        ps = con.prepareStatement("SELECT * FROM agri_products ORDER BY product_id");
                    } else {
                        ps = con.prepareStatement("SELECT * FROM agri_products WHERE category = ? ORDER BY product_id");
                        ps.setString(1, catFilter);
                    }
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("product_id") %></td>
                <td><%= rs.getString("product_name") %></td>
                <td><%= rs.getString("category") %></td>
                <td><%= rs.getString("product_type") %></td>
                <td><%= rs.getDouble("price") %></td>
                <td><%= rs.getString("dosage_guide") %></td>
                <td>
                    <form method="post" style="margin:0;">
                        <input type="hidden" name="pName" value="<%= rs.getString("product_name") %>">
                        <input type="hidden" name="price" value="<%= rs.getDouble("price") %>">
                        <input type="number" name="qty" value="1" min="1" style="width:50px;" required>
                        <button type="submit" name="buyBtn">Order</button>
                    </form>
                </td>
            </tr>
            <%
                    }
                    con.close();
                } catch (Exception e) {
                    out.println("<tr><td colspan='7'>DB Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>

    <div class="card">
        <h3>3. My Orders History</h3>
        <table>
            <tr>
                <th>Order ID</th>
                <th>Product Name</th>
                <th>Quantity</th>
                <th>Total Bill (Rs.)</th>
            </tr>
            <%
                try {
                    Class.forName("oracle.jdbc.driver.OracleDriver");
                    Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                    PreparedStatement ps = con.prepareStatement("SELECT * FROM agri_orders WHERE farmer_name = ? ORDER BY order_id DESC");
                    ps.setString(1, farmerName);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt(1) %></td>
                <td><%= rs.getString(3) %></td>
                <td><%= rs.getInt(4) %></td>
                <td><%= rs.getDouble(5) %></td>
            </tr>
            <%
                    }
                    con.close();
                } catch (Exception e) {
                    out.println("<tr><td colspan='4'>DB Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>
</body>
</html>

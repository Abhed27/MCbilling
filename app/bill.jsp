<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.sql.*, org.json.*, java.time.*, java.time.format.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>McBilling | Order Receipt</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --red: #DA291C;
            --yellow: #FFC72C;
            --dark: #1a1a1a;
            --bg: #f0f2f5;
            --white: #fff;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Poppins', sans-serif;
            background: var(--bg);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 30px 20px;
        }

        .receipt-wrap {
            width: 100%;
            max-width: 480px;
        }

        .receipt {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0,0,0,0.12);
        }

        .receipt-header {
            background: var(--dark);
            padding: 28px 30px 22px;
            text-align: center;
            position: relative;
        }
        .receipt-header::after {
            content: '';
            position: absolute;
            bottom: 0; left: 0;
            width: 100%; height: 4px;
            background: var(--yellow);
        }
        .receipt-header img { height: 50px; object-fit: contain; margin-bottom: 8px; }
        .receipt-header h1 { color: var(--yellow); font-size: 24px; font-weight: 800; }
        .receipt-header p { color: #aaa; font-size: 13px; margin-top: 4px; }

        .success-badge {
            background: #e8f5e9;
            border: 2px solid #a5d6a7;
            border-radius: 50px;
            padding: 10px 22px;
            margin: 24px auto 0;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: #2e7d32;
            font-weight: 700;
            font-size: 15px;
        }

        .receipt-body { padding: 24px 30px; }

        .order-meta {
            display: flex;
            justify-content: space-between;
            margin-bottom: 20px;
            font-size: 12px;
            color: #888;
        }
        .order-meta strong { color: var(--dark); font-size: 13px; }

        .divider {
            border: none;
            border-top: 2px dashed #eee;
            margin: 16px 0;
        }

        table { width: 100%; border-collapse: collapse; }
        thead th {
            font-size: 11px;
            text-transform: uppercase;
            color: #aaa;
            letter-spacing: 0.5px;
            padding-bottom: 8px;
            font-weight: 600;
        }
        thead th:last-child { text-align: right; }
        thead th:nth-child(2), thead th:nth-child(3) { text-align: center; }

        tbody tr td {
            padding: 10px 0;
            font-size: 14px;
            border-bottom: 1px solid #f5f5f5;
            vertical-align: middle;
        }
        .item-name { font-weight: 600; color: var(--dark); }
        .item-price { text-align: center; color: #666; }
        .item-qty { text-align: center; }
        .item-qty span {
            background: #f0f0f0;
            padding: 3px 10px;
            border-radius: 20px;
            font-weight: 700;
            font-size: 13px;
        }
        .item-total { text-align: right; font-weight: 700; color: var(--dark); }

        .totals-section { margin-top: 20px; }
        .total-row {
            display: flex;
            justify-content: space-between;
            font-size: 13px;
            color: #888;
            padding: 5px 0;
        }
        .total-row.grand {
            font-size: 22px;
            font-weight: 800;
            color: var(--dark);
            margin-top: 12px;
            padding-top: 12px;
            border-top: 2px solid #eee;
        }
        .total-row.grand span:last-child { color: var(--red); }

        .receipt-footer {
            background: #fafafa;
            border-top: 2px dashed #eee;
            padding: 20px 30px;
            text-align: center;
        }
        .receipt-footer p { font-size: 12px; color: #aaa; margin-bottom: 4px; }
        .receipt-footer .thank-you { font-size: 15px; font-weight: 700; color: var(--dark); margin-bottom: 16px; }

        .actions { display: flex; gap: 12px; margin-top: 16px; }
        .btn-primary {
            flex: 1;
            padding: 14px;
            background: var(--red);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            font-family: inherit;
            text-decoration: none;
            text-align: center;
            transition: background 0.2s, transform 0.15s;
        }
        .btn-primary:hover { background: #c22519; transform: translateY(-1px); }
        .btn-secondary {
            flex: 1;
            padding: 14px;
            background: white;
            color: var(--dark);
            border: 2px solid #eee;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            font-family: inherit;
            text-decoration: none;
            text-align: center;
            transition: all 0.2s;
        }
        .btn-secondary:hover { border-color: var(--yellow); }

        .error-wrap {
            background: white;
            border-radius: 20px;
            padding: 40px 30px;
            text-align: center;
            box-shadow: 0 20px 60px rgba(0,0,0,0.1);
            max-width: 420px;
        }
        .error-wrap h2 { color: var(--red); font-size: 22px; margin: 12px 0 8px; }
        .error-wrap p { color: #888; font-size: 14px; }
        .error-detail { font-size: 11px; color: #ff5252; background: #fff5f5; padding: 10px; border-radius: 8px; margin: 12px 0; text-align: left; }
    </style>
</head>
<body>
<%
    String orderJson = request.getParameter("orderData");
    String grandTotalStr = request.getParameter("grandTotal");

    if (orderJson == null || orderJson.isEmpty() || grandTotalStr == null) {
        response.sendRedirect("billing.html");
        return;
    }

    int grandTotal = Integer.parseInt(grandTotalStr);
    JSONArray items = new JSONArray(orderJson);
    int subtotal = 0;
    for (int i = 0; i < items.length(); i++) {
        JSONObject it = items.getJSONObject(i);
        subtotal += it.getInt("price") * it.getInt("qty");
    }
    int tax = grandTotal - subtotal;
    String timestamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
    int orderNum = (int)(Math.random() * 9000) + 1000;

    boolean dbSuccess = false;
    String errorMsg = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://billing_mysql:3306/billing_db", "root", "root"
        );
        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO bills(item, price, quantity, total) VALUES (?, ?, ?, ?)"
        );
        for (int i = 0; i < items.length(); i++) {
            JSONObject it = items.getJSONObject(i);
            ps.setString(1, it.getString("name"));
            ps.setInt(2, it.getInt("price"));
            ps.setInt(3, it.getInt("qty"));
            ps.setInt(4, it.getInt("price") * it.getInt("qty"));
            ps.addBatch();
        }
        ps.executeBatch();
        con.close();
        dbSuccess = true;
    } catch (Exception e) {
        errorMsg = e.getMessage();
        dbSuccess = false;
    }
%>

<div class="receipt-wrap">
<%
    if (dbSuccess) {
%>
    <div style="text-align:center; margin-bottom: 20px;">
        <span class="success-badge">✅ Order placed successfully!</span>
    </div>

    <div class="receipt">
        <div class="receipt-header">
            <img src="logo.png" alt="McBilling">
            <h1>McBilling</h1>
            <p>Your order receipt</p>
        </div>

        <div class="receipt-body">
            <div class="order-meta">
                <div>
                    <div style="color:#aaa; margin-bottom:2px;">Order No.</div>
                    <strong>#<%= orderNum %></strong>
                </div>
                <div style="text-align:right;">
                    <div style="color:#aaa; margin-bottom:2px;">Date & Time</div>
                    <strong><%= timestamp %></strong>
                </div>
            </div>

            <hr class="divider">

            <table>
                <thead>
                    <tr>
                        <th style="text-align:left">Item</th>
                        <th>Price</th>
                        <th>Qty</th>
                        <th>Total</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (int i = 0; i < items.length(); i++) {
                        JSONObject it = items.getJSONObject(i);
                        int lineTotal = it.getInt("price") * it.getInt("qty");
                    %>
                    <tr>
                        <td class="item-name"><%= it.getString("name") %></td>
                        <td class="item-price">Rs. <%= it.getInt("price") %></td>
                        <td class="item-qty"><span><%= it.getInt("qty") %></span></td>
                        <td class="item-total">Rs. <%= lineTotal %></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>

            <div class="totals-section">
                <div class="total-row">
                    <span>Subtotal</span>
                    <span>Rs. <%= subtotal %></span>
                </div>
                <div class="total-row">
                    <span>GST (5%)</span>
                    <span>Rs. <%= tax %></span>
                </div>
                <div class="total-row grand">
                    <span>TOTAL</span>
                    <span>Rs. <%= grandTotal %></span>
                </div>
            </div>
        </div>

        <div class="receipt-footer">
            <p class="thank-you">🎉 Thank you for your order!</p>
            <p>Powered by McBilling POS</p>
            <div class="actions">
                <a href="billing.html" class="btn-primary">🍔 New Order</a>
                <button onclick="window.print()" class="btn-secondary">🖨 Print Receipt</button>
            </div>
        </div>
    </div>

<% } else { %>

    <div class="error-wrap">
        <div style="font-size: 52px;">⚠️</div>
        <h2>Order Could Not Be Saved</h2>
        <p>The items were processed but couldn't be saved to the database.</p>
        <div class="error-detail"><%= errorMsg != null ? errorMsg : "Unknown error" %></div>
        <a href="billing.html" class="btn-primary" style="display:block; margin-top: 16px;">← Back to Menu</a>
    </div>

<% } %>
</div>

</body>
</html>

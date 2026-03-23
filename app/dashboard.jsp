<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*, java.time.*, java.time.format.*" %>
<%
    // ── Auth check ──
    // String user = (String) session.getAttribute("user");
    // if (user == null) { response.sendRedirect("login.html"); return; }

    String todayRevenue = "0";
    String todayOrders  = "0";
    String totalRevenue = "0";
    String totalOrders  = "0";
    String topItem      = "—";
    String topItemCount = "0";

    List<String[]> topItems   = new ArrayList<>();  // [name, qty, revenue]
    List<String[]> recentBills = new ArrayList<>();  // [id, item, price, qty, total, created_at]
    Map<String, Integer> categoryRev = new LinkedHashMap<>();
    categoryRev.put("Burgers",   0);
    categoryRev.put("Pizza",     0);
    categoryRev.put("Beverages", 0);
    categoryRev.put("Desserts",  0);
    categoryRev.put("Sides",     0);

    // Item → category mapping
    Map<String, String> itemCat = new HashMap<>();
    String[] burgers   = {"Classic Cheeseburger","Spicy Chicken Crunch","Double Smash Burger","Veggie Delight","BBQ Bacon Stack","Mushroom Swiss"};
    String[] pizzas    = {"Pepperoni Feast","Margherita Classic","BBQ Chicken Pizza","Veggie Supreme","Paneer Tikka Pizza"};
    String[] beverages = {"Classic Cola","Mango Smoothie","Iced Coffee","Lemon Mint Cooler","Strawberry Shake","Water Bottle"};
    String[] desserts  = {"Soft Serve Cone","Chocolate Brownie","Apple Pie Pocket","Oreo McFlurry"};
    String[] sides     = {"Classic Fries","Loaded Fries","Onion Rings","Nuggets x6","Coleslaw"};
    for (String s : burgers)   itemCat.put(s, "Burgers");
    for (String s : pizzas)    itemCat.put(s, "Pizza");
    for (String s : beverages) itemCat.put(s, "Beverages");
    for (String s : desserts)  itemCat.put(s, "Desserts");
    for (String s : sides)     itemCat.put(s, "Sides");

    String dbError = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://billing_mysql:3306/billing_db", "root", "root"
        );

        // Today's revenue & orders
        ResultSet rs1 = con.createStatement().executeQuery(
            "SELECT COALESCE(SUM(total),0) AS rev, COUNT(*) AS cnt FROM bills WHERE DATE(created_at)=CURDATE()"
        );
        if (rs1.next()) { todayRevenue = rs1.getString("rev"); todayOrders = rs1.getString("cnt"); }

        // All-time revenue & orders
        ResultSet rs2 = con.createStatement().executeQuery(
            "SELECT COALESCE(SUM(total),0) AS rev, COUNT(*) AS cnt FROM bills"
        );
        if (rs2.next()) { totalRevenue = rs2.getString("rev"); totalOrders = rs2.getString("cnt"); }

        // Top 5 items by quantity sold
        ResultSet rs3 = con.createStatement().executeQuery(
            "SELECT item, SUM(quantity) AS total_qty, SUM(total) AS total_rev " +
            "FROM bills GROUP BY item ORDER BY total_qty DESC LIMIT 5"
        );
        boolean first = true;
        while (rs3.next()) {
            if (first) { topItem = rs3.getString("item"); topItemCount = rs3.getString("total_qty"); first = false; }
            topItems.add(new String[]{
                rs3.getString("item"),
                rs3.getString("total_qty"),
                rs3.getString("total_rev")
            });
        }

        // Recent 10 bills
        ResultSet rs4 = con.createStatement().executeQuery(
            "SELECT id, item, price, quantity, total, created_at FROM bills ORDER BY created_at DESC LIMIT 10"
        );
        while (rs4.next()) {
            recentBills.add(new String[]{
                rs4.getString("id"),
                rs4.getString("item"),
                rs4.getString("price"),
                rs4.getString("quantity"),
                rs4.getString("total"),
                rs4.getString("created_at")
            });
        }

        // Category revenue breakdown
        ResultSet rs5 = con.createStatement().executeQuery(
            "SELECT item, SUM(total) AS rev FROM bills GROUP BY item"
        );
        while (rs5.next()) {
            String iName = rs5.getString("item");
            int    iRev  = rs5.getInt("rev");
            String cat   = itemCat.getOrDefault(iName, null);
            if (cat != null && categoryRev.containsKey(cat)) {
                categoryRev.put(cat, categoryRev.get(cat) + iRev);
            }
        }

        con.close();
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    // Max category value for bar chart scaling
    int maxCatRev = 1;
    for (int v : categoryRev.values()) if (v > maxCatRev) maxCatRev = v;
    String now = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>McBilling | Sales Dashboard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&family=Noto+Color+Emoji&display=swap" rel="stylesheet">
    <style>
        :root {
            --red: #DA291C; --yellow: #FFC72C; --dark: #1a1a1a;
            --bg: #f0f2f5; --card: #fff;
            --green: #27ae60; --blue: #2980b9; --purple: #8e44ad;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Poppins', 'Noto Color Emoji', sans-serif; background: var(--bg); min-height: 100vh; }

        /* TOP BAR */
        .topbar {
            background: var(--dark); color: white;
            padding: 0 28px; height: 56px;
            display: flex; align-items: center; justify-content: space-between;
            border-bottom: 3px solid var(--yellow); position: sticky; top: 0; z-index: 100;
        }
        .topbar-brand { display: flex; align-items: center; gap: 12px; }
        .topbar-brand img { height: 38px; object-fit: contain; }
        .topbar-brand span { font-size: 18px; font-weight: 800; color: var(--yellow); }
        .topbar-nav { display: flex; gap: 8px; }
        .nav-btn {
            padding: 7px 16px; border-radius: 8px; border: none;
            font-family: inherit; font-size: 13px; font-weight: 600;
            cursor: pointer; text-decoration: none; display: inline-block;
            transition: all 0.2s;
        }
        .nav-btn.active { background: var(--yellow); color: var(--dark); }
        .nav-btn.ghost { background: #292929; color: #aaa; }
        .nav-btn.ghost:hover { background: #383838; color: white; }
        .topbar-right { font-size: 12px; color: #666; }

        /* PAGE */
        .page { padding: 28px; max-width: 1300px; margin: 0 auto; }
        .page-title { font-size: 24px; font-weight: 800; color: var(--dark); margin-bottom: 6px; }
        .page-sub { color: #888; font-size: 13px; margin-bottom: 28px; }

        /* STAT CARDS */
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 28px; }
        .stat-card {
            background: var(--card); border-radius: 18px;
            padding: 22px 24px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.06);
            border-top: 4px solid transparent;
            position: relative; overflow: hidden;
            transition: transform 0.2s;
        }
        .stat-card:hover { transform: translateY(-3px); }
        .stat-card.red   { border-top-color: var(--red); }
        .stat-card.yellow{ border-top-color: var(--yellow); }
        .stat-card.green { border-top-color: var(--green); }
        .stat-card.purple{ border-top-color: var(--purple); }
        .stat-icon {
            width: 54px; height: 54px; border-radius: 14px;
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 16px; flex-shrink: 0;
        }
        .stat-icon svg { width: 28px; height: 28px; }
        .stat-card.red    .stat-icon { background: rgba(218,41,28,0.1);  color: var(--red); }
        .stat-card.yellow .stat-icon { background: rgba(255,199,44,0.18); color: #b8860b; }
        .stat-card.green  .stat-icon { background: rgba(39,174,96,0.12);  color: var(--green); }
        .stat-card.purple .stat-icon { background: rgba(142,68,173,0.12); color: var(--purple); }
        .stat-label { font-size: 12px; color: #aaa; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 4px; }
        .stat-value { font-size: 28px; font-weight: 800; color: var(--dark); line-height: 1; }
        .stat-sub { font-size: 12px; color: #bbb; margin-top: 6px; }

        /* BOTTOM GRID */
        .bottom-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 28px; }

        /* CARD */
        .card {
            background: var(--card); border-radius: 18px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.06); overflow: hidden;
        }
        .card-head {
            padding: 18px 22px 14px;
            border-bottom: 1px solid #f0f0f0;
            display: flex; align-items: center; justify-content: space-between;
        }
        .card-head h3 { font-size: 15px; font-weight: 700; color: var(--dark); }
        .card-head span { font-size: 11px; color: #aaa; }
        .card-body { padding: 18px 22px; }

        /* TOP ITEMS */
        .top-item-row {
            display: flex; align-items: center; gap: 12px;
            padding: 10px 0; border-bottom: 1px solid #f8f8f8;
        }
        .top-item-row:last-child { border-bottom: none; }
        .rank {
            width: 28px; height: 28px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 12px; font-weight: 800; flex-shrink: 0;
        }
        .rank.r1 { background: #fff3cd; color: #856404; }
        .rank.r2 { background: #e9ecef; color: #495057; }
        .rank.r3 { background: #f0e6ff; color: #6f42c1; }
        .rank.r4, .rank.r5 { background: #f8f9fa; color: #888; }
        .top-item-name { flex: 1; font-size: 13px; font-weight: 600; color: var(--dark); }
        .top-item-qty { font-size: 12px; color: #888; font-weight: 500; }
        .top-item-rev { font-size: 13px; font-weight: 700; color: var(--green); white-space: nowrap; }

        /* CATEGORY BARS */
        .cat-row { margin-bottom: 16px; }
        .cat-row:last-child { margin-bottom: 0; }
        .cat-row-head { display: flex; justify-content: space-between; margin-bottom: 6px; }
        .cat-name { font-size: 13px; font-weight: 600; color: var(--dark); }
        .cat-rev { font-size: 12px; color: #888; }
        .bar-track { height: 10px; background: #f0f0f0; border-radius: 10px; overflow: hidden; }
        .bar-fill { height: 100%; border-radius: 10px; transition: width 1s ease; }
        .bar-burgers   { background: linear-gradient(90deg, #DA291C, #ff7043); }
        .bar-pizza     { background: linear-gradient(90deg, #e67e22, #f39c12); }
        .bar-beverages { background: linear-gradient(90deg, #2980b9, #27ae60); }
        .bar-desserts  { background: linear-gradient(90deg, #8e44ad, #e91e8c); }
        .bar-sides     { background: linear-gradient(90deg, #27ae60, #2ecc71); }

        /* RECENT BILLS TABLE */
        .full-card { margin-bottom: 28px; }
        table { width: 100%; border-collapse: collapse; }
        thead th {
            font-size: 11px; text-transform: uppercase; color: #aaa;
            letter-spacing: 0.5px; padding: 10px 16px; text-align: left;
            background: #fafafa; font-weight: 600;
        }
        tbody tr { transition: background 0.15s; }
        tbody tr:hover { background: #fafafa; }
        tbody td {
            padding: 12px 16px; font-size: 13px; color: var(--dark);
            border-bottom: 1px solid #f5f5f5; vertical-align: middle;
        }
        .badge-id {
            background: #f0f0f0; color: #888; font-size: 11px;
            padding: 3px 8px; border-radius: 6px; font-weight: 600;
        }
        .total-cell { font-weight: 700; color: var(--green); }
        .empty-row td { text-align: center; color: #bbb; padding: 40px; font-size: 14px; }

        /* Error */
        .db-error {
            background: #fff5f5; border: 1px solid #ffcdd2;
            border-radius: 12px; padding: 16px 20px; margin-bottom: 20px;
            font-size: 13px; color: #c62828;
        }

        /* animated number */
        @keyframes fadeUp {
            from { opacity: 0; transform: translateY(8px); }
            to   { opacity: 1; transform: translateY(0); }
        }
        .stat-card { animation: fadeUp 0.4s ease both; }
        .stat-card:nth-child(1) { animation-delay: 0.05s; }
        .stat-card:nth-child(2) { animation-delay: 0.10s; }
        .stat-card:nth-child(3) { animation-delay: 0.15s; }
        .stat-card:nth-child(4) { animation-delay: 0.20s; }
    </style>
</head>
<body>

<!-- TOP BAR -->
<div class="topbar">
    <div class="topbar-brand">
        <img src="logo.png" alt="McBilling">
        <span>McBilling POS</span>
    </div>
    <div class="topbar-nav">
        <a href="billing.html" class="nav-btn ghost">🍔 POS Terminal</a>
        <a href="dashboard.jsp" class="nav-btn active">📊 Dashboard</a>
    </div>
    <div class="topbar-right">Last refreshed: <%= now %></div>
</div>

<div class="page">
    <div class="page-title">Sales Analytics Dashboard</div>
    <div class="page-sub">Live data pulled from your MySQL database — all metrics update on every page load.</div>

    <% if (dbError != null) { %>
    <div class="db-error">⚠️ Database Error: <%= dbError %> — Make sure the billing_mysql container is running.</div>
    <% } %>

    <!-- STAT CARDS -->
    <div class="stats-grid">
        <div class="stat-card red">
            <div class="stat-icon">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="6" y1="4" x2="18" y2="4"/><line x1="6" y1="9" x2="18" y2="9"/>
                    <path d="M6 4h4a4 4 0 0 1 0 8H6l9 8"/>
                </svg>
            </div>
            <div class="stat-label">Today's Revenue</div>
            <div class="stat-value">Rs. <%= todayRevenue %></div>
            <div class="stat-sub">From today's orders</div>
        </div>
        <div class="stat-card yellow">
            <div class="stat-icon">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/>
                    <rect x="9" y="3" width="6" height="4" rx="1"/>
                    <path d="M9 12h6M9 16h4"/>
                </svg>
            </div>
            <div class="stat-label">Today's Orders</div>
            <div class="stat-value"><%= todayOrders %></div>
            <div class="stat-sub">Items billed today</div>
        </div>
        <div class="stat-card green">
            <div class="stat-icon">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <polyline points="23 6 13.5 15.5 8.5 10.5 1 18"/>
                    <polyline points="17 6 23 6 23 12"/>
                </svg>
            </div>
            <div class="stat-label">Total Revenue (All Time)</div>
            <div class="stat-value">Rs. <%= totalRevenue %></div>
            <div class="stat-sub">Since system went live</div>
        </div>
        <div class="stat-card purple">
            <div class="stat-icon">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6"/>
                    <path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18"/>
                    <path d="M4 22h16"/>
                    <path d="M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22"/>
                    <path d="M14 14.66V17c0 .55.47.98.97 1.21C16.15 18.75 17 20.24 17 22"/>
                    <path d="M18 2H6v7a6 6 0 0 0 12 0V2z"/>
                </svg>
            </div>
            <div class="stat-label">Best Seller</div>
            <div class="stat-value" style="font-size:16px; margin-top:4px;"><%= topItem %></div>
            <div class="stat-sub"><%= topItemCount %> units sold</div>
        </div>
    </div>

    <!-- BOTTOM GRID: Top Items + Category Breakdown -->
    <div class="bottom-grid">

        <!-- Top 5 Items -->
        <div class="card">
            <div class="card-head">
                <h3>Top Selling Items</h3>
                <span>By quantity sold</span>
            </div>
            <div class="card-body">
                <% if (topItems.isEmpty()) { %>
                <div style="text-align:center; color:#bbb; padding:30px 0; font-size:14px;">No sales data yet.<br>Place an order first!</div>
                <% } %>
                <% String[] rankClasses = {"r1","r2","r3","r4","r5"};
                   String[] medals = {"🥇","🥈","🥉","4","5"};
                   for (int i = 0; i < topItems.size(); i++) {
                       String[] it = topItems.get(i); %>
                <div class="top-item-row">
                    <div class="rank <%= rankClasses[i] %>"><%= medals[i] %></div>
                    <div class="top-item-name"><%= it[0] %></div>
                    <div class="top-item-qty"><%= it[1] %> sold</div>
                    <div class="top-item-rev">Rs. <%= it[2] %></div>
                </div>
                <% } %>
            </div>
        </div>

        <!-- Category Revenue Bars -->
        <div class="card">
            <div class="card-head">
                <h3>Revenue by Category</h3>
                <span>All-time breakdown (Rs.)</span>
            </div>
            <div class="card-body">
                <%
                String[] catKeys   = {"Burgers","Pizza","Beverages","Desserts","Sides"};
                String[] barClasses= {"bar-burgers","bar-pizza","bar-beverages","bar-desserts","bar-sides"};
                String[] catEmojis = {"🍔","🍕","🥤","🍦","🍟"};
                for (int i = 0; i < catKeys.length; i++) {
                    String cat = catKeys[i];
                    int rev = categoryRev.getOrDefault(cat, 0);
                    int pct = (int)((double) rev / maxCatRev * 100);
                %>
                <div class="cat-row">
                    <div class="cat-row-head">
                        <span class="cat-name"><%= catEmojis[i] %> <%= cat %></span>
                        <span class="cat-rev">Rs. <%= rev %></span>
                    </div>
                    <div class="bar-track">
                        <div class="bar-fill <%= barClasses[i] %>" style="width:<%= pct %>%"></div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>

    </div>

    <!-- RECENT BILLS TABLE -->
    <div class="card full-card">
        <div class="card-head">
            <h3>Recent Bill Entries</h3>
            <span>Last 10 records from billing_db</span>
        </div>
        <table>
            <thead>
                <tr>
                    <th>#ID</th>
                    <th>Item Name</th>
                    <th>Unit Price</th>
                    <th>Qty</th>
                    <th>Line Total</th>
                    <th>Billed At</th>
                </tr>
            </thead>
            <tbody>
                <% if (recentBills.isEmpty()) { %>
                <tr class="empty-row">
                    <td colspan="6">📭 No bills found. Place an order from the POS Terminal!</td>
                </tr>
                <% }
                   for (String[] b : recentBills) { %>
                <tr>
                    <td><span class="badge-id">#<%= b[0] %></span></td>
                    <td><strong><%= b[1] %></strong></td>
                    <td>Rs. <%= b[2] %></td>
                    <td><%= b[3] %></td>
                    <td class="total-cell">Rs. <%= b[4] %></td>
                    <td><%= b[5] %></td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>

</div>
</body>
</html>

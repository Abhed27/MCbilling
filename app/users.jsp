<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // ── Auth: only admins can access this page ──
    String role = (String) session.getAttribute("userRole");
    String loggedUser = (String) session.getAttribute("user");
    if (loggedUser == null) { response.sendRedirect("login.html"); return; }
    if (!"admin".equals(role)) { response.sendRedirect("billing.html"); return; }

    String action  = request.getParameter("action");
    String msgText = "";
    String msgType = ""; // "success" or "error"

    // ── DB connection helper ──
    Connection con = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://billing_mysql:3306/billing_db","root","root");

        // ADD user
        if ("add".equals(action)) {
            String uname    = request.getParameter("username").trim();
            String upass    = request.getParameter("password").trim();
            String ufull    = request.getParameter("full_name").trim();
            String urole    = request.getParameter("role");
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO users (username, password, full_name, role) VALUES (?,?,?,?)");
            ps.setString(1, uname); ps.setString(2, upass);
            ps.setString(3, ufull); ps.setString(4, urole);
            ps.executeUpdate();
            msgText = "User '" + uname + "' added successfully!";
            msgType = "success";
        }

        // DELETE user
        if ("delete".equals(action)) {
            int uid = Integer.parseInt(request.getParameter("id"));
            PreparedStatement ps = con.prepareStatement("DELETE FROM users WHERE id=? AND username != 'admin'");
            ps.setInt(1, uid);
            int rows = ps.executeUpdate();
            msgText = rows > 0 ? "User deleted." : "Cannot delete the main admin account.";
            msgType = rows > 0 ? "success" : "error";
        }

        // EDIT user (password / full_name / role)
        if ("edit".equals(action)) {
            int uid     = Integer.parseInt(request.getParameter("id"));
            String upass = request.getParameter("password").trim();
            String ufull = request.getParameter("full_name").trim();
            String urole = request.getParameter("role");
            if (!upass.isEmpty()) {
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE users SET password=?, full_name=?, role=? WHERE id=?");
                ps.setString(1, upass); ps.setString(2, ufull);
                ps.setString(3, urole); ps.setInt(4, uid);
                ps.executeUpdate();
            } else {
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE users SET full_name=?, role=? WHERE id=?");
                ps.setString(1, ufull); ps.setString(2, urole); ps.setInt(3, uid);
                ps.executeUpdate();
            }
            msgText = "User updated successfully!";
            msgType = "success";
        }

        // FETCH all users
        List<String[]> users = new ArrayList<>();
        ResultSet rs = con.createStatement().executeQuery(
            "SELECT id, username, full_name, role, created_at FROM users ORDER BY id");
        while (rs.next()) {
            users.add(new String[]{
                rs.getString("id"), rs.getString("username"),
                rs.getString("full_name"), rs.getString("role"), rs.getString("created_at")
            });
        }
        con.close();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>McBilling | User Management</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --red:#DA291C; --yellow:#FFC72C; --dark:#1a1a1a;
            --bg:#f0f2f5; --card:#fff; --green:#27ae60; --purple:#8e44ad;
        }
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Poppins',sans-serif; background:var(--bg); min-height:100vh; }

        /* TOPBAR */
        .topbar {
            background:var(--dark); color:white;
            padding:0 28px; height:56px;
            display:flex; align-items:center; justify-content:space-between;
            border-bottom:3px solid var(--yellow); position:sticky; top:0; z-index:100;
        }
        .topbar-brand { display:flex; align-items:center; gap:12px; }
        .topbar-brand img { height:38px; object-fit:contain; }
        .topbar-brand span { font-size:18px; font-weight:800; color:var(--yellow); }
        .topbar-nav { display:flex; gap:8px; }
        .nav-btn {
            padding:7px 16px; border-radius:8px; border:none;
            font-family:inherit; font-size:13px; font-weight:600;
            cursor:pointer; text-decoration:none; display:inline-block; transition:all 0.2s;
        }
        .nav-btn.active  { background:var(--yellow); color:var(--dark); }
        .nav-btn.ghost   { background:#292929; color:#aaa; }
        .nav-btn.ghost:hover { background:#383838; color:white; }

        /* PAGE */
        .page { padding:28px; max-width:1100px; margin:0 auto; }
        .page-title  { font-size:24px; font-weight:800; color:var(--dark); margin-bottom:4px; }
        .page-sub    { color:#888; font-size:13px; margin-bottom:28px; }

        /* ALERT BANNER */
        .alert { padding:14px 20px; border-radius:12px; font-size:13px; font-weight:600; margin-bottom:20px; display:flex; align-items:center; gap:10px; }
        .alert.success { background:#e8f5e9; border:1.5px solid #a5d6a7; color:#2e7d32; }
        .alert.error   { background:#fff3f3; border:1.5px solid #ffb3b3; color:#c0392b; }

        /* GRID LAYOUT */
        .layout { display:grid; grid-template-columns:340px 1fr; gap:24px; align-items:start; }

        /* FORM CARD */
        .card {
            background:var(--card); border-radius:18px;
            box-shadow:0 4px 20px rgba(0,0,0,0.06); overflow:hidden;
        }
        .card-head {
            padding:18px 22px 14px; border-bottom:1px solid #f0f0f0;
            display:flex; align-items:center; gap:10px;
        }
        .card-head h3 { font-size:15px; font-weight:700; color:var(--dark); }
        .card-head .icon-box {
            width:36px; height:36px; border-radius:10px;
            display:flex; align-items:center; justify-content:center;
        }
        .card-head .icon-box svg { width:18px; height:18px; }
        .card-body { padding:22px; }

        .form-group { margin-bottom:16px; }
        .form-group label { display:block; font-size:12px; font-weight:600; color:#666; margin-bottom:6px; text-transform:uppercase; letter-spacing:0.4px; }
        .form-group input, .form-group select {
            width:100%; padding:12px 14px; border:2px solid #eee; border-radius:10px;
            font-family:inherit; font-size:14px; color:var(--dark); background:#fdfdfd;
            transition:border-color 0.2s; outline:none;
        }
        .form-group input:focus, .form-group select:focus { border-color:var(--yellow); background:#fff; }
        .role-select option[value="admin"]   { color:var(--red); font-weight:700; }
        .role-select option[value="cashier"] { color:var(--green); }

        .btn-add {
            width:100%; padding:14px; background:var(--red); color:white;
            border:none; border-radius:12px; font-size:15px; font-weight:700;
            cursor:pointer; font-family:inherit; transition:all 0.2s;
            box-shadow:0 4px 14px rgba(218,41,28,0.25);
        }
        .btn-add:hover { background:#c22519; transform:translateY(-1px); }

        /* USERS TABLE */
        table { width:100%; border-collapse:collapse; }
        thead th {
            font-size:11px; text-transform:uppercase; color:#aaa;
            letter-spacing:0.5px; padding:12px 16px; text-align:left;
            background:#fafafa; font-weight:600;
        }
        tbody tr { transition:background 0.15s; }
        tbody tr:hover { background:#fafafa; }
        tbody td { padding:14px 16px; font-size:13px; color:var(--dark); border-bottom:1px solid #f5f5f5; vertical-align:middle; }
        .empty-row td { text-align:center; color:#bbb; padding:40px; }

        .role-badge {
            display:inline-flex; align-items:center; gap:5px;
            padding:4px 12px; border-radius:20px; font-size:12px; font-weight:700;
        }
        .role-badge.admin     { background:rgba(218,41,28,0.12); color:#DA291C; }
        .role-badge.cashier   { background:rgba(39,174,96,0.12);  color:#27ae60; }
        .role-badge.manager   { background:rgba(41,128,185,0.12);  color:#2980b9; }
        .role-badge.cleaner   { background:rgba(230,126,34,0.12);  color:#e67e22; }
        .role-badge.assistant { background:rgba(142,68,173,0.12);  color:#8e44ad; }

        .user-avatar {
            width:36px; height:36px; border-radius:50%;
            display:flex; align-items:center; justify-content:center;
            font-size:14px; font-weight:800; color:white; flex-shrink:0;
        }
        .user-cell { display:flex; align-items:center; gap:10px; }
        .user-info { line-height:1.3; }
        .user-name { font-weight:700; color:var(--dark); }
        .user-id   { font-size:11px; color:#aaa; }

        /* ACTION BUTTONS */
        .action-btns { display:flex; gap:8px; }
        .btn-edit, .btn-del {
            padding:6px 14px; border-radius:8px; border:none; font-family:inherit;
            font-size:12px; font-weight:600; cursor:pointer; transition:all 0.2s;
        }
        .btn-edit { background:#f0f0f0; color:#555; }
        .btn-edit:hover { background:var(--yellow); color:var(--dark); }
        .btn-del  { background:#fff0f0; color:var(--red); }
        .btn-del:hover { background:var(--red); color:white; }

        /* MODAL */
        .modal-overlay {
            display:none; position:fixed; inset:0;
            background:rgba(0,0,0,0.5); z-index:1000;
            align-items:center; justify-content:center;
        }
        .modal-overlay.show { display:flex; }
        .modal {
            background:white; border-radius:20px; padding:28px;
            width:420px; box-shadow:0 20px 60px rgba(0,0,0,0.2);
            animation:modalIn 0.2s ease;
        }
        @keyframes modalIn { from { opacity:0; transform:scale(0.95); } to { opacity:1; transform:scale(1); } }
        .modal h3 { font-size:18px; font-weight:800; margin-bottom:6px; color:var(--dark); }
        .modal p  { font-size:13px; color:#888; margin-bottom:20px; }
        .modal-footer { display:flex; gap:10px; margin-top:20px; }
        .btn-confirm { flex:1; padding:12px; background:var(--yellow); color:var(--dark); border:none; border-radius:10px; font-weight:700; font-size:14px; cursor:pointer; font-family:inherit; transition:all 0.2s; }
        .btn-confirm:hover { background:#e6a800; }
        .btn-cancel  { flex:1; padding:12px; background:#f0f0f0; color:#555; border:none; border-radius:10px; font-weight:600; font-size:14px; cursor:pointer; font-family:inherit; }
        .btn-cancel:hover  { background:#e0e0e0; }

        /* STATS ROW */
        .stats-row { display:flex; gap:16px; margin-bottom:24px; }
        .mini-stat {
            flex:1; background:var(--card); border-radius:14px; padding:16px 20px;
            box-shadow:0 4px 14px rgba(0,0,0,0.05); display:flex; align-items:center; gap:14px;
        }
        .mini-stat-icon { width:42px; height:42px; border-radius:12px; display:flex; align-items:center; justify-content:center; }
        .mini-stat-icon svg { width:22px; height:22px; }
        .mini-stat-label { font-size:11px; color:#aaa; font-weight:600; text-transform:uppercase; letter-spacing:0.4px; }
        .mini-stat-value { font-size:22px; font-weight:800; color:var(--dark); }
    </style>
</head>
<body>

<!-- TOPBAR -->
<div class="topbar">
    <div class="topbar-brand">
        <img src="logo.png" alt="McBilling">
        <span>McBilling POS</span>
    </div>
    <div class="topbar-nav">
        <a href="billing.html"  class="nav-btn ghost">🍔 POS Terminal</a>
        <a href="dashboard.jsp" class="nav-btn ghost">📊 Dashboard</a>
        <a href="users.jsp"     class="nav-btn active">👥 Users</a>
    </div>
    <div style="font-size:12px; color:#666;">
        Logged in as <strong style="color:#fff"><%= loggedUser %></strong>
        &nbsp;|&nbsp;
        <a href="login.html" style="color:#aaa; text-decoration:none; font-size:12px;">⎋ Logout</a>
    </div>
</div>

<div class="page">
    <div class="page-title">👥 User Management</div>
    <div class="page-sub">Add, edit or remove staff accounts. Only admins can access this page.</div>

    <% if (!msgText.isEmpty()) { %>
    <div class="alert <%= msgType %>">
        <%= "success".equals(msgType) ? "✅" : "⚠️" %> <%= msgText %>
    </div>
    <% } %>

    <!-- STATS ROW -->
    <div class="stats-row">
        <div class="mini-stat">
            <div class="mini-stat-icon" style="background:rgba(218,41,28,0.1); color:#DA291C;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/>
                    <path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
            </div>
            <div>
                <div class="mini-stat-label">Total Users</div>
                <div class="mini-stat-value"><%= users.size() %></div>
            </div>
        </div>
        <div class="mini-stat">
            <div class="mini-stat-icon" style="background:rgba(218,41,28,0.1); color:#DA291C;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="8" r="4"/><path d="M20 21a8 8 0 1 0-16 0"/>
                    <path d="M16 11l2 2 4-4"/>
                </svg>
            </div>
            <div>
                <div class="mini-stat-label">Admins</div>
                <div class="mini-stat-value">
                    <%= users.stream().filter(u -> "admin".equals(u[3])).count() %>
                </div>
            </div>
        </div>
        <div class="mini-stat">
            <div class="mini-stat-icon" style="background:rgba(41,128,185,0.12); color:#2980b9;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>
                </svg>
            </div>
            <div>
                <div class="mini-stat-label">Staff (non-admin)</div>
                <div class="mini-stat-value">
                    <%= users.stream().filter(u -> !"admin".equals(u[3])).count() %>
                </div>
            </div>
        </div>
    </div>

    <div class="layout">

        <!-- ADD USER FORM -->
        <div class="card">
            <div class="card-head">
                <div class="icon-box" style="background:rgba(218,41,28,0.1); color:#DA291C;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/>
                    </svg>
                </div>
                <h3>Add New User</h3>
            </div>
            <div class="card-body">
                <form action="users.jsp" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text" name="full_name" placeholder="e.g. Rahul Sharma" required>
                    </div>
                    <div class="form-group">
                        <label>Employee ID (Username)</label>
                        <input type="text" name="username" placeholder="e.g. rahul01" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="password" name="password" placeholder="Set a strong password" required>
                    </div>
                    <div class="form-group">
                        <label>Role</label>
                        <select name="role" class="role-select">
                            <option value="cashier">🟢 Cashier</option>
                            <option value="manager">🔵 Manager</option>
                            <option value="assistant">🟣 Assistant</option>
                            <option value="cleaner">🟠 Cleaner</option>
                            <option value="admin">🔴 Admin</option>
                        </select>
                    </div>
                    <button type="submit" class="btn-add">➕ Add User</button>
                </form>
            </div>
        </div>

        <!-- USERS TABLE -->
        <div class="card">
            <div class="card-head">
                <div class="icon-box" style="background:rgba(255,199,44,0.18); color:#b8860b;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                    </svg>
                </div>
                <h3>All Staff Accounts</h3>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Staff Member</th>
                        <th>Username</th>
                        <th>Role</th>
                        <th>Joined</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (users.isEmpty()) { %>
                    <tr class="empty-row"><td colspan="5">No users found.</td></tr>
                    <% }
                       String[] avatarColors = {"#DA291C","#2980b9","#27ae60","#8e44ad","#e67e22","#16a085"};
                       int ci = 0;
                       for (String[] u : users) {
                           String avatarColor = avatarColors[ci % avatarColors.length]; ci++;
                           String initial = u[2].substring(0,1).toUpperCase();
                           boolean isCurrentUser = u[1].equals(loggedUser);
                    %>
                    <tr>
                        <td>
                            <div class="user-cell">
                                <div class="user-avatar" style="background:<%= avatarColor %>"><%= initial %></div>
                                <div class="user-info">
                                    <div class="user-name"><%= u[2] %> <%= isCurrentUser ? "<span style='font-size:10px;color:#aaa;'>(you)</span>" : "" %></div>
                                    <div class="user-id">#<%= u[0] %></div>
                                </div>
                            </div>
                        </td>
                        <td><code style="background:#f5f5f5; padding:3px 8px; border-radius:6px; font-size:12px;"><%= u[1] %></code></td>
                        <td><span class="role-badge <%= u[3] %>">
                            <%
                                String roleLabel;
                                switch(u[3]) {
                                    case "admin":     roleLabel = "🔴 Admin";     break;
                                    case "manager":   roleLabel = "🔵 Manager";   break;
                                    case "assistant": roleLabel = "🟣 Assistant"; break;
                                    case "cleaner":   roleLabel = "🟠 Cleaner";   break;
                                    default:          roleLabel = "🟢 Cashier";   break;
                                }
                            %><%= roleLabel %></span></td>
                        <td style="color:#aaa; font-size:12px;"><%= u[4] != null ? u[4].substring(0,10) : "—" %></td>
                        <td>
                            <div class="action-btns">
                                <button class="btn-edit" onclick="openEdit('<%= u[0] %>','<%= u[1] %>','<%= u[2].replace("'", "\\'") %>','<%= u[3] %>')">✏️ Edit</button>
                                <% if (!u[1].equals("admin")) { %>
                                <button class="btn-del" onclick="openDelete('<%= u[0] %>','<%= u[1] %>')">🗑</button>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>

    </div><!-- /layout -->
</div><!-- /page -->

<!-- EDIT MODAL -->
<div class="modal-overlay" id="editModal">
    <div class="modal">
        <h3>✏️ Edit User</h3>
        <p>Update the details for <strong id="editUsername"></strong></p>
        <form action="users.jsp" method="post">
            <input type="hidden" name="action" value="edit">
            <input type="hidden" name="id" id="editId">
            <div class="form-group">
                <label>Full Name</label>
                <input type="text" name="full_name" id="editFullName" required>
            </div>
            <div class="form-group">
                <label>New Password <span style="color:#aaa; font-weight:400;">(leave blank to keep current)</span></label>
                <input type="password" name="password" placeholder="New password...">
            </div>
            <div class="form-group">
                <label>Role</label>
                <select name="role" id="editRole" class="role-select">
                    <option value="cashier">🟢 Cashier</option>
                    <option value="manager">🔵 Manager</option>
                    <option value="assistant">🟣 Assistant</option>
                    <option value="cleaner">🟠 Cleaner</option>
                    <option value="admin">🔴 Admin</option>
                </select>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-cancel" onclick="closeModal('editModal')">Cancel</button>
                <button type="submit" class="btn-confirm">💾 Save Changes</button>
            </div>
        </form>
    </div>
</div>

<!-- DELETE CONFIRM MODAL -->
<div class="modal-overlay" id="deleteModal">
    <div class="modal">
        <div style="font-size:48px; margin-bottom:12px;">🗑️</div>
        <h3>Delete User?</h3>
        <p>Are you sure you want to remove <strong id="deleteUsername"></strong>?<br>This action cannot be undone.</p>
        <form action="users.jsp" method="post">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="id" id="deleteId">
            <div class="modal-footer">
                <button type="button" class="btn-cancel" onclick="closeModal('deleteModal')">Cancel</button>
                <button type="submit" class="btn-confirm" style="background:#DA291C; color:white;">🗑 Delete</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openEdit(id, username, fullName, role) {
        document.getElementById('editId').value = id;
        document.getElementById('editUsername').textContent = username;
        document.getElementById('editFullName').value = fullName;
        document.getElementById('editRole').value = role;
        document.getElementById('editModal').classList.add('show');
    }
    function openDelete(id, username) {
        document.getElementById('deleteId').value = id;
        document.getElementById('deleteUsername').textContent = username;
        document.getElementById('deleteModal').classList.add('show');
    }
    function closeModal(id) {
        document.getElementById(id).classList.remove('show');
    }
    // Close modal on overlay click
    document.querySelectorAll('.modal-overlay').forEach(o => {
        o.addEventListener('click', e => { if (e.target === o) o.classList.remove('show'); });
    });
</script>

<% } catch (Exception e) { %>
    <p style="color:red; padding:20px;">Database error: <%= e.getMessage() %></p>
<% } %>
</body>
</html>

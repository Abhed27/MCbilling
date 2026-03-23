# 🍔 McBilling — Fast Food POS & Billing System

A full-stack **Point of Sale (POS) and Billing System** themed after fast-food restaurants. Built with Java Servlets (JSP), MySQL, and deployed via Docker + Apache Tomcat.

---

## 🚀 Features

- 🔐 **Staff Login** — Role-based authentication (Admin, Cashier, Manager, Cleaner, Assistant)
- 🛒 **POS System** — Multi-category menu (Burgers, Pizza, Beverages, Desserts, Sides) with live cart
- 🧾 **Billing** — Order checkout that saves to MySQL database
- 📊 **Dashboard** — Overview of sales and activity
- 👥 **User Management** — Admin panel to manage staff accounts and roles

---

## 🛠️ Tech Stack

| Layer       | Technology                  |
|-------------|-----------------------------|
| Frontend    | HTML, CSS, JavaScript       |
| Backend     | Java JSP / Servlets         |
| Database    | MySQL 8                     |
| Server      | Apache Tomcat 9             |
| Deployment  | Docker + Docker Compose     |

---

## ⚡ Quick Start

### Prerequisites
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running

### Run the App

```bash
git clone https://github.com/YOUR_USERNAME/mcbilling.git
cd mcbilling
docker-compose up --build -d
```

Then open your browser at: **http://localhost:8080**

---

## 🔑 Default Credentials

| Role    | Username  | Password     |
|---------|-----------|--------------|
| Admin   | `admin`   | `admin123`   |
| Cashier | `cashier` | `cashier123` |

---

## 📁 Project Structure

```
BillingSystem/
├── app/                        # Web application files
│   ├── WEB-INF/
│   │   └── web.xml             # Servlet configuration
│   ├── login.jsp               # Login handler
│   ├── billing.html            # POS / Billing page
│   ├── dashboard.jsp           # Dashboard
│   ├── users.jsp               # User management
│   ├── bill.jsp                # Bill generation
│   └── style.css               # Global styles
├── mysql/
│   └── init.sql                # Database schema & seed data
├── Dockerfile                  # Tomcat image definition
├── docker-compose.yml          # Multi-container setup
├── mysql-connector-java-8.0.28.jar
└── json-20240303.jar
```

---

## 🛑 Stop the App

```bash
docker-compose down
```

---

## 📸 Screenshots

> Login page, POS terminal, and Dashboard coming soon!

---

## 📄 License

MIT License — feel free to use and modify.

# 🛒 E-commerce Database Management System

## 📘 Project Overview

This project implements a **complete relational database** for an **E-commerce Store** using **MySQL**. It models a real-world online shopping system, supporting customers, products, orders, payments, reviews, and inventory tracking.

The schema is fully normalized (up to **Third Normal Form**) and includes appropriate **primary keys**, **foreign keys**, **unique constraints**, and **relationships**.

---

## 🎯 Objectives

- Design a well-structured, relational MySQL database for an e-commerce platform.

- Define proper entity relationships (one-to-one, one-to-many, many-to-many).

- Ensure data integrity with constraints and cascading relationships.

- Provide a foundation for backend integration or analytics.

---

## 🧱 Database Design

### Main Entities

| Table | Description |

|--------|-------------|

| **Customers** | Stores customer account information. |

| **Addresses** | Stores multiple customer addresses (billing & shipping). |

| **Categories** | Product categories with hierarchical (self-referencing) relationships. |

| **Suppliers** | Supplier information for sourcing products. |

| **Products** | Catalog of products available for purchase. |

| **ProductImages** | One-to-many relationship with products. |

| **ProductSuppliers** | Many-to-many mapping between products and suppliers. |

| **Inventory** | Tracks stock availability for each product. |

| **Orders** | Main order table capturing order-level information. |

| **OrderItems** | Individual items in each order. |

| **Payments** | Payment transactions linked to orders. |

| **Shipments** | Shipping details and tracking info for orders. |

| **ProductReviews** | Customer reviews for purchased products. |

| **ShoppingCarts** | Temporary carts for customers before checkout. |

| **CartItems** | Items within shopping carts. |

| **AuditLogs** | Tracks important actions for auditing. |

---

## 🔗 Relationships

- **One-to-Many**:

- Customers → Orders

- Customers → Addresses

- Products → ProductImages

- Orders → OrderItems

- **Many-to-Many**:

- Products ↔ Suppliers (via ProductSuppliers)

- ShoppingCarts ↔ Products (via CartItems)

- **One-to-One (optional)**:

- Orders → Payments

- Orders → Shipments

---

## ⚙️ Installation & Setup

### Prerequisites

- MySQL Server (8.0+ recommended)

- MySQL Workbench or any SQL client

### Steps

1. Clone or download this project.

2. Open MySQL Workbench (or terminal).

3. Run the provided SQL script:

```sql

SOURCE path/to/ecommerce_schema.sql;

```

4. Verify database creation:

```sql

SHOW DATABASES;

USE ecommerce_db;

SHOW TABLES;

```

---

## 🧩 Example Query

To view customer orders and payment status:

```sql

SELECT * FROM OrderSummaries;

```

To get all products from a specific category:

```sql

SELECT p.name, c.name AS category

FROM Products p

JOIN Categories c ON p.category_id = c.category_id

WHERE c.name = 'Electronics';

```

---

## 🛠️ Features

- ✅ Normalized relational design (up to 3NF)

- ✅ Referential integrity via **foreign key constraints**

- ✅ Support for cascading deletes and updates

- ✅ Indexes for faster query performance

- ✅ ENUM usage for statuses and controlled values

- ✅ JSON support for logging payloads (in `AuditLogs`)

---

## 📄 Deliverables

This project includes:

- `CREATE DATABASE` statement

- `CREATE TABLE` statements

- Relationship constraints and indexes

- One sample `VIEW` (`OrderSummaries`)

---

## 🚀 Future Enhancements

- Add triggers for automatic stock deduction upon order placement.

- Implement stored procedures for complex order transactions.

- Include test datasets and sample inserts.

- Add user roles (Admin, Customer, Supplier) for access control.

---

## 👨‍💻 Author

**Project by:** Richard Orido

**Language:** SQL (MySQL 8.0)

**Purpose:** Academic / Training project for Database Management Systems

---

### 📬 Feedback

If you find issues or have suggestions for improvement, feel free to contribute or reach out!
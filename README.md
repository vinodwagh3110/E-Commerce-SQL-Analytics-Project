# **E-Commerce SQL Analytics Project**

## 📌 Overview  
A **SQL-based analytics project** for an **E-Commerce business**, covering **database creation, data insertion, and advanced querying** to generate actionable insights.  


## 🛠 Tech Stack  
- **Database:** MySQL  
- **Tools:** MySQL Workbench 
- **Language:** SQL  

---

## 📂 Database Schema  
- **Customers:** ID, Name, City, Signup Date  
- **Orders:** Order details with Amount, Status, Date  
- **Products:** Product Categories and Prices  
- **Order_Details:** Product Quantity per Order  

---

## 🔍 Key Queries  
**Basic:** City-wise customers, Orders by month/year, Unique categories  
**Intermediate:** Revenue by customer, Monthly sales trends, Repeat buyers  
**Advanced:** Running totals (**Window Functions**),Category-wise revenue contribution  

---

## 📜 SQL Setup  

```sql
CREATE DATABASE ecommerce;
USE ecommerce;

-- Customers
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(50),
    city VARCHAR(50),
    signup_date DATE
);

INSERT INTO Customers (customer_id, name, city, signup_date) VALUES
(1, 'Rahul', 'Delhi', '2022-01-10'),
(2, 'Sneha', 'Mumbai', '2022-03-15'),
(3, 'Arjun', 'Bangalore', '2022-04-01'),
(4, 'Priya', 'Delhi', '2022-06-21'),
(5, 'Karan', 'Pune', '2023-01-10');

-- Orders
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    amount DECIMAL(10, 2),
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES Customers (customer_id)
);

INSERT INTO Orders (order_id, customer_id, order_date, amount, status) VALUES
(101, 1, '2023-01-10', 5000, 'Delivered'),
(102, 2, '2023-01-12', 2000, 'Cancelled'),
(103, 1, '2023-02-05', 7000, 'Delivered'),
(104, 3, '2023-03-15', 3000, 'Delivered'),
(105, 4, '2023-03-20', 1000, 'Returned'),
(106, 2, '2023-04-01', 8000, 'Delivered'),
(107, 5, '2023-04-10', 12000, 'Delivered');

-- Products
CREATE TABLE Products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);

INSERT INTO Products (product_id, product_name, category, price) VALUES
('P1', 'iPhone 14', 'Mobile', 70000),
('P2', 'MacBook Pro', 'Laptop', 150000),
('P3', 'AirPods', 'Accessory', 15000),
('P4', 'Dell Laptop', 'Laptop', 60000);

-- Order_Details
CREATE TABLE Order_Details (
    order_id INT,
    product_id VARCHAR(10),
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES Orders (order_id),
    FOREIGN KEY (product_id) REFERENCES Products (product_id)
);

INSERT INTO Order_Details (order_id, product_id, quantity) VALUES
(101, 'P1', 1),
(101, 'P3', 2),
(103, 'P2', 1),
(104, 'P3', 1),
(106, 'P4', 1),
(107, 'P1', 1),
(107, 'P3', 3);
```

## 📜 **Business Queries**
### **-- Basic**

```sql
-- Query 1: Show all customers from Delhi
SELECT 
    *
FROM
    Customers
WHERE
    city = 'Delhi';

-- Query 2: Show all orders placed in March 2023
SELECT 
    *
FROM
    Orders
WHERE
    MONTH(order_date) = 3
    AND YEAR(order_date) = 2023;

-- Query 3: Find the total number of customers
SELECT 
    COUNT(customer_id)
FROM
    Customers;

-- Query 4: Get the total sales amount from the Orders table
SELECT 
    SUM(amount)
FROM
    Orders;

-- Query 5: Show unique product categories
SELECT DISTINCT
    category
FROM
    Products;
```
### **-- Intermediate**
```sql
-- Query 6: Revenue by customer
SELECT 
    c.customer_id, c.name, SUM(o.amount) AS revenue
FROM Customers AS c
JOIN Orders AS o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id
ORDER BY revenue DESC;

-- Query 7: Number of orders per city
SELECT 
    c.city, COUNT(o.customer_id) AS no_of_orders
FROM Customers AS c
JOIN Orders AS o ON c.customer_id = o.customer_id
GROUP BY c.city;

-- Query 8: Customers with more than 1 order
SELECT 
    c.customer_id, c.name, COUNT(o.customer_id) AS no_of_orders
FROM Customers AS c
JOIN Orders AS o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING COUNT(o.customer_id) > 1;

-- Query 9: Average order amount
SELECT ROUND(AVG(amount), 2)
FROM Orders;

-- Query 10: Top 3 highest value orders
SELECT 
    od.order_id, SUM(od.quantity * p.price) AS valuee
FROM Order_Details AS od
JOIN Products AS p ON od.product_id = p.product_id
GROUP BY od.order_id
ORDER BY valuee DESC
LIMIT 3;
```

### **-- Advance**
```sql
-- Query 11: Monthly sales trend
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(amount) AS total_sales
FROM Orders
WHERE status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- Query 12: Most popular product (by total quantity sold)
SELECT 
    p.product_id,
    p.product_name,
    SUM(o.quantity) AS total_qty_sold
FROM Products AS p
JOIN Order_Details AS o ON p.product_id = o.product_id
GROUP BY p.product_id
ORDER BY total_qty_sold DESC
LIMIT 1;

-- Query 13: Customer with highest lifetime value
SELECT 
    c.customer_id, c.name, SUM(o.amount) AS total_spend
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.name
ORDER BY total_spend DESC
LIMIT 1;

-- Query 14: Repeat customers (more than 1 Delivered order)
SELECT 
    c.customer_id, c.name, COUNT(o.order_id) AS status
FROM Customers AS c
JOIN Orders AS o ON c.customer_id = o.customer_id
WHERE status = 'Delivered'
GROUP BY c.customer_id
HAVING COUNT(o.order_id) > 1;

-- Query 15: Cancelled vs Delivered order counts
SELECT 
    status, COUNT(*) AS order_count
FROM Orders
WHERE status IN ('Delivered', 'Cancelled')
GROUP BY status;
```
### **-- Expert (Data Analyst Level)**
```sql
-- Query 16: Rank customers by total spending
SELECT 
    customer_id, 
    SUM(amount) AS total_spending,
    DENSE_RANK() OVER (ORDER BY SUM(amount) DESC) AS ranking
FROM Orders
GROUP BY customer_id;

-- Query 17: Cumulative sales (running total) by order_date
SELECT 
    o.order_date, 
    (p.price * r.quantity) AS sales,
    SUM(p.price * r.quantity) OVER (ORDER BY o.order_date) AS cumulative_sales
FROM Orders AS o
JOIN Order_Details AS r ON o.order_id = r.order_id
JOIN Products AS p ON p.product_id = r.product_id;

-- Query 18: Average order value per city
SELECT 
    c.city, 
    AVG(p.price * r.quantity) AS sales
FROM Order_Details AS r
JOIN Products AS p ON p.product_id = r.product_id
JOIN Orders AS o ON r.order_id = o.order_id
JOIN Customers AS c ON o.customer_id = c.customer_id
GROUP BY c.city;

## 🏁 Conclusion
This **E-Commerce SQL Analytics Project** allowed me to apply SQL to a real-world business scenario and strengthen my **data analysis skills**. I successfully:

- Designed and normalized a relational database.  
- Wrote **basic to advanced queries**, including joins, aggregations, and window functions.  
- Extracted **actionable business insights**, such as top customers, revenue-driving products, and monthly sales trends.  

Overall, this project improved my **technical SQL expertise**, enhanced my **analytical thinking**, and provided a solid foundation for **advanced analytics, BI reporting, and data-driven decision making**.

Thank You.
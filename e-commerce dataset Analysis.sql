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


-- 1.List all customers who are from Delhi.
select * from customers where city="Delhi";

-- 2.Show all orders placed in March 2023.
select * from orders where monthname(order_date)="march" and year(order_date)=2023;

-- 3.Find the total number of customers.
select count(*) as Customers_count from customers;

-- 4.Get the total sales amount from the Orders table.
select sum(amount) from orders;

-- 5.Show unique product categories.
select distinct(category) from products;

-- 6.Find the total revenue by each customer.
select c.customer_id, c.name, sum(o.amount) as Revenue
		from customers as c 
        join 
		orders as o
        on c.customer_id=o.customer_id
        group by customer_id;
        
-- 7.Show the number of orders placed per city.
select c.city, count(o.order_id) as "No of Orders"
		from customers as c 
			join
		orders as o 
        on o.customer_id=c.customer_id
	group by city ;

-- 8.Find customers who have placed more than 1 order.
select c.customer_id,c.name,count(o.customer_id) as Order_count 
		from customers c 
			join 
		orders o
        on c.customer_id=o.customer_id
        group by customer_id
        having count(o.customer_id)>1;

-- 9.Get the average order amount.
select round(avg(amount),2) as Average from orders;

-- 10.List the top 3 highest value orders.
select c.customer_id, c.name ,o.amount 
	from customers as c
		join 
	orders o 
    on c.customer_id = o.customer_id
    order by o.amount desc
    limit 3;
    
-- 11.Show the monthly sales trend (year-month, total sales).
select DATE_FORMAT(order_date, '%Y-%m') as Month, sum(amount) sales_trend
		from orders
        where status = "Delivered"
        group by DATE_FORMAT(order_date, '%Y-%m')
        order by Month;

-- 12.Find the most popular product (by total quantity sold).
select p.product_id, p.product_name,sum(o.quantity) as Quantity
	from products p
		join
	order_details o
    on o.product_id =p.product_id
    group by p.product_id
    order by Quantity desc
    limit 1;
    
-- 13.Identify the customer with the highest lifetime value (total spend).
select c.customer_id, c.name, sum(o.amount) as Amount
	from Customers c
     join
	Orders o
    on o.customer_id = c.customer_id 
    group by c.customer_id
    order by Amount desc
	limit 1;
    
-- 14.Show the repeat customers (more than 1 Delivered order).
select c.customer_id, c.name, count(c.customer_id)
	from Customers c 
     join 
	Orders o 
    on c.customer_id = o.customer_id
    where o.status = "Delivered"
    group by c.customer_id
    having count(c.customer_id)>1;
    
-- 15.Get the Cancelled vs Delivered order counts.
select status, count(status) 
	from Orders
    where status IN ('Delivered' , 'Cancelled')
    group by status;
    
-- 16.Using a window function, rank customers by total spending.
select c.customer_id, c.name, sum(o.amount)as Amount, 
	dense_rank() over(order by sum(amount) desc) as "Rank  "
    from Customers c 
		join 
	Orders o 
    on o.customer_id = c.customer_id
    group by customer_id;
    
-- 17.Find the cumulative sales (running total) by order_date.
select o.order_date, (r.quantity * p.price ) as Sales, sum(r.quantity * p.price) over(order by o.order_date) as Cummulative_Sales
		from Orders o
			join 
		Order_details r 
        on o.order_id = r.order_id
			join
        Products p 
		on p.product_id = r.product_id ;
        
-- 18.Get the average order value per city.
select c.city, avg(o.amount) 
	from Customers c
		join 
	Orders o
    on c.customer_id = o.customer_id
    group by c.city;
    

	
        


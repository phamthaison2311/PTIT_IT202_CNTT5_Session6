CREATE database b1_ss6;
USE b1_ss6;

CREATE TABLE customers (
	customer_id INT, 
    full_name VARCHAR(255),
    city VARCHAR(255)    
);

CREATE TABLE orders (
	order_id INT,
    customer_id INT,
    order_date DATE,
    STATUS ENUM('pending', 'completed', 'cancelled')
);

INSERT INTO customers (customer_id, full_name, city) 
VALUES
(1, 'Phạm Văn Một', 'Hà Nội'),
(2, 'Đỗ Văn B', 'Ninh Bình'),
(3, 'Nguyễn Vũ D', 'Hải Phòng'),
(4, 'Đăng Kim C', 'Đà Lạt'),
(5, 'Trung Văn Văn', 'Đà Nẵng');

INSERT INTO orders (order_id, customer_id, order_date, status)
VALUES
(101, 1, '2025-01-01', 'completed'),
(102, 2, '2025-01-03', 'pending'),
(103, 1, '2025-01-05', 'completed'),
(104, 3, '2025-01-06', 'cancelled'),
(105, 4, '2025-01-07', 'completed'),
(106, 5, '2025-01-08', 'pending');

-- hiển thị danh sách đơn hàng kèm tên khách hàng
SELECT o.*, c.full_name FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;
-- hiển thị mỗi khách hàng đặt bao nhiêu đơn hàng
SELECT
c.customer_id,
c.full_name,
c.city,
count(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city;
-- chỉ hiển thị khách hàng có ít nhất 1 đơn hàng
SELECT
c.customer_id,
c.full_name,
c.city,
count(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING count(o.order_id) >= 1;

-- bài 2
ALTER TABLE orders
ADD total_amount DECIMAL(10,2);

UPDATE orders SET total_amount = 2500000 WHERE order_id = 101;
UPDATE orders SET total_amount = 1200000 WHERE order_id = 102;
UPDATE orders SET total_amount = 4800000 WHERE order_id = 103;
UPDATE orders SET total_amount = 800000  WHERE order_id = 104;
UPDATE orders SET total_amount = 6500000 WHERE order_id = 105;
UPDATE orders SET total_amount = 3000000 WHERE order_id = 106;

-- Hiển thị tổng tiền mà mỗi khách hàng đã chi tiêu
SELECT 
c.customer_id,
c.full_name,
COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name;

-- bài 3
-- Tính tổng doanh thu theo từng ngày
SELECT
    order_date,
    SUM(total_amount) AS total_revenue
FROM orders
WHERE status = 'completed'
GROUP BY order_date;
-- Tính số lượng đơn hàng theo từng ngày
SELECT
    order_date,
    COUNT(order_id) AS total_orders
FROM orders
WHERE status = 'completed'
GROUP BY order_date;
-- Chỉ hiển thị các ngày có doanh thu > 10.000.000
SELECT
    order_date,
    SUM(total_amount) AS total_revenue
FROM orders
WHERE status = 'completed'
GROUP BY order_date
HAVING SUM(total_amount) > 10000000;

-- bài 4
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products (product_id, product_name, price) VALUES
(1, 'Laptop',     15000000.00),
(2, 'Mouse',        200000.00),
(3, 'Keyboard',     600000.00),
(4, 'Monitor',     3500000.00),
(5, 'Headphone',   1200000.00);

INSERT INTO order_items (order_id, product_id, quantity) VALUES
(101, 1, 1),   
(101, 2, 2),  
(102, 3, 2),   
(102, 5, 1),   
(103, 4, 1),   
(104, 2, 5),   
(105, 3, 10),  
(106, 5, 3);   
-- Hiển thị mỗi sản phẩm đã bán được bao nhiêu sản phẩm
SELECT
p.product_id,
p.product_name,
COALESCE(SUM(oi.quantity), 0) AS total_sold
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC, p.product_id;
-- Tính doanh thu của từng sản phẩm
SELECT
p.product_id,
p.product_name,
COALESCE(SUM(oi.quantity), 0) AS total_sold,
COALESCE(SUM(oi.quantity * p.price), 0) AS revenue
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC, p.product_id;
-- Chỉ hiển thị các sản phẩm có doanh thu > 5.000.000
SELECT
p.product_id,
p.product_name,
SUM(oi.quantity) AS total_sold,
SUM(oi.quantity * p.price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity * p.price) > 5000000
ORDER BY revenue DESC;

-- bài 5
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 3
   AND SUM(o.total_amount) > 10000000
ORDER BY total_spent DESC;

-- bài 6
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_sold,
    SUM(oi.quantity * p.price) AS total_revenue,
    AVG(p.price) AS avg_price
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity) >= 10
ORDER BY total_revenue DESC
LIMIT 5;



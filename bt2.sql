CREATE DATABASE IF NOT EXISTS SalesManagementDB;
USE SalesManagementDB;

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender TINYINT,
    birthday DATE
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    category_id INT,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(15,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_detail_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_detail_product FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Category (category_name) VALUES 
('Điện tử'), ('Thời trang'), ('Gia dụng'), ('Sách'), ('Thực phẩm');

INSERT INTO Customer (full_name, email, gender, birthday) VALUES 
('Nguyễn Văn A', 'a@gmail.com', 1, '1995-05-10'),
('Trần Thị B', 'b@gmail.com', 0, '2000-08-20'),
('Lê Văn C', 'c@gmail.com', 1, '1998-12-15'),
('Phạm Thị D', 'd@gmail.com', 0, '2005-02-28'),
('Hoàng Văn E', 'e@gmail.com', 1, '1990-11-30');

INSERT INTO Product (product_name, price, category_id) VALUES 
('iPhone 15', 25000000, 1),
('Áo sơ mi', 500000, 2),
('Nồi cơm điện', 1200000, 3),
('Sách SQL', 200000, 4),
('Sữa tươi', 30000, 5),
('Macbook Air', 28000000, 1);

INSERT INTO Orders (customer_id, order_date) VALUES 
(1, '2024-01-10'), (2, '2024-02-15'), (3, '2024-03-05'), (1, '2024-03-20'), (4, '2024-04-01');

INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 25000000), (2, 2, 2, 500000), (3, 3, 1, 1200000), (4, 6, 1, 28000000), (5, 5, 10, 30000);

UPDATE Product SET price = 24500000 WHERE product_id = 1;
UPDATE Customer SET email = 'a_new@gmail.com' WHERE customer_id = 1;
DELETE FROM Order_Detail WHERE order_id = 5 AND product_id = 5;

SELECT 
    full_name, 
    email, 
    CASE 
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS Gioi_Tinh
FROM Customer;

SELECT 
    full_name, 
    (YEAR(NOW()) - YEAR(birthday)) AS Tuoi
FROM Customer
ORDER BY Tuoi ASC
LIMIT 3;

SELECT o.order_id, o.order_date, c.full_name
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT c.category_name, COUNT(p.product_id) AS So_Luong_SP
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING So_Luong_SP >= 2;

SELECT * FROM Product 
WHERE price > (SELECT AVG(price) FROM Product);

SELECT * FROM Customer 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders WHERE customer_id IS NOT NULL);

SELECT p.category_id, SUM(od.quantity * od.unit_price) AS Doanh_Thu_DM
FROM Order_Detail od
JOIN Product p ON od.product_id = p.product_id
GROUP BY p.category_id
HAVING Doanh_Thu_DM > 1.2 * (
    SELECT AVG(Revenue_Per_Cat) 
    FROM (
        SELECT SUM(od2.quantity * od2.unit_price) AS Revenue_Per_Cat 
        FROM Order_Detail od2 
        JOIN Product p2 ON od2.product_id = p2.product_id 
        GROUP BY p2.category_id
    ) AS Average_Table
);

SELECT p1.*
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM Product p2 
    WHERE p2.category_id = p1.category_id
);

SELECT full_name 
FROM Customer 
WHERE customer_id IN (
    SELECT customer_id FROM Orders WHERE order_id IN (
        SELECT order_id FROM Order_Detail WHERE product_id IN (
            SELECT product_id FROM Product WHERE category_id IN (
                SELECT category_id FROM Category WHERE category_name = 'Điện tử'
            )
        )
    )
);
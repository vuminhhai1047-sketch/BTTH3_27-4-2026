

CREATE DATABASE MINI_MART;
USE MINI_MART;
-- drop database MINI_MART;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    address VARCHAR(255),
    customer_type ENUM('Normal', 'VIP') DEFAULT 'Normal'
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    status ENUM('completed', 'cancelled') DEFAULT 'completed',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_details_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    total_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO customers (full_name, phone, address, customer_type) VALUES
('Nguyen Van A', '0900000001', 'Ha Noi', 'VIP'),
('Tran Thi B', '0900000002', 'HCM', 'Normal'),
('Le Van C', '0900000003', 'Da Nang', 'VIP'),
('Pham Thi D', '0900000004', 'Hue', 'Normal'),
('Hoang Van E', '0900000005', 'Hai Phong', 'Normal'),
('Do Thi F', '0900000006', 'Can Tho', 'Normal'), 
('Vu Van G', '0900000007', 'Ho Noi', 'Normal'); 



INSERT INTO products ( product_name , category , price , stock ) VALUES
('iPhone 13' , 'phone' , 20000000 , 10 ),
('Samsung S21' , 'phone' , 12000000 , 80 ),
('OPPA 13' , 'phone' , 9000000 , 50 ),
('iPhone 12' , 'phone' , 13000000 , 0 ) ,
('Apple' , 'Fruit' , 500000 , 10 ) ,
('Watermelon' , 'Fruit' , 1000000 , 50 ),
('Mango' , 'Fruit' , 100000 , 90 ) ,
('Cocacola', 'Nước giải khát', 1500000, 15),
('Pessi', 'Nước giải khát', 25000 , 12),
('Fanta', 'Nước giải khát', 800000, 25);



INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2026-04-01', 'completed'),
(2, '2026-04-02', 'completed'),
(3, '2026-04-03', 'cancelled'),
(4, '2026-04-04', 'completed'),
(5, '2026-04-05', 'cancelled');


INSERT INTO order_details (order_id, product_id, quantity, total_price) VALUES
(1, 1, 1, 20000000),
(1, 5, 2, 400000),
(1, 8, 1, 1500000),
(2, 2, 1, 18000000),
(2, 6, 1, 500000),
(3, 3, 1, 25000000),
(3, 7, 1, 1000000),
(4, 9, 2, 2400000),
(4, 10, 1, 800000),
(5, 1, 2, 40000000),
(5, 4, 1, 22000000),
(5, 5, 3, 600000);


-- Khách hàng vừa mua mất 5 sản phẩm có id = 1 . Cập nhật lại sản phẩm
UPDATE products
SET stock = stock - 5
WHERE product_id = 1;



-- Lấy danh sách các sản phẩm thuộc danh mục 'Nước giải khát' có giá bán từ 10.000đ đến 50.000đ và vẫn còn hàng trong kho.
SELECT product_name, category, price, stock
FROM products
WHERE category = 'Nước giải khát'
AND price BETWEEN 10000 AND 50000;




-- Tìm những khách hàng có họ 'Nguyễn' hoặc địa chỉ ở 'Hà Nội'
SELECT full_name, phone, address, customer_type
from customers
where full_name LIKE 'Nguyễn%' OR 
	  address = 'Hà Nội';


-- In ra danh sách tổng quan đơn hàng gồm: Sắp xếp kết quả theo ngày mua mới nhất lên đầu
SELECT o.order_id , o.order_date , o.status , c.full_name
from customers c 
JOIN orders o ON o.customer_id = c.customer_id
order by o.order_date desc;



-- Một khách hàng gọi tên tổng đâif hỏi về chi tiết hóa đơn .hãy in ra biên lai
select cfull_name , o.order_date , p.product_name , od.quantity , p.price as total_price
from customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
JOIN products p ON od.product_id = p.product_id;



-- Phòng marketing Lấy ra thông tin của người chưa từng mua bất kỳ đơn hàng nào
select c.full_name, c.phone, c.address, c.customer_type
from customers c
LEFT Join orders  o ON c.customer_id = o.customer_id
where o.order_id is null;




-- Tính tổng số tiền thu được từ siêu thị
SELECT SUM(od.total_price) AS total_price
FROM order_details od
JOIN orders o ON od.order_id = o.order_id
WHERE o.status = 'completed';
 


-- Thống kê sem mỗi danh mục sản phẩm đang có bao nhiêu mặt hàng và giá trung bình của danh mục đó)
SELECT category , count(product_id) as total_stock , avg(price) as TT_price
FROM products
GROUP BY category;



-- Tìm những đã chi tổng cộng trên 500.000 đ ( Chỉ tính đơn có trạng thái 'Completed')
SELECT c.full_name , SUM(od.total_price) AS total_spent
FROM customers c 
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON od.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id , c.full_name
HAVING SUM(od.total_price) > 500000;



-- Tìm những sản phẩm có giá bán cao hơn mưvs giá bán trung bình của toàn bộ sản phẩm
SELECT product_name , category , stock , price
FROM products 
WHERE price > ( SELECT AVG(price) from products );
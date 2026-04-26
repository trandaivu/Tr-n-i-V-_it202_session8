create database mini8;
use mini8;
create table categories (
	category_id int primary key auto_increment,
    category_name varchar(100) not null,
    description varchar(100)
);


create table Customer (
	customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(12) not null unique,
    address varchar(200) not null
);

create table Products (
	product_id int primary key auto_increment,
    product_name varchar(100) not null,
    price decimal(10,2) not null check(price > 0),
    product_description varchar(200) not null,
    category_id int not null,
    foreign key (category_id) references categories(category_id)
);


create table Orders (
	order_id int primary key auto_increment,
    order_date datetime default current_timestamp,
    status varchar(50) not null,
    total_amount decimal(12,2) not null check (total_amount >= 0),
    customer_id int,
    foreign key (customer_id) references Customer(customer_id)
);


create table Order_detail (
	order_detail_id int primary key auto_increment,
    quantity int not null check (quantity > 0),
    unit_price decimal(10,2) not null check(unit_price >= 0),
    subtotal decimal(10,2) not null   check (subtotal >= 0),
    order_id int not null,
    product_id int not null,
    unique(order_id,product_id),
    foreign key (order_id) references Orders(order_id),
    foreign key (product_id) references Products(product_id)
);


insert into categories (category_name, description) values
('Áo', 'Các loại áo thời trang'),
('Quần', 'Các loại quần thời trang'),
('Giày', 'Giày dép các loại'),
('trang sức', 'Phụ kiện thời trang'),
('Túi xách', 'Các loại túi ');


insert into Customer (customer_name, email, phone, address) values
('Nguyễn Văn A', 'a@gmail.com', '0900000001', 'Hà Nội'),
('Trần Thị B', 'b@gmail.com', '0900000002', 'Hồ Chí Minh'),
('Lê Văn C', 'c@gmail.com', '0900000003', 'Đà Nẵng'),
('Phạm Thị D', 'd@gmail.com', '0900000004', 'Hải Phòng'),
('Hoàng Văn E', 'e@gmail.com', '0900000005', 'cao bang');


insert into Products (product_name, price, product_description, category_id) values
('Áo thun basic', 150000, 'Áo thun cotton', 1),
('Quần jean xanh', 400000, 'Quần jean nam', 2),
('Giày nine', 800000, 'Giày thể thao', 3),
('Thắt lưng ', 200000, 'Phụ kiện nam', 4),
('Túi xách nữ', 600000, 'Túi thời trang', 5);

insert into Orders (status, total_amount, customer_id) values
('pending', 550000, 1),
('completed', 800000, 2),
('pending', 150000, 3),
('completed', 1000000, 4),
('pending', 600000, 5);


insert into Order_detail (quantity, unit_price, subtotal, order_id, product_id) values
(1, 150000, 150000, 1, 1),
(1, 400000, 400000, 1, 2),
(1, 800000, 800000, 2, 3),
(1, 150000, 150000, 3, 1),
(1, 600000, 600000, 5, 5);
update Customer
set email = "j@gmail.com"
where customer_id = 3;
update Products
set price = 30000
where product_id = 1;
set sql_safe_updates = 0;
DELETE FROM Order_detail
WHERE order_id IN (
    SELECT order_id FROM Orders WHERE customer_id = 3
);


DELETE FROM Orders
WHERE customer_id = 3;


DELETE FROM Customer
WHERE customer_id = 3;


ALTER TABLE Customer
ADD COLUMN gender ENUM('Nam', 'Nữ') NOT NULL DEFAULT 'Nam',
ADD COLUMN birth_date DATE;


UPDATE Customer SET gender = 'Nam', birth_date = '1990-05-10' WHERE customer_id = 1;
UPDATE Customer SET gender = 'Nữ', birth_date = '2000-03-22' WHERE customer_id = 2;
UPDATE Customer SET gender = 'Nam', birth_date = '1995-07-15' WHERE customer_id = 3;
UPDATE Customer SET gender = 'Nữ', birth_date = '1988-09-05' WHERE customer_id = 4;
UPDATE Customer SET gender = 'Nữ', birth_date = '2002-11-30' WHERE customer_id = 5;

SELECT 
    customer_name AS 'Họ tên',
    email AS 'Email',
    CASE 
        WHEN gender = 'Nam' THEN 'Nam'
        WHEN gender = 'Nữ' THEN 'Nữ'
        ELSE 'Không xác định'
    END AS 'Giới tính'
FROM Customer;

SELECT 
    customer_name AS 'Họ tên',
    birth_date AS 'Ngày sinh',
    YEAR(NOW()) - YEAR(birth_date) AS 'Tuổi'
FROM Customer
ORDER BY birth_date DESC
LIMIT 3;

SELECT 
    o.order_id AS 'Mã đơn',
    c.customer_name AS 'Tên khách hàng',
    o.order_date AS 'Ngày đặt',
    o.status AS 'Trạng thái',
    o.total_amount AS 'Tổng tiền'
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT 
    c.category_name AS 'Danh mục',
    COUNT(p.product_id) AS 'Số sản phẩm'
FROM categories c
INNER JOIN Products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT 
    product_name AS 'Tên sản phẩm',
    price AS 'Giá'
FROM Products
WHERE price > (
    SELECT AVG(price) FROM Products
);

SELECT 
    c.category_name AS 'Danh mục',
    SUM(od.subtotal) AS 'Tổng doanh thu'
FROM categories c
INNER JOIN Products p ON c.category_id = p.category_id
INNER JOIN Order_detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.subtotal) > (
    SELECT AVG(category_revenue) 
    FROM (
        SELECT SUM(od2.subtotal) AS category_revenue
        FROM categories c2
        INNER JOIN Products p2 ON c2.category_id = p2.category_id
        INNER JOIN Order_detail od2 ON p2.product_id = od2.product_id
        GROUP BY c2.category_id
    ) AS avg_table
) * 1.2;

SELECT 
    customer_name AS 'Tên khách hàng',
    email AS 'Email',
    phone AS 'Số điện thoại'
FROM Customer
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id FROM Orders
    WHERE customer_id IS NOT NULL
);

SELECT 
    p.product_name AS 'Tên sản phẩm',
    p.price AS 'Giá',
    c.category_name AS 'Danh mục'
FROM Products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Products p2
    WHERE p2.category_id = p.category_id
);
INSERT INTO categories (category_name, description) VALUES ('Điện tử', 'Thiết bị điện tử');
INSERT INTO Products (product_name, price, product_description, category_id) VALUES ('Tai nghe', 500000, 'Tai nghe bluetooth', 6);
INSERT INTO Order_detail (quantity, unit_price, subtotal, order_id, product_id) VALUES (1, 500000, 500000, 2, 6);
SELECT customer_name AS 'Khách hàng VIP'
FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM Orders
    WHERE order_id IN (
        SELECT order_id FROM Order_detail
        WHERE product_id IN (
            SELECT product_id FROM Products
            WHERE category_id IN (
                SELECT category_id FROM categories
                WHERE category_name = 'Điện tử'
            )
        )
    )
);
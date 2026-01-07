create database session8;
use session8;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Completed', 'Cancel') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-- Danh sách tất cả danh mục sản phẩm trong hệ thống
select * from categories;
-- Danh sách đơn hàng có trạng thái là COMPLETED
select * from orders
where status = 'Completed';
-- 
select * from products
order by price desc;
-- 5 sản phẩm có giá cao nhất, bỏ qua 2 sản phẩm đầu tiên
select * from products
order by price desc
limit 5 offset 2;
--  Danh sách sản phẩm kèm tên danh mục
select p.product_name, c.category_name from products p
join categories c on p.category_id = c.category_id;

--  danh sách đơn hàng gồm:
-- order_id
-- order_date
-- customer_name
-- status
select o.order_id, o.order_date, c.customer_name, o.status from orders o
join customers c on o.customer_id = c.customer_id;
-- 
select order_id, sum(quantity) as total_quantity from order_items
group by order_id;
-- 
select customer_id, count(order_id) as total_orders from orders
group by customer_id;
-- 
select customer_id from orders
group by customer_id
having count(order_id) >= 2;
-- 
select category_id, avg(price) as avg_price, min(price) as min_price, max(price) as max_price from products
group by category_id;
-- 
select * from products
where price > (
    select avg(price) from products
);
-- 
select * from customers
where customer_id in (
    select customer_id from orders
);
-- Đơn hàng có tổng số lượng sản phẩm lớn nhất
select order_id from order_items
group by order_id
having sum(quantity) = (
    select max(total_qty)
    from (
        select sum(quantity) as total_qty from order_items
        group by order_id
    ) t
);

select customer_name from customers
where customer_id in (
    select customer_id from orders
    where order_id in (
        select order_id from order_items
        where product_id in (
            select product_id from products
            where category_id = (
                select category_id from products
                group by category_id
                order by avg(price) desc
                limit 1
            )
        )
    )
);

select customer_id, sum(total_quantity) as total_products
from (
    select o.customer_id, sum(oi.quantity) as total_quantity from orders o
    join order_items oi on o.order_id = oi.order_id
    group by o.order_id, o.customer_id
) t
group by customer_id;

select * from products
where price = (
    select max(price)
    from products
);

insert into customers (customer_name, email, phone) values
('nguyen van a', 'a@gmail.com', '0901111111'),
('tran thi b', 'b@gmail.com', '0902222222'),
('le van c', 'c@gmail.com', '0903333333'),
('pham thi d', 'd@gmail.com', '0904444444'),
('hoang van e', 'e@gmail.com', '0905555555');

insert into categories (category_name) values
('dien thoai'),
('laptop'),
('phu kien'),
('man hinh'),
('thiet bi mang');

insert into products (product_name, price, category_id) values
('iphone 14', 25000000, 1),
('samsung s23', 22000000, 1),
('laptop dell', 20000000, 2),
('tai nghe bluetooth', 1500000, 3),
('man hinh lg 27 inch', 7000000, 4);

insert into orders (customer_id, order_date, status) values
(1, '2024-01-10', 'completed'),
(1, '2024-01-15', 'completed'),
(2, '2024-01-18', 'pending'),
(3, '2024-01-20', 'completed'),
(4, '2024-01-25', 'cancel');

insert into order_items (order_id, product_id, quantity) values
(1, 1, 1),
(1, 4, 2),
(2, 3, 1),
(3, 2, 1),
(4, 5, 1);
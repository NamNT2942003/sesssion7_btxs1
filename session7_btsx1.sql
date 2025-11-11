DROP SCHEMA IF EXISTS btxs1 CASCADE;
CREATE SCHEMA btxs1;
SET search_path TO btxs1;

CREATE TABLE customers (
                           customer_id SERIAL PRIMARY KEY,
                           full_name VARCHAR(100),
                           email VARCHAR(100) UNIQUE,
                           city VARCHAR(50)
);

CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          product_name VARCHAR(100),
                          category TEXT[],
                          price NUMERIC(10,2)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customers(customer_id),
                        product_id INT REFERENCES products(product_id),
                        order_date DATE,
                        quantity INT
);

INSERT INTO customers (full_name, email, city) VALUES
                                                   ('Nguyễn Văn A', 'a@email.com', 'Hanoi'),
                                                   ('Trần Thị B', 'b@email.com', 'HCMC'),
                                                   ('Lê Hùng C', 'c@email.com', 'Hanoi'),
                                                   ('Phạm Thanh D', 'd@email.com', 'Danang'),
                                                   ('Vũ Minh E', 'e@email.com', 'HCMC');

INSERT INTO products (product_name, category, price) VALUES
                                                         ('Laptop Pro', ARRAY['Electronics', 'Computers'], 1500.00),
                                                         ('Áo Thun', ARRAY['Clothing'], 20.00),
                                                         ('Sách SQL', ARRAY['Books'], 45.00),
                                                         ('Bàn Phím Cơ', ARRAY['Electronics', 'Accessories'], 120.00),
                                                         ('Điện thoại Z', ARRAY['Electronics', 'Phones'], 800.00);

INSERT INTO orders (customer_id, product_id, order_date, quantity) VALUES
                                                                       (1, 1, '2025-10-01', 1),
                                                                       (1, 3, '2025-10-01', 2),
                                                                       (2, 5, '2025-10-02', 1),
                                                                       (3, 4, '2025-10-03', 1),
                                                                       (5, 2, '2025-10-04', 5),
                                                                       (1, 5, '2025-10-05', 1),
                                                                       (2, 2, '2025-10-06', 3),
                                                                       (3, 1, '2025-10-07', 1),
                                                                       (4, 3, '2025-10-08', 1),
                                                                       (5, 5, '2025-10-09', 1);

EXPLAIN ANALYZE SELECT * FROM customers WHERE email = 'a@email.com';
EXPLAIN ANALYZE SELECT * FROM products WHERE category @> ARRAY['Electronics'];
EXPLAIN ANALYZE SELECT * FROM products WHERE price BETWEEN 500 AND 1000;

CREATE INDEX idx_b_email ON customers(email);
CREATE INDEX idx_h_city ON customers USING HASH (city);
CREATE INDEX idx_g_category ON products USING GIN (category);
CREATE INDEX idx_gist_price ON products USING GIST (price);

EXPLAIN ANALYZE SELECT * FROM customers WHERE email = 'a@email.com';
EXPLAIN ANALYZE SELECT * FROM products WHERE category @> ARRAY['Electronics'];
EXPLAIN ANALYZE SELECT * FROM products WHERE price BETWEEN 500 AND 1000;

CREATE INDEX idx_b_order_date ON orders(order_date);
CLUSTER orders USING idx_b_order_date;
ANALYZE orders;

CREATE VIEW v_top_customers AS
SELECT c.full_name, SUM(o.quantity) AS total_items
FROM customers c
         JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.full_name;

SELECT * FROM v_top_customers
ORDER BY total_items DESC
LIMIT 3;

CREATE VIEW v_product_revenue AS
SELECT p.product_name, SUM(p.price * o.quantity) AS total_revenue
FROM products p
         JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_name;

SELECT * FROM v_product_revenue;

CREATE VIEW v_customer_city AS
SELECT customer_id, full_name, city
FROM customers
        WITH CHECK OPTION;

UPDATE v_customer_city
SET city = 'Danang'
WHERE full_name = 'Nguyễn Văn A';

SELECT * FROM customers WHERE full_name = 'Nguyễn Văn A';
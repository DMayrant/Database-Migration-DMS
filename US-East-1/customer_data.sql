CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
) ENGINE=InnoDB;

START TRANSACTION;

INSERT INTO customers (customer_id, full_name, email) VALUES
    (1, 'Avery Brooks', 'avery@example.com'),
    (2, 'Jordan Reed', 'jordan@example.com'),
    (3, 'Morgan Ellis', 'morgan@example.com'),
    (4, 'Casey Patel', 'casey@example.com'),
    (5, 'Taylor Green', 'taylor@example.com'),
    (6, 'Cameron Lee', 'cameron@example.com'),
    (7, 'Riley Chen', 'riley@example.com'),
    (8, 'Drew Carter', 'drew@example.com'),
    (9, 'Jamie Rivera', 'jamie@example.com'),
    (10, 'Skyler Kim', 'skyler@example.com')
ON DUPLICATE KEY UPDATE customer_id = customers.customer_id;

INSERT INTO orders (order_id, customer_id, order_date, amount, status) VALUES
    (101, 1, '2026-12-01', 49.99, 'paid'),
    (102, 1, '2026-12-02', 125.50, 'shipped'),
    (103, 2, '2026-12-02', 18.25, 'paid'),
    (104, 3, '2026-12-03', 89.00, 'pending'),
    (105, 4, '2026-12-03', 32.40, 'shipped'),
    (106, 5, '2026-12-04', 205.75, 'paid'),
    (107, 5, '2026-12-05', 12.99, 'cancelled'),
    (108, 6, '2026-12-05', 64.00, 'paid'),
    (109, 7, '2026-12-06', 27.50, 'pending'),
    (110, 8, '2026-12-06', 149.95, 'shipped'),
    (111, 9, '2026-12-07', 55.00, 'paid'),
    (112, 10, '2026-12-07', 73.20, 'pending')
ON DUPLICATE KEY UPDATE order_id = orders.order_id;

COMMIT;

SELECT COUNT(*) AS customer_count FROM customers;
SELECT COUNT(*) AS order_count, SUM(amount) AS order_total FROM orders;
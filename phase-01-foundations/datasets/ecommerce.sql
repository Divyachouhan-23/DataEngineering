-- Phase 1 SQL practice database: mini e-commerce schema
-- Load with: bash phase-01-foundations/scripts/setup_sqlite.sh

PRAGMA foreign_keys = ON;

CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    first_name    TEXT NOT NULL,
    last_name     TEXT NOT NULL,
    email         TEXT UNIQUE NOT NULL,
    city          TEXT,
    country       TEXT,
    signup_date   DATE NOT NULL
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT NOT NULL,
    category      TEXT NOT NULL,
    unit_price    REAL NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date    DATE NOT NULL,
    status        TEXT NOT NULL CHECK (status IN ('pending', 'shipped', 'delivered', 'cancelled'))
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders(order_id),
    product_id    INTEGER NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    REAL NOT NULL CHECK (unit_price > 0)
);

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);

INSERT INTO customers VALUES
(1, 'Alice', 'Johnson', 'alice@email.com', 'San Francisco', 'USA', '2023-01-15'),
(2, 'Bob', 'Smith', 'bob@email.com', 'New York', 'USA', '2023-02-20'),
(3, 'Carol', 'Williams', 'carol@email.com', 'London', 'UK', '2023-03-10'),
(4, 'David', 'Brown', 'david@email.com', 'Toronto', 'Canada', '2023-04-05'),
(5, 'Eve', 'Davis', 'eve@email.com', 'San Francisco', 'USA', '2023-05-12'),
(6, 'Frank', 'Miller', 'frank@email.com', 'Berlin', 'Germany', '2023-06-01'),
(7, 'Grace', 'Wilson', 'grace@email.com', 'New York', 'USA', '2023-07-18'),
(8, 'Henry', 'Moore', 'henry@email.com', 'London', 'UK', '2023-08-22');

INSERT INTO products VALUES
(1, 'Wireless Mouse', 'Electronics', 29.99),
(2, 'Mechanical Keyboard', 'Electronics', 89.99),
(3, 'USB-C Hub', 'Electronics', 49.99),
(4, 'Notebook Set', 'Office', 12.99),
(5, 'Desk Lamp', 'Office', 34.99),
(6, 'Coffee Mug', 'Kitchen', 14.99),
(7, 'Water Bottle', 'Kitchen', 19.99),
(8, 'Backpack', 'Accessories', 59.99);

INSERT INTO orders VALUES
(101, 1, '2024-01-10', 'delivered'),
(102, 1, '2024-02-15', 'delivered'),
(103, 2, '2024-01-20', 'delivered'),
(104, 3, '2024-03-01', 'shipped'),
(105, 4, '2024-02-28', 'delivered'),
(106, 5, '2024-03-15', 'delivered'),
(107, 2, '2024-04-01', 'cancelled'),
(108, 6, '2024-04-10', 'pending'),
(109, 7, '2024-04-12', 'delivered'),
(110, 8, '2024-05-01', 'delivered'),
(111, 3, '2024-05-15', 'delivered'),
(112, 1, '2024-06-01', 'shipped');

INSERT INTO order_items VALUES
(1, 101, 1, 2, 29.99),
(2, 101, 4, 1, 12.99),
(3, 102, 2, 1, 89.99),
(4, 103, 3, 1, 49.99),
(5, 103, 6, 3, 14.99),
(6, 104, 5, 1, 34.99),
(7, 104, 7, 2, 19.99),
(8, 105, 8, 1, 59.99),
(9, 106, 1, 1, 29.99),
(10, 106, 2, 1, 89.99),
(11, 107, 3, 2, 49.99),
(12, 109, 4, 5, 12.99),
(13, 109, 6, 2, 14.99),
(14, 110, 7, 1, 19.99),
(15, 111, 2, 1, 89.99),
(16, 111, 8, 1, 59.99),
(17, 112, 5, 2, 34.99);

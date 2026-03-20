-- ============================================
-- HIGH PERFORMANCE TRANSACTIONAL DATABASE
-- PostgreSQL Implementation
-- ============================================

-- USERS
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- PRODUCTS (JSONB for dynamic attributes)
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    attributes JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- INVENTORY
CREATE TABLE inventory (
    inventory_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id) ON DELETE CASCADE,
    stock INT NOT NULL CHECK (stock >= 0),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ORDERS
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) CHECK (status IN ('PLACED','SHIPPED','DELIVERED','CANCELLED'))
);

-- ORDER ITEMS
CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT REFERENCES products(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    price NUMERIC(10,2) NOT NULL
);

-- PAYMENTS
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    amount NUMERIC(10,2) NOT NULL,
    status VARCHAR(20) CHECK (status IN ('SUCCESS','FAILED','PENDING')),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- INDEXING (HIGH PERFORMANCE)
-- ============================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_inventory_product ON inventory(product_id);

-- JSONB GIN INDEX
CREATE INDEX idx_products_attributes
ON products USING GIN (attributes);

-- ============================================
-- SAMPLE DATA
-- ============================================

INSERT INTO users(name,email)
VALUES ('Bala','bala@email.com');

INSERT INTO products(name,price,attributes)
VALUES 
('T-Shirt', 500, '{"color": "red", "size": "L"}'),
('Laptop', 75000, '{"brand": "Dell", "ram": "16GB"}');

INSERT INTO inventory(product_id, stock)
VALUES (1, 50), (2, 10);

-- ============================================
-- JSONB QUERY
-- ============================================

SELECT * FROM products
WHERE attributes->>'color' = 'red';

-- ============================================
-- TRANSACTION DEMO (ACID)
-- ============================================

BEGIN;

INSERT INTO orders(user_id, status)
VALUES (1, 'PLACED');

INSERT INTO order_items(order_id, product_id, quantity, price)
VALUES (1, 1, 2, 1000);

INSERT INTO payments(order_id, amount, status)
VALUES (1, 1000, 'SUCCESS');

COMMIT;

-- ============================================
-- PERFORMANCE CHECK
-- ============================================

EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 1;
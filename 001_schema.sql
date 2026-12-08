-- Onlayn do'kon (mini e-commerce) - PostgreSQL sxemasi
-- Ishga tushirish: psql -U postgres -d shop -f db/migrations/001_schema.sql

DROP TABLE IF EXISTS order_items, orders, cart_items, products, categories, users CASCADE;

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  ism VARCHAR(100) NOT NULL,
  email VARCHAR(150) UNIQUE NOT NULL,
  parol_hash TEXT NOT NULL,
  rol VARCHAR(10) NOT NULL DEFAULT 'xaridor'
    CHECK (rol IN ('xaridor', 'admin'))
);

CREATE TABLE categories (
  id SERIAL PRIMARY KEY,
  nom VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  nom VARCHAR(200) NOT NULL,
  tavsif TEXT,
  narx NUMERIC(12,2) NOT NULL CHECK (narx >= 0),
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
  rasm TEXT,
  category_id INT REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE cart_items (
  user_id INT REFERENCES users(id) ON DELETE CASCADE,
  product_id INT REFERENCES products(id) ON DELETE CASCADE,
  miqdor INT NOT NULL CHECK (miqdor > 0),
  PRIMARY KEY (user_id, product_id)
);

CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  status VARCHAR(20) NOT NULL DEFAULT 'yangi'
    CHECK (status IN ('yangi', 'yuborildi', 'yetkazildi', 'bekor')),
  jami_narx NUMERIC(12,2) NOT NULL,
  sana TIMESTAMP NOT NULL DEFAULT NOW()
);

-- narx: buyurtma paytidagi narx saqlanadi
CREATE TABLE order_items (
  order_id INT REFERENCES orders(id) ON DELETE CASCADE,
  product_id INT REFERENCES products(id),
  miqdor INT NOT NULL CHECK (miqdor > 0),
  narx NUMERIC(12,2) NOT NULL,
  PRIMARY KEY (order_id, product_id)
);

-- Tezroq qidirish uchun indekslar
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_orders_user ON orders(user_id);


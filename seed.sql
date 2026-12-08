-- Test ma'lumotlari. Ishga tushirish: psql -U postgres -d shop -f db/seed.sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO categories (nom) VALUES
  ('Elektronika'), ('Kiyim'), ('Kitoblar');

INSERT INTO products (nom, tavsif, narx, stock, category_id) VALUES
  ('Quloqchin', 'Simsiz quloqchin', 150000, 20, 1),
  ('Sichqoncha', 'Kompyuter sichqonchasi', 80000, 35, 1),
  ('Futbolka', 'Paxtali futbolka', 90000, 50, 2),
  ('Kurtka', 'Qishki kurtka', 450000, 10, 2),
  ('JavaScript kitobi', 'Boshlovchilar uchun', 120000, 15, 3);

-- Parollar bcrypt bilan shifrlangan (Node.js bcrypt bilan mos)
-- admin@test.uz / admin123   va   ali@test.uz / test123
INSERT INTO users (ism, email, parol_hash, rol) VALUES
  ('Admin', 'admin@test.uz', crypt('admin123', gen_salt('bf', 10)), 'admin'),
  ('Ali', 'ali@test.uz', crypt('test123', gen_salt('bf', 10)), 'xaridor');

-- Ali savatchasi
INSERT INTO cart_items (user_id, product_id, miqdor) VALUES
  (2, 1, 1), (2, 3, 2);

-- Bitta tayyor buyurtma
INSERT INTO orders (user_id, status, jami_narx) VALUES (2, 'yetkazildi', 530000);
INSERT INTO order_items (order_id, product_id, miqdor, narx) VALUES
  (1, 2, 1, 80000), (1, 4, 1, 450000);

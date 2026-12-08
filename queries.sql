-- SHOPIFY online do'koni: SQL so'rovlar (MySQL 8)
-- Ishga tushirish: mysql -u root -p online_shopping < queries.sql
-- Hammasi SELECT: bazadagi ma'lumotni o'zgartirmaydi.


-- =========================================================
-- 1-qism. Sayt (server.js) bajaradigan so'rovlar
-- Kodda qiymatlar o'rnida "?" turadi (SQL injection'dan himoya),
-- bu yerda misol qiymatlar yozilgan.
-- =========================================================

-- GET /api/products: barcha mahsulotlar kategoriya nomi bilan.
-- LEFT JOIN: kategoriyasi NULL bo'lgan mahsulot ham tushib qolmaydi.
SELECT p.id, p.name, p.description, p.price, p.image, p.category_id,
       c.name AS category_name
  FROM products p
  LEFT JOIN categories c ON c.id = p.category_id
 ORDER BY p.id DESC;

-- GET /api/categories: kategoriyalar alifbo tartibida.
SELECT id, name FROM categories ORDER BY name;

-- POST /api/auth/login: email bo'yicha foydalanuvchini topish.
-- Parol bazada bcrypt xeshi ko'rinishida turadi, solishtirish Node.js'da bo'ladi.
SELECT id, full_name, email, password
  FROM users
 WHERE email = 'test@example.com'
 LIMIT 1;

-- POST /api/orders: buyurtma narxi brauzerdan emas, bazadan olinadi.
SELECT id, price FROM products WHERE id IN (4, 8);


-- =========================================================
-- 2-qism. Hisobot so'rovlari
-- =========================================================

-- Har bir kategoriyada nechta mahsulot bor.
SELECT c.name, COUNT(p.id) AS mahsulotlar_soni
  FROM categories c
  LEFT JOIN products p ON p.category_id = c.id
 GROUP BY c.id, c.name;

-- Eng qimmat 3 ta mahsulot.
SELECT name, price FROM products ORDER BY price DESC LIMIT 3;

-- Narxi 20 dan 50 gacha bo'lgan mahsulotlar.
SELECT name, price FROM products WHERE price BETWEEN 20 AND 50 ORDER BY price;

-- Nomida "Watch" so'zi bor mahsulotlar.
SELECT name, price FROM products WHERE name LIKE '%Watch%';

-- 1-foydalanuvchining buyurtmalari va ichidagi mahsulotlar.
SELECT o.id AS order_id, o.created_at, o.status, p.name, oi.quantity, oi.price
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.id
  JOIN products p     ON p.id = oi.product_id
 WHERE o.user_id = 1
 ORDER BY o.created_at DESC;

-- Har bir foydalanuvchi nechta buyurtma bergan va jami qancha sarflagan.
SELECT u.full_name, COUNT(o.id) AS buyurtmalar, COALESCE(SUM(o.total_price), 0) AS jami
  FROM users u
  LEFT JOIN orders o ON o.user_id = u.id
 GROUP BY u.id, u.full_name
 ORDER BY jami DESC;

-- Hali bir marta ham sotilmagan mahsulotlar.
SELECT p.name
  FROM products p
  LEFT JOIN order_items oi ON oi.product_id = p.id
 WHERE oi.id IS NULL;

-- Eng ko'p sotilgan mahsulot.
SELECT p.name, SUM(oi.quantity) AS sotilgan
  FROM order_items oi
  JOIN products p ON p.id = oi.product_id
 GROUP BY p.id, p.name
 ORDER BY sotilgan DESC
 LIMIT 1;

-- Buyurtma summasi to'g'ri yozilganini tekshirish (order_items dan qayta hisoblash).
SELECT o.id, o.total_price, SUM(oi.quantity * oi.price) AS hisoblangan
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.id
 GROUP BY o.id, o.total_price;

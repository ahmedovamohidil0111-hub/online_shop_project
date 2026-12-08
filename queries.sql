-- Backend uchun tayyor so'rovlar ($1, $2 ... node-postgres parametrlari)

-- 1. Mahsulotlar ro'yxati (kategoriya bo'yicha filtr ixtiyoriy)
SELECT p.id, p.nom, p.narx, p.stock, c.nom AS kategoriya
FROM products p
LEFT JOIN categories c ON c.id = p.category_id
WHERE ($1::int IS NULL OR p.category_id = $1)
ORDER BY p.id;

-- 2. Savatchani ko'rish
SELECT p.id, p.nom, p.narx, ci.miqdor, (p.narx * ci.miqdor) AS jami
FROM cart_items ci
JOIN products p ON p.id = ci.product_id
WHERE ci.user_id = $1;

-- 3. Savatchaga qo'shish (bo'lsa miqdorini oshiradi)
INSERT INTO cart_items (user_id, product_id, miqdor)
VALUES ($1, $2, $3)
ON CONFLICT (user_id, product_id)
DO UPDATE SET miqdor = cart_items.miqdor + EXCLUDED.miqdor;

-- 4. BUYURTMA BERISH (tranzaksiya ichida bajariladi)
BEGIN;

-- 4a. Buyurtma yaratish
INSERT INTO orders (user_id, jami_narx)
SELECT ci.user_id, SUM(p.narx * ci.miqdor)
FROM cart_items ci JOIN products p ON p.id = ci.product_id
WHERE ci.user_id = $1
GROUP BY ci.user_id
RETURNING id;               -- shu id ni :order_id deb oling

-- 4b. Savatchadagilarni buyurtmaga ko'chirish (narx shu paytdagi qiymatda)
INSERT INTO order_items (order_id, product_id, miqdor, narx)
SELECT :order_id, ci.product_id, ci.miqdor, p.narx
FROM cart_items ci JOIN products p ON p.id = ci.product_id
WHERE ci.user_id = $1;

-- 4c. Stockni kamaytirish (yetmasa CHECK xato beradi va ROLLBACK qilinadi)
UPDATE products p
SET stock = p.stock - ci.miqdor
FROM cart_items ci
WHERE ci.product_id = p.id AND ci.user_id = $1;

-- 4d. Savatchani tozalash
DELETE FROM cart_items WHERE user_id = $1;

COMMIT;

-- 5. Buyurtmalar tarixi
SELECT o.id, o.sana, o.status, o.jami_narx,
       p.nom, oi.miqdor, oi.narx
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
JOIN products p ON p.id = oi.product_id
WHERE o.user_id = $1
ORDER BY o.sana DESC;

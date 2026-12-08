# online_shop_project: ma'lumotlar bazasi

SHOPIFY online do'koni (Node.js + Express + MySQL) loyihasining **ma'lumotlar bazasi qismi**.

**Ma'lumotlar bazasi uchun mas'ul:** Ravshanova Ruxsora

## Fayllar

| Fayl | Vazifasi |
|---|---|
| `schema.sql` | Baza tuzilishi: 5 ta jadval, bog'lanishlar va namuna ma'lumotlar (4 kategoriya, 12 mahsulot) |
| `db.js` | MySQL'ga ulanish (pool) va bazani avtomatik yaratish: `initDatabase()` |
| `queries.sql` | Sayt bajaradigan va hisobot uchun SQL so'rovlar |
| `.env.example` | Sozlamalar namunasi (parolsiz) |
| `package.json` | Kerakli kutubxonalar: `mysql2`, `dotenv` |

## Ishga tushirish

Talab: Node.js 18+ va MySQL 8 (yoki XAMPP / MariaDB).

```bash
npm install
cp .env.example .env      # Windows: copy .env.example .env
# .env ichiga MySQL login va parolingizni yozing
npm run db:init           # bazani, jadvallarni va namuna ma'lumotlarni yaratadi
```

Qo'lda ham bo'ladi: `mysql -u root -p < schema.sql`

Fayl qayta bajarilsa ham xavfsiz: `CREATE TABLE IF NOT EXISTS` va `INSERT IGNORE` bor ma'lumotni o'chirmaydi va takrorlamaydi.

## Jadvallar

| Jadval | Nima saqlaydi | Muhim ustunlar |
|---|---|---|
| `categories` | Kategoriyalar | `id` PK, `name` UNIQUE |
| `products` | Mahsulotlar | `price DECIMAL(10,2)`, `image`, `category_id` FK |
| `users` | Foydalanuvchilar | `email` UNIQUE, `password` (bcrypt xeshi) |
| `orders` | Buyurtmalar | `user_id` FK, `total_price`, `status` (`Pending`) |
| `order_items` | Buyurtma ichidagi mahsulotlar | `order_id` FK, `product_id` FK, `quantity`, `price` |

```mermaid
erDiagram
    categories |o--o{ products : "category_id"
    users ||--o{ orders : "user_id"
    orders ||--|{ order_items : "order_id"
    products ||--o{ order_items : "product_id"

    categories {
        INT id PK
        VARCHAR name UK
    }
    products {
        INT id PK
        VARCHAR name
        TEXT description
        DECIMAL price
        VARCHAR image
        INT category_id FK
        TIMESTAMP created_at
    }
    users {
        INT id PK
        VARCHAR full_name
        VARCHAR email UK
        VARCHAR password
        TIMESTAMP created_at
    }
    orders {
        INT id PK
        INT user_id FK
        DECIMAL total_price
        VARCHAR status
        TIMESTAMP created_at
    }
    order_items {
        INT id PK
        INT order_id FK
        INT product_id FK
        INT quantity
        DECIMAL price
    }
```

`orders` va `products` o'rtasidagi bog'lanish **ko'pga-ko'p (N:M)**: uni `order_items` oraliq jadvali saqlaydi.

### O'chirish qoidalari (`ON DELETE`)

| Bog'lanish | Qoida | Ma'nosi |
|---|---|---|
| `products.category_id` → `categories` | `SET NULL` | Kategoriya o'chsa, mahsulot qoladi |
| `orders.user_id` → `users` | `CASCADE` | Foydalanuvchi o'chsa, buyurtmalari ham o'chadi |
| `order_items.order_id` → `orders` | `CASCADE` | Buyurtma o'chsa, uning qatorlari ham o'chadi |
| `order_items.product_id` → `products` | yozilmagan | Sotilgan mahsulotni o'chirib bo'lmaydi |

## Sayt bazadan qanday foydalanadi

| API | SQL |
|---|---|
| `GET /api/products` | `products` + `categories` (LEFT JOIN) |
| `GET /api/categories` | `SELECT id, name FROM categories` |
| `POST /api/auth/register` | `INSERT INTO users` (parol bcrypt bilan xeshlanadi) |
| `POST /api/auth/login` | `SELECT ... FROM users WHERE email = ?` |
| `POST /api/orders` | Tranzaksiya: `orders` ga 1 qator, `order_items` ga N qator |

Buyurtma **tranzaksiya** ichida yoziladi, ya'ni yo to'liq saqlanadi, yo umuman saqlanmaydi:

```sql
START TRANSACTION;
SELECT id, price FROM products WHERE id IN (4, 8);          -- narx bazadan olinadi
INSERT INTO orders (user_id, total_price, status) VALUES (1, 197.99, 'Pending');
SET @order_id = LAST_INSERT_ID();                             -- yangi buyurtma id si
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (@order_id, 4, 2, 89.00);
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (@order_id, 8, 1, 19.99);
COMMIT;   -- xato bo'lsa: ROLLBACK
```

## Xavfsizlik

- Foydalanuvchi qiymatlari so'rovga `?` orqali beriladi (SQL injection'dan himoya).
- Parollar ochiq saqlanmaydi: bcrypt xeshi.
- Narx brauzerdan emas, bazadan olinadi.
- `.env` (parol) GitHub'ga yuklanmaydi: `.gitignore` da yozilgan, o'rniga `.env.example` bor.

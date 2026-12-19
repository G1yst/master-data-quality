-- Data quality checks for product master data (PostgreSQL)
-- Author: Ivan Tyshchenko

\echo '=== Check 1: products without a name ==='
SELECT sku, name
FROM products
WHERE name IS NULL OR TRIM(name) = '';

\echo '=== Check 2: invalid price ==='
SELECT sku, name, price
FROM products
WHERE price <= 0;

\echo '=== Check 3: invalid EAN ==='
SELECT sku, ean
FROM products
WHERE LENGTH(ean) <> 13 OR ean !~ '^[0-9]+$';

\echo '=== Check 4: duplicate EAN ==='
SELECT ean, COUNT(*) AS count
FROM products
GROUP BY ean
HAVING COUNT(*) > 1;

\echo '=== Check 5: orphan supplier ==='
SELECT p.sku, p.supplier_id
FROM products p
LEFT JOIN suppliers s 
ON s.id = p.supplier_id
WHERE s.id IS NULL;

\echo '=== Check 6: active product, inactive supplier ==='
SELECT p.sku, p.name, s.name
FROM products p
INNER JOIN suppliers s 
ON s.id = p.supplier_id
WHERE p.is_active = 1 AND s.is_active = 0;

\echo '=== Check 7: wrong VAT rate ==='
SELECT p.sku, p.vat_rate,
CASE WHEN c.is_food = 1 THEN 7 ELSE 19 END AS expected_vat
FROM products p
INNER JOIN categories c
ON c.id = p.category_id
WHERE p.vat_rate <> CASE WHEN c.is_food = 1 THEN 7 ELSE 19 END;

\echo '=== Summary report ==='
SELECT 'missing_name' AS issue, COUNT(*) AS n
FROM products
WHERE name IS NULL OR TRIM(name) = ''
UNION ALL
SELECT 'invalid_price', COUNT(*)
FROM products
WHERE price <= 0
UNION ALL
SELECT 'invalid_ean', COUNT(*)
FROM products
WHERE LENGTH(ean) <> 13 OR ean !~ '^[0-9]+$'
UNION ALL 
SELECT 'duplicate_ean', COUNT(*)
FROM products
WHERE ean IN (SELECT ean FROM products GROUP BY ean HAVING COUNT(*) > 1)
UNION ALL
SELECT 'orphan_supplier', COUNT(*)
FROM products p
LEFT JOIN suppliers s 
ON s.id = p.supplier_id
WHERE s.id IS NULL
UNION ALL
SELECT 'inactive_supplier', COUNT(*)
FROM products p
INNER JOIN suppliers s 
ON s.id = p.supplier_id
WHERE p.is_active = 1 AND s.is_active = 0
UNION ALL
SELECT 'wrong_vat', COUNT(*)
FROM products p
INNER JOIN categories c
ON c.id = p.category_id
WHERE p.vat_rate <> CASE WHEN c.is_food = 1 THEN 7 ELSE 19 END;

# Product master data quality checks

Automated SQL checks that find errors in product master data before they reach orders, invoices and reports. The project runs in Docker with one command.

## Problem

Bad master data breaks orders, invoices and reports. These checks find common product data errors early, before they cause problems.

## Data

A generated sample catalogue (not real company data):

|     Table     |    Rows  | Content |
|      ---      |    ---   |   ---   |
|  `products`   |    65    | SKU, name, category, supplier, price, VAT rate, EAN barcode, status |
|  `suppliers`  |    12    | supplier name, country, active or not |
|  `categories` |    10    | category name, food or non-food |

## Checks

| # | Check | Rule |
| --- | --- | --- |
| 1 | Missing name | name is empty or only spaces |
| 2 | Invalid price | price is 0 or negative |
| 3 | Invalid EAN | not exactly 13 digits |
| 4 | Duplicate EAN | same EAN on more than one product |
| 5 | Orphan supplier | supplier_id not found in suppliers |
| 6 | Active product, inactive supplier | product active, supplier inactive |
| 7 | Wrong VAT rate | food 7%, non-food 19% (Germany) |

## Result

| issue | n |
| --- | --- |
| missing_name | 5 |
| invalid_price | 3 |
| invalid_ean | 4 |
| duplicate_ean | 8 |
| orphan_supplier | 4 |
| inactive_supplier | 3 |
| wrong_vat | 6 |

## How to run

```bash
cp .env.example .env          # then change the password in .env
docker compose up             # starts the database and runs the checks
docker compose down -v        # stop and delete the data (next start loads it again)
```

## How it works

- `db` — PostgreSQL 16. On the first start it runs every `.sql` file in `db/init/` and loads the sample data.
- `checks` — waits until the database is healthy, runs `checks/data_quality_checks.sql` and stops.

## What I learned

- How to find "orphan" records with LEFT JOIN and IS NULL: rows where the reference points to nothing.
- CASE returns a value, not a condition. To check a business rule, I compare a column with that value in WHERE.
- One product can have several problems at once (for example, a wrong VAT rate and an inactive supplier), and some values, like a price of 0, need a check with the data owner before they are fixed.

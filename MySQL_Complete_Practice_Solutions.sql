-- =====================================================================
-- Ador Retail Analytics :: solutions for all 200 exercises (MySQL 8.0+)
-- Prerequisite: run the Setup and Seed scripts first.
-- Every exercise that creates a practice_ object is followed by cleanup, so this
-- file can be run top to bottom repeatedly. It never modifies the real tables.
-- Expected outputs live in the workbook sheet EXERCISE SOLUTIONS.
-- =====================================================================
USE ador_retail;
SET NAMES utf8mb4;

-- --------------------------------------------------------------------
-- B-001 | Tutorial 1 | Beginner | Orientation for a new analyst
-- Q: Display the names of all tables in the ador_retail database.
-- Why this works: SHOW TABLES reads the current database's catalog; it returns one row per table (16 tables).
-- Common mistake: Querying a table called "tables" (no such table in ador_retail).
SHOW TABLES;

-- --------------------------------------------------------------------
-- B-002 | Tutorial 1 | Beginner | Understanding the customers table
-- Q: Show the structure of the customers table (column names, types, nullability, keys).
-- Why this works: DESCRIBE lists each column with its type, NULL rule, key role and default.
-- Common mistake: Using SELECT * and guessing types from sample values.
DESCRIBE customers;

-- --------------------------------------------------------------------
-- B-003 | Tutorial 1 | Beginner | Documenting the products table
-- Q: List column_name, data_type and is_nullable for every column of the products table, in column order, using information_schema.
-- Why this works: information_schema.columns is a queryable catalog; ordinal_position keeps the original column order.
-- Common mistake: Forgetting table_schema, which would mix in same-named tables from other databases.
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'ador_retail'
  AND table_name = 'products'
ORDER BY ordinal_position;

-- --------------------------------------------------------------------
-- B-004 | Tutorial 1 | Beginner | Mapping relationships
-- Q: For the order_items table, list constraint_name, column_name, referenced_table_name and referenced_column_name from information_schema.key_column_usage, ordered by constraint_name then ordinal_position.
-- Why this works: Shows PRIMARY, the unique key, and the two foreign keys (to orders and products), proving order_items is a bridge table.
-- Common mistake: Assuming a column is a foreign key just because its name ends in _id.
SELECT constraint_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'ador_retail'
  AND table_name = 'order_items'
ORDER BY constraint_name, ordinal_position;

-- --------------------------------------------------------------------
-- B-005 | Tutorial 2 | Beginner | Contact list preview
-- Q: Show first_name, last_name and email for the first 10 customers by customer_id.
-- Why this works: Naming columns avoids SELECT *; ORDER BY makes LIMIT deterministic.
-- Common mistake: Using LIMIT 10 without ORDER BY and assuming the same rows return every time.
SELECT first_name, last_name, email
FROM customers
ORDER BY customer_id
LIMIT 10;

-- --------------------------------------------------------------------
-- B-006 | Tutorial 2 | Beginner | Report-friendly headings
-- Q: Show product_name as `Product` and unit_price as `List Price` for the first 8 products by product_id.
-- Why this works: AS renames a column in the result only; backticks protect identifiers with spaces.
-- Common mistake: Writing AS List Price without quoting, a syntax error.
SELECT product_name AS `Product`, unit_price AS `List Price`
FROM products
ORDER BY product_id
LIMIT 8;

-- --------------------------------------------------------------------
-- B-007 | Tutorial 2 | Beginner | Market coverage
-- Q: List each distinct customer region exactly once, alphabetically.
-- Why this works: DISTINCT removes duplicate rows; there are 8 regions.
-- Common mistake: Using GROUP BY without understanding it does the same job here, or listing all 1,000 rows.
SELECT DISTINCT region
FROM customers
ORDER BY region;

-- --------------------------------------------------------------------
-- B-008 | Tutorial 2 | Beginner | Segment and region combinations
-- Q: List every distinct combination of segment and region present in customers, ordered by segment then region.
-- Why this works: Each unique (segment, region) pair appears once: 3 segments x 8 regions = 24 possible pairs.
-- Common mistake: Writing SELECT DISTINCT segment, DISTINCT region (invalid).
SELECT DISTINCT segment, region
FROM customers
ORDER BY segment, region;

-- --------------------------------------------------------------------
-- B-009 | Tutorial 2 | Beginner | Latest activity
-- Q: Show order_id, order_date and order_status for the 5 most recent orders. If two orders share the same order_date, the higher order_id comes first.
-- Why this works: Sorting newest first with a tie-breaker gives a fully deterministic top 5.
-- Common mistake: Sorting ascending and taking LIMIT 5, which returns the oldest orders.
SELECT order_id, order_date, order_status
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 5;

-- --------------------------------------------------------------------
-- B-010 | Tutorial 2 | Beginner | Unit economics
-- Q: For the first 10 products by product_id, show product_name and unit_margin (unit_price minus unit_cost).
-- Why this works: unit_margin is derived per row; DECIMAL arithmetic keeps exact cents.
-- Common mistake: Storing a computed value in a table instead of calculating it when needed.
SELECT product_name, unit_price - unit_cost AS unit_margin
FROM products
ORDER BY product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- B-011 | Tutorial 2 | Beginner | Budget shelf
-- Q: Show product_name and unit_price for the 10 cheapest products. Break price ties by lower product_id.
-- Why this works: ORDER BY unit_price, product_id is deterministic.
-- Common mistake: Forgetting the tie-breaker, so equal prices may swap between runs.
SELECT product_name, unit_price
FROM products
ORDER BY unit_price, product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- B-012 | Tutorial 2 | Beginner | Catalog tree
-- Q: List category_id, category_name and parent_category_id for all categories, alphabetically by category_name.
-- Why this works: 15 rows; the four top-level categories show NULL in parent_category_id.
-- Common mistake: Treating NULL as an empty string or zero.
SELECT category_id, category_name, parent_category_id
FROM categories
ORDER BY category_name;

-- --------------------------------------------------------------------
-- B-013 | Tutorial 3 | Beginner | Regional account list
-- Q: List customer_id, first_name and last_name of Corporate customers in the Khulna region, ordered by customer_id.
-- Why this works: Both conditions must be true; string comparison uses the column's case-insensitive collation.
-- Common mistake: Using OR instead of AND, which returns all Corporate OR all Khulna customers.
SELECT customer_id, first_name, last_name
FROM customers
WHERE segment = 'Corporate'
  AND region = 'Khulna'
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-014 | Tutorial 3 | Beginner | Cancellation review
-- Q: List order_id and order_date for orders with status 'Cancelled' placed during calendar year 2023, ordered by order_date then order_id.
-- Why this works: order_date is DATETIME, so BETWEEN '2023-01-01' AND '2023-12-31' would miss most of 31 Dec; the half-open range is safe.
-- Common mistake: BETWEEN '2023-01-01' AND '2023-12-31' silently excludes orders after midnight on 31 December.
SELECT order_id, order_date
FROM orders
WHERE order_status = 'Cancelled'
  AND order_date >= '2023-01-01'
  AND order_date <  '2024-01-01'
ORDER BY order_date, order_id;

-- --------------------------------------------------------------------
-- B-015 | Tutorial 3 | Beginner | Mid-range catalog
-- Q: List product_id, product_name and unit_price for products priced from 1000 to 2000 inclusive, ordered by unit_price then product_id.
-- Why this works: BETWEEN a AND b equals >= a AND <= b.
-- Common mistake: Writing BETWEEN 2000 AND 1000 (reversed bounds returns nothing).
SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price BETWEEN 1000 AND 2000
ORDER BY unit_price, product_id;

-- --------------------------------------------------------------------
-- B-016 | Tutorial 3 | Beginner | Dormant business accounts
-- Q: List customer_id, segment and region for customers that are NOT active (is_active = 0) and whose segment is either 'Corporate' or 'Small Business', ordered by customer_id.
-- Why this works: IN keeps the intent readable; is_active is TINYINT(1) so 0 means inactive.
-- Common mistake: Writing segment = 'Corporate' OR 'Small Business' (invalid logic).
SELECT customer_id, segment, region
FROM customers
WHERE is_active = 0
  AND segment IN ('Corporate', 'Small Business')
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-017 | Tutorial 3 | Beginner | Phone catalog
-- Q: List product_id and product_name for products whose name starts with 'Smart', ordered by product_id.
-- Why this works: LIKE 'Smart%' anchors the match at the start of the text (it matches Smartphone and Smartwatch).
-- Common mistake: LIKE '%Smart%' also matches names merely containing Smart and cannot use an index prefix.
SELECT product_id, product_name
FROM products
WHERE product_name LIKE 'Smart%'
ORDER BY product_id;

-- --------------------------------------------------------------------
-- B-018 | Tutorial 3 | Beginner | Missing contact data
-- Q: List customer_id, first_name and last_name for customers with no email address on file, ordered by customer_id.
-- Why this works: IS NULL is the only correct test; email = NULL is never true.
-- Common mistake: WHERE email = NULL returns zero rows.
SELECT customer_id, first_name, last_name
FROM customers
WHERE email IS NULL
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-019 | Tutorial 3 | Beginner | Heavy items
-- Q: List product_id, product_name and weight_kg for products with a recorded weight greater than 10 kg, heaviest first, ties by product_id.
-- Why this works: weight_kg > 10 already excludes NULL; adding IS NOT NULL documents intent.
-- Common mistake: Assuming rows with NULL weight are 'light' or 'heavy'.
SELECT product_id, product_name, weight_kg
FROM products
WHERE weight_kg IS NOT NULL
  AND weight_kg > 10
ORDER BY weight_kg DESC, product_id;

-- --------------------------------------------------------------------
-- B-020 | Tutorial 3 | Beginner | Unfinished December orders
-- Q: List order_id, order_date and order_status for orders placed in December 2025 whose status is not 'Completed', ordered by order_id.
-- Why this works: Half-open date range plus a status exclusion.
-- Common mistake: Using BETWEEN with '2025-12-31' and losing the last day's afternoon orders.
SELECT order_id, order_date, order_status
FROM orders
WHERE order_date >= '2025-12-01'
  AND order_date <  '2026-01-01'
  AND order_status <> 'Completed'
ORDER BY order_id;

-- --------------------------------------------------------------------
-- B-021 | Tutorial 3 | Beginner | Targeted outreach
-- Q: List customer_id, segment and region for customers who are Corporate or Small Business AND live in Dhaka or Chattogram, ordered by customer_id.
-- Why this works: Two IN lists joined with AND express the rule without precedence traps.
-- Common mistake: segment = 'Corporate' OR segment = 'Small Business' AND region IN (...) applies the region test to only one segment.
SELECT customer_id, segment, region
FROM customers
WHERE segment IN ('Corporate', 'Small Business')
  AND region IN ('Dhaka', 'Chattogram')
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-022 | Tutorial 3 | Beginner | Supplier league table
-- Q: List all suppliers (supplier_name, country, rating) ordered by country A-Z, then rating highest first, then supplier_name A-Z.
-- Why this works: Each ORDER BY column carries its own direction; the supplier with NULL rating lands last within its country.
-- Common mistake: Applying DESC once and assuming it covers all columns.
SELECT supplier_name, country, rating
FROM suppliers
ORDER BY country ASC, rating DESC, supplier_name ASC;

-- --------------------------------------------------------------------
-- B-023 | Tutorial 3 | Beginner | Premium catalog
-- Q: Show the five most expensive products that are not discontinued: product_id, product_name, unit_price. Break ties by lower product_id.
-- Why this works: Filter first, sort, then cut to five.
-- Common mistake: Using LIMIT 5 before filtering conceptually (picking top 5 overall then removing discontinued ones).
SELECT product_id, product_name, unit_price
FROM products
WHERE discontinued = 0
ORDER BY unit_price DESC, product_id
LIMIT 5;

-- --------------------------------------------------------------------
-- B-024 | Tutorial 3 | Beginner | 2024 hires
-- Q: List employee_id, first_name, last_name and hire_date for employees hired during 2024 who are still active, ordered by hire_date then employee_id.
-- Why this works: DATE ranges can use BETWEEN safely, but the half-open habit is consistent.
-- Common mistake: Using YEAR(hire_date) = 2024 on a large indexed table, which prevents index use.
SELECT employee_id, first_name, last_name, hire_date
FROM employees
WHERE hire_date >= '2024-01-01'
  AND hire_date <  '2025-01-01'
  AND is_active = TRUE
ORDER BY hire_date, employee_id;

-- --------------------------------------------------------------------
-- B-025 | Tutorial 4 | Beginner | Pricing tiers
-- Q: For the first 12 products by product_id show product_name, unit_price and price_tier: 'Budget' if price < 1000, 'Mid' if price < 10000, otherwise 'Premium'.
-- Why this works: Because branches are evaluated in order, the second WHEN needs no lower bound.
-- Common mistake: Forgetting END, or ordering WHEN branches so a broad test hides a narrow one.
SELECT product_name,
       unit_price,
       CASE
           WHEN unit_price < 1000  THEN 'Budget'
           WHEN unit_price < 10000 THEN 'Mid'
           ELSE 'Premium'
       END AS price_tier
FROM products
ORDER BY product_id
LIMIT 12;

-- --------------------------------------------------------------------
-- B-026 | Tutorial 4 | Beginner | Line revenue
-- Q: For order_id 1, show order_item_id, quantity, unit_price, discount_pct and line_revenue = quantity * unit_price * (1 - discount_pct / 100), ordered by order_item_id.
-- Why this works: Revenue is price after discount times quantity; DECIMAL arithmetic avoids float error.
-- Common mistake: Using discount_pct directly as a multiplier (5 instead of 0.05).
SELECT order_item_id, quantity, unit_price, discount_pct,
       quantity * unit_price * (1 - discount_pct / 100) AS line_revenue
FROM order_items
WHERE order_id = 1
ORDER BY order_item_id;

-- --------------------------------------------------------------------
-- B-027 | Tutorial 4 | Beginner | Filling blanks for a mailing
-- Q: For customer_id 1 to 40, show customer_id and email, replacing a missing email with the text '(missing)'. Order by customer_id.
-- Why this works: COALESCE handles NULL for display without changing stored data.
-- Common mistake: Using IFNULL or CASE inconsistently, or comparing with = NULL.
SELECT customer_id, COALESCE(email, '(missing)') AS email_or_placeholder
FROM customers
WHERE customer_id BETWEEN 1 AND 40
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-028 | Tutorial 4 | Beginner | Name formatting
-- Q: For customer_id 1 to 10 show customer_id, full_name (first_name, a space, last_name) and region in UPPER case.
-- Why this works: CONCAT_WS(' ', a, b) is a NULL-tolerant alternative.
-- Common mistake: Using + to join strings (it adds numbers in MySQL).
SELECT customer_id,
       CONCAT(first_name, ' ', last_name) AS full_name,
       UPPER(region) AS region_upper
FROM customers
WHERE customer_id BETWEEN 1 AND 10
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- B-029 | Tutorial 4 | Beginner | Order calendar
-- Q: For order_id 1 to 10 show order_id, order_year, order_month (number) and weekday name (DAYNAME) of order_date.
-- Why this works: These functions extract parts; the weekday name is in English by default.
-- Common mistake: Applying YEAR() inside WHERE on a huge indexed column instead of a range.
SELECT order_id, YEAR(order_date) AS order_year, MONTH(order_date) AS order_month, DAYNAME(order_date) AS weekday
FROM orders
WHERE order_id BETWEEN 1 AND 10
ORDER BY order_id;

-- --------------------------------------------------------------------
-- B-030 | Tutorial 4 | Beginner | Safe margin percentage
-- Q: For product_id 1 to 10 show product_name and margin_pct = (unit_price - unit_cost) / unit_price * 100 rounded to 1 decimal, guarding against a zero price with NULLIF.
-- Why this works: MySQL returns NULL for division by zero by default, but explicit NULLIF documents intent and survives strict modes.
-- Common mistake: Dividing by a column that may be 0 with no guard.
SELECT product_name,
       ROUND((unit_price - unit_cost) / NULLIF(unit_price, 0) * 100, 1) AS margin_pct
FROM products
WHERE product_id BETWEEN 1 AND 10
ORDER BY product_id;

-- --------------------------------------------------------------------
-- B-031 | Tutorial 4 | Beginner | Employee status label
-- Q: For employee_id 1 to 10 show employee_id, job_title and status where status is 'Active' when is_active is true, else 'Inactive'. Use IF().
-- Why this works: IF() is MySQL shorthand for a two-way CASE.
-- Common mistake: Using IIF (SQL Server syntax) which does not exist in MySQL.
SELECT employee_id, job_title, IF(is_active, 'Active', 'Inactive') AS status
FROM employees
WHERE employee_id BETWEEN 1 AND 10
ORDER BY employee_id;

-- --------------------------------------------------------------------
-- B-032 | Tutorial 4 | Beginner | Delivery speed
-- Q: For shipment_id 1 to 12 that have a delivered_date, show shipment_id and transit_days = days between shipped_date and delivered_date. Order by shipment_id.
-- Why this works: DATEDIFF(end, start) is positive when end is after start.
-- Common mistake: Reversing the arguments and getting negative days.
SELECT shipment_id, DATEDIFF(delivered_date, shipped_date) AS transit_days
FROM shipments
WHERE shipment_id BETWEEN 1 AND 12
  AND delivered_date IS NOT NULL
ORDER BY shipment_id;

-- --------------------------------------------------------------------
-- B-033 | Tutorial 5 | Beginner | Customer base size
-- Q: In one query return total_customers (all rows) and active_customers (is_active = 1).
-- Why this works: SUM(is_active) adds up the 1s; COUNT(*) counts rows.
-- Common mistake: COUNT(is_active), which counts both 0 and 1 because neither is NULL.
SELECT COUNT(*) AS total_customers, SUM(is_active) AS active_customers
FROM customers;

-- --------------------------------------------------------------------
-- B-034 | Tutorial 5 | Beginner | How complete is email data
-- Q: In one query return total_customers, customers_with_email using COUNT(email), and customers_missing_email.
-- Why this works: The difference between COUNT(*) and COUNT(email) is the number of missing emails.
-- Common mistake: Assuming COUNT(email) counts rows.
SELECT COUNT(*) AS total_customers,
       COUNT(email) AS customers_with_email,
       COUNT(*) - COUNT(email) AS customers_missing_email
FROM customers;

-- --------------------------------------------------------------------
-- B-035 | Tutorial 5 | Beginner | Price spread
-- Q: Return the minimum, maximum and average unit_price of all products (average rounded to 2 decimals) as min_price, max_price, avg_price.
-- Why this works: All three aggregates scan the same rows once.
-- Common mistake: Selecting product_name alongside MIN without grouping (invalid or misleading).
SELECT MIN(unit_price) AS min_price,
       MAX(unit_price) AS max_price,
       ROUND(AVG(unit_price), 2) AS avg_price
FROM products;

-- --------------------------------------------------------------------
-- B-036 | Tutorial 5 | Beginner | Customers per region
-- Q: Count customers per region. Show region and customer_count, largest first, ties alphabetical.
-- Why this works: One output row per region.
-- Common mistake: Omitting GROUP BY so one total is returned (or an error under ONLY_FULL_GROUP_BY).
SELECT region, COUNT(*) AS customer_count
FROM customers
GROUP BY region
ORDER BY customer_count DESC, region;

-- --------------------------------------------------------------------
-- B-037 | Tutorial 5 | Beginner | Order status mix
-- Q: Count orders per order_status. Show order_status and order_count, largest first.
-- Why this works: Aliases defined in SELECT can be used in ORDER BY.
-- Common mistake: Using the alias inside WHERE (not allowed).
SELECT order_status, COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- --------------------------------------------------------------------
-- B-038 | Tutorial 5 | Beginner | Shipping fees by channel
-- Q: For each sales_channel show order_count and total_shipping_fee, ordered by sales_channel.
-- Why this works: SUM ignores NULLs; shipping_fee is NOT NULL here.
-- Common mistake: Grouping by shipping_fee instead of sales_channel.
SELECT sales_channel, COUNT(*) AS order_count, SUM(shipping_fee) AS total_shipping_fee
FROM orders
GROUP BY sales_channel
ORDER BY sales_channel;

-- --------------------------------------------------------------------
-- B-039 | Tutorial 5 | Beginner | Large regions
-- Q: Show regions that have more than 100 customers: region and customer_count, largest first, ties alphabetical.
-- Why this works: HAVING runs after grouping so it can use aggregates.
-- Common mistake: Putting COUNT(*) > 100 in WHERE (error).
SELECT region, COUNT(*) AS customer_count
FROM customers
GROUP BY region
HAVING COUNT(*) > 100
ORDER BY customer_count DESC, region;

-- --------------------------------------------------------------------
-- B-040 | Tutorial 5 | Beginner | Segment by region matrix
-- Q: Count customers for each segment and region combination. Show segment, region, customer_count ordered by segment then region.
-- Why this works: One row per (segment, region) pair that exists.
-- Common mistake: Grouping by only one of the two columns.
SELECT segment, region, COUNT(*) AS customer_count
FROM customers
GROUP BY segment, region
ORDER BY segment, region;

-- --------------------------------------------------------------------
-- I-001 | Tutorial 3 | Intermediate | Surname campaign list
-- Q: List customer_id, first_name, last_name and region for active customers (is_active = 1) in Dhaka whose last_name starts with 'Ch' or 'Kh'. Use REGEXP_LIKE. Order by customer_id.
-- Why this works: Regular expressions express alternatives compactly; ^ anchors to the start. REGEXP_LIKE exists from MySQL 8.0.4.
-- Common mistake: Using the old REGEXP operator without anchors and matching names that merely contain Ch.
SELECT customer_id, first_name, last_name, region
FROM customers
WHERE is_active = 1
  AND region = 'Dhaka'
  AND REGEXP_LIKE(last_name, '^(Ch|Kh)')
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- I-002 | Tutorial 3 | Intermediate | Q4 2024 problem orders
-- Q: List order_id, order_date, order_status and sales_channel for orders placed in Q4 2024 (1 Oct to 31 Dec inclusive) that were Cancelled or Returned AND came through the 'Store' or 'Marketplace' channel. Order by order_id.
-- Why this works: Without parentheses, AND binds tighter than OR and the channel filter would apply to only one status.
-- Common mistake: status = 'Cancelled' OR status = 'Returned' AND channel IN (...) returns every Cancelled order from any channel.
SELECT order_id, order_date, order_status, sales_channel
FROM orders
WHERE order_date >= '2024-10-01'
  AND order_date <  '2025-01-01'
  AND order_status IN ('Cancelled', 'Returned')
  AND sales_channel IN ('Store', 'Marketplace')
ORDER BY order_id;

-- --------------------------------------------------------------------
-- I-003 | Tutorial 3 | Intermediate | Win-back candidates
-- Q: List customer_id, signup_date and loyalty_points for inactive customers (is_active = 0) who signed up in the first half of 2024 (1 Jan to 30 Jun inclusive) and hold more than 100 loyalty points. Highest points first, ties by customer_id.
-- Why this works: Combine date range, status, and threshold with AND.
-- Common mistake: BETWEEN '2024-01-01' AND '2024-06-30' is fine for DATE, but fails for DATETIME columns.
SELECT customer_id, signup_date, loyalty_points
FROM customers
WHERE is_active = 0
  AND signup_date >= '2024-01-01'
  AND signup_date <= '2024-06-30'
  AND loyalty_points > 100
ORDER BY loyalty_points DESC, customer_id;

-- --------------------------------------------------------------------
-- I-004 | Tutorial 3 | Intermediate | Products needing data review
-- Q: List product_id, product_name, unit_price and weight_kg for products launched in 2024, not discontinued, priced above 5000, where the weight is either missing or greater than 5 kg. Order by product_id.
-- Why this works: weight_kg > 5 alone silently drops rows with NULL weight.
-- Common mistake: Using weight_kg > 5 OR weight_kg = NULL.
SELECT product_id, product_name, unit_price, weight_kg
FROM products
WHERE launch_date >= '2024-01-01'
  AND launch_date <  '2025-01-01'
  AND discontinued = 0
  AND unit_price > 5000
  AND (weight_kg IS NULL OR weight_kg > 5)
ORDER BY product_id;

-- --------------------------------------------------------------------
-- I-005 | Tutorial 4 | Intermediate | Discount value
-- Q: For order_id 1 to 30, show order_item_id, order_id, list_amount (quantity * unit_price), discount_amount and line_revenue, all rounded to 2 decimals, only for lines with discount_pct > 0. Order by order_item_id.
-- Why this works: line_revenue = list_amount - discount_amount.
-- Common mistake: Rounding each component differently so list - discount no longer equals revenue.
SELECT order_item_id, order_id,
       ROUND(quantity * unit_price, 2) AS list_amount,
       ROUND(quantity * unit_price * discount_pct / 100, 2) AS discount_amount,
       ROUND(quantity * unit_price * (1 - discount_pct / 100), 2) AS line_revenue
FROM order_items
WHERE order_id BETWEEN 1 AND 30
  AND discount_pct > 0
ORDER BY order_item_id;

-- --------------------------------------------------------------------
-- I-006 | Tutorial 4 | Intermediate | Customer ages
-- Q: For the first 15 customers (by customer_id) that have a birth_date, show customer_id, birth_date, age_years as of 2025-12-31 (completed years) and age_band: 'Under 30', '30-44', '45+'. Use TIMESTAMPDIFF.
-- Why this works: Using a fixed as-of date keeps results reproducible; NOW() would change daily.
-- Common mistake: Using YEAR(end) - YEAR(start), which ignores whether the birthday has passed.
SELECT customer_id, birth_date,
       TIMESTAMPDIFF(YEAR, birth_date, '2025-12-31') AS age_years,
       CASE
           WHEN TIMESTAMPDIFF(YEAR, birth_date, '2025-12-31') < 30 THEN 'Under 30'
           WHEN TIMESTAMPDIFF(YEAR, birth_date, '2025-12-31') < 45 THEN '30-44'
           ELSE '45+'
       END AS age_band
FROM customers
WHERE birth_date IS NOT NULL
ORDER BY customer_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-007 | Tutorial 4 | Intermediate | Employee tenure
-- Q: For all employees show employee_id, hire_date, tenure_months as of 2025-12-31 (TIMESTAMPDIFF in months) and tenure_band: 'Under 1 year' (<12 months), '1-2 years' (12-35), '3+ years'. Order by employee_id, first 15 rows only.
-- Why this works: CASE branches tested in order give clean, non-overlapping bands.
-- Common mistake: Overlapping bands such as <=12 and >=12.
SELECT employee_id, hire_date,
       TIMESTAMPDIFF(MONTH, hire_date, '2025-12-31') AS tenure_months,
       CASE
           WHEN TIMESTAMPDIFF(MONTH, hire_date, '2025-12-31') < 12 THEN 'Under 1 year'
           WHEN TIMESTAMPDIFF(MONTH, hire_date, '2025-12-31') < 36 THEN '1-2 years'
           ELSE '3+ years'
       END AS tenure_band
FROM employees
ORDER BY employee_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-008 | Tutorial 4 | Intermediate | Phone standardisation
-- Q: Some customer phones are stored as +8801XXXXXXXXX or with a hyphen (01X-XXXXXXXX). For those customers only, show customer_id, phone and clean_phone in the standard 11-digit form 01XXXXXXXXX. Order by customer_id, first 15 rows only.
-- Why this works: CASE picks the cleaning rule per row; REPLACE removes the hyphen.
-- Common mistake: Replacing every '0' or trimming a fixed number of characters from all rows.
SELECT customer_id, phone,
       CASE
           WHEN phone LIKE '+880%' THEN CONCAT('0', SUBSTRING(phone, 5))
           ELSE REPLACE(phone, '-', '')
       END AS clean_phone
FROM customers
WHERE phone LIKE '+880%' OR phone LIKE '%-%'
ORDER BY customer_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-009 | Tutorial 4 | Intermediate | Month buckets
-- Q: For order_id 1 to 12 show order_id, order_date and month_start, the first day of the month of order_date formatted as 'YYYY-MM-01' using DATE_FORMAT.
-- Why this works: Month buckets are the standard grouping key for time series.
-- Common mistake: Using '%m' and '%M' interchangeably (number vs month name).
SELECT order_id, order_date, DATE_FORMAT(order_date, '%Y-%m-01') AS month_start
FROM orders
WHERE order_id BETWEEN 1 AND 12
ORDER BY order_id;

-- --------------------------------------------------------------------
-- I-010 | Tutorial 4 | Intermediate | Delivery speed bands
-- Q: For shipment_id 1 to 20 that have a delivered_date show shipment_id, transit_days (DATEDIFF) and speed_band: 'Fast' (<=2 days), 'Standard' (3-5), 'Slow' (>5). Order by shipment_id.
-- Why this works: Bands depend on DATEDIFF(delivered_date, shipped_date).
-- Common mistake: Forgetting that negative values (bad data) also fall into 'Fast'.
SELECT shipment_id,
       DATEDIFF(delivered_date, shipped_date) AS transit_days,
       CASE
           WHEN DATEDIFF(delivered_date, shipped_date) <= 2 THEN 'Fast'
           WHEN DATEDIFF(delivered_date, shipped_date) <= 5 THEN 'Standard'
           ELSE 'Slow'
       END AS speed_band
FROM shipments
WHERE shipment_id BETWEEN 1 AND 20
  AND delivered_date IS NOT NULL
ORDER BY shipment_id;

-- --------------------------------------------------------------------
-- I-011 | Tutorial 4 | Intermediate | City name clean-up
-- Q: Find addresses whose city has leading/trailing spaces, is entirely lower case, or entirely upper case (case-sensitive comparison). Show address_id, city and clean_city (trimmed, first letter upper case, rest lower case). Order by address_id, first 12 rows.
-- Why this works: The default collation is case-insensitive, so BINARY is needed to detect case problems. Multi-word cities such as Cox's Bazar lose the capital B in this simple rule.
-- Common mistake: Comparing city = LOWER(city) without BINARY, which is always true under a case-insensitive collation.
SELECT address_id, city,
       CONCAT(UPPER(LEFT(TRIM(city), 1)), LOWER(SUBSTRING(TRIM(city), 2))) AS clean_city
FROM customer_addresses
WHERE city <> TRIM(city)
   OR BINARY city = BINARY LOWER(city)
   OR BINARY city = BINARY UPPER(city)
ORDER BY address_id
LIMIT 12;

-- --------------------------------------------------------------------
-- I-012 | Tutorial 4 | Intermediate | Why DECIMAL matters
-- Q: In one row show decimal_sum (0.1 + 0.2 using DECIMAL literals), double_sum (the same values cast to DOUBLE and added) and double_equals_0_3 (does the DOUBLE sum equal 0.3?).
-- Why this works: DOUBLE cannot represent 0.1 exactly, so the sum is 0.30000000000000004 and the equality test returns 0. This is why money columns use DECIMAL.
-- Common mistake: Storing prices in FLOAT/DOUBLE columns.
SELECT 0.1 + 0.2 AS decimal_sum,
       CAST(0.1 AS DOUBLE) + CAST(0.2 AS DOUBLE) AS double_sum,
       (CAST(0.1 AS DOUBLE) + CAST(0.2 AS DOUBLE) = 0.3) AS double_equals_0_3;

-- --------------------------------------------------------------------
-- I-013 | Tutorial 5 | Intermediate | Gross units and lines
-- Q: Across all order_items (regardless of order status) return total_units (SUM of quantity) and gross_line_revenue (SUM of quantity * unit_price * (1 - discount_pct/100)) rounded to 2 decimals.
-- Why this works: Summing line revenue first and rounding once avoids cumulative rounding error.
-- Common mistake: Summing ROUND(line, 0) per row.
SELECT SUM(quantity) AS total_units,
       ROUND(SUM(quantity * unit_price * (1 - discount_pct / 100)), 2) AS gross_line_revenue
FROM order_items;

-- --------------------------------------------------------------------
-- I-014 | Tutorial 5 | Intermediate | Purchasing customers
-- Q: Return total_orders, distinct_customers (customers with at least one order) and orders_per_buying_customer (total_orders / distinct_customers rounded to 2 decimals).
-- Why this works: The denominator is customers who bought, not all customers; that choice must be stated.
-- Common mistake: Dividing by total customers in the customers table.
SELECT COUNT(*) AS total_orders,
       COUNT(DISTINCT customer_id) AS distinct_customers,
       ROUND(COUNT(*) / COUNT(DISTINCT customer_id), 2) AS orders_per_buying_customer
FROM orders;

-- --------------------------------------------------------------------
-- I-015 | Tutorial 5 | Intermediate | Yearly order volume
-- Q: For each year show order_year, order_count and total_shipping_fee. Order by order_year.
-- Why this works: GROUP BY YEAR(order_date) creates one group per year.
-- Common mistake: Grouping by order_date, creating one group per timestamp.
SELECT YEAR(order_date) AS order_year, COUNT(*) AS order_count, SUM(shipping_fee) AS total_shipping_fee
FROM orders
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- --------------------------------------------------------------------
-- I-016 | Tutorial 5 | Intermediate | 2025 monthly trend
-- Q: For calendar year 2025 show month_start (DATE_FORMAT '%Y-%m-01') and order_count, ordered by month_start.
-- Why this works: A range filter on the raw column is index-friendly and the group key formats the month.
-- Common mistake: Grouping by MONTH(order_date) alone, which merges different years.
SELECT DATE_FORMAT(order_date, '%Y-%m-01') AS month_start, COUNT(*) AS order_count
FROM orders
WHERE order_date >= '2025-01-01'
  AND order_date <  '2026-01-01'
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
ORDER BY month_start;

-- --------------------------------------------------------------------
-- I-017 | Tutorial 5 | Intermediate | Average shipping fee, two definitions
-- Q: For each sales_channel show avg_fee_all_orders (AVG of shipping_fee including free-shipping orders) and avg_fee_charged_orders (AVG over only orders with shipping_fee > 0), both rounded to 2 decimals. Order by sales_channel.
-- Why this works: Both averages are valid but answer different questions; the denominator changes.
-- Common mistake: Reporting one 'average shipping fee' without saying whether free shipping is included.
SELECT sales_channel,
       ROUND(AVG(shipping_fee), 2) AS avg_fee_all_orders,
       ROUND(AVG(NULLIF(shipping_fee, 0)), 2) AS avg_fee_charged_orders
FROM orders
GROUP BY sales_channel
ORDER BY sales_channel;

-- --------------------------------------------------------------------
-- I-018 | Tutorial 5 | Intermediate | Status pivot by year
-- Q: For each order_year show completed, cancelled, returned and pending order counts as four separate columns using conditional aggregation. Order by order_year.
-- Why this works: Conditional aggregation pivots categories into columns in a single scan.
-- Common mistake: Running four separate queries or using four joins.
SELECT YEAR(order_date) AS order_year,
       SUM(order_status = 'Completed') AS completed,
       SUM(order_status = 'Cancelled') AS cancelled,
       SUM(order_status = 'Returned')  AS returned,
       SUM(order_status = 'Pending')   AS pending
FROM orders
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- --------------------------------------------------------------------
-- I-019 | Tutorial 5 | Intermediate | Frequent buyers
-- Q: List customers with at least 8 orders: customer_id and order_count, most orders first, ties by customer_id.
-- Why this works: GROUP BY customer, then keep groups meeting the threshold.
-- Common mistake: Using WHERE COUNT(*) >= 8 (invalid).
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 8
ORDER BY order_count DESC, customer_id;

-- --------------------------------------------------------------------
-- I-020 | Tutorial 5 | Intermediate | Bulk-selling products
-- Q: List products whose total quantity sold across all order_items is at least 500: product_id and total_units, largest first, ties by product_id.
-- Why this works: Quantities include a few very large outlier lines that can dominate a product's total.
-- Common mistake: Filtering quantity >= 500 in WHERE, which tests single lines not product totals.
SELECT product_id, SUM(quantity) AS total_units
FROM order_items
GROUP BY product_id
HAVING SUM(quantity) >= 500
ORDER BY total_units DESC, product_id;

-- --------------------------------------------------------------------
-- I-021 | Tutorial 5 | Intermediate | Payment status summary
-- Q: For each payment_status show payment_count, total_amount and avg_amount (rounded to 2 decimals). Order by payment_status.
-- Why this works: Summarising by status is the first step in payment reconciliation.
-- Common mistake: Mixing Failed and Refunded amounts into 'revenue'.
SELECT payment_status, COUNT(*) AS payment_count, SUM(amount) AS total_amount, ROUND(AVG(amount), 2) AS avg_amount
FROM payments
GROUP BY payment_status
ORDER BY payment_status;

-- --------------------------------------------------------------------
-- I-022 | Tutorial 5 | Intermediate | Stock below reorder level
-- Q: For each warehouse_id show total_units_on_hand and skus_below_reorder (count of inventory rows where quantity_on_hand < reorder_level). Order by warehouse_id.
-- Why this works: Counting shortages per warehouse is a standard operational KPI.
-- Common mistake: Comparing the sums of the two columns instead of row by row.
SELECT warehouse_id,
       SUM(quantity_on_hand) AS total_units_on_hand,
       SUM(quantity_on_hand < reorder_level) AS skus_below_reorder
FROM inventory
GROUP BY warehouse_id
ORDER BY warehouse_id;

-- --------------------------------------------------------------------
-- I-023 | Tutorial 5 | Intermediate | Return reasons
-- Q: For each return reason show return_count, units_returned (SUM of quantity_returned) and total_refund (SUM of refund_amount). Most frequent first, ties by reason.
-- Why this works: Reasons ranked by frequency guide quality investigations.
-- Common mistake: Reporting only counts and ignoring refund value.
SELECT reason, COUNT(*) AS return_count, SUM(quantity_returned) AS units_returned, SUM(refund_amount) AS total_refund
FROM returns
GROUP BY reason
ORDER BY return_count DESC, reason;

-- --------------------------------------------------------------------
-- I-024 | Tutorial 5 | Intermediate | Channel reach
-- Q: For each sales_channel show order_count and distinct_customers. Order by sales_channel.
-- Why this works: A customer can use several channels, so distinct customers per channel will not add up to the overall total.
-- Common mistake: Summing distinct_customers across channels to get total customers.
SELECT sales_channel, COUNT(*) AS order_count, COUNT(DISTINCT customer_id) AS distinct_customers
FROM orders
GROUP BY sales_channel
ORDER BY sales_channel;

-- --------------------------------------------------------------------
-- I-025 | Tutorial 6 | Intermediate | Order with customer
-- Q: For the first 10 orders by order_id show order_id, order_date, the customer's full_name (first and last name) and region.
-- Why this works: INNER JOIN keeps only orders that have a matching customer; the foreign key guarantees all do.
-- Common mistake: Forgetting the ON clause, producing a cross join of 3,000 x 1,000 rows.
SELECT o.order_id, o.order_date,
       CONCAT(c.first_name, ' ', c.last_name) AS full_name,
       c.region
FROM orders AS o
INNER JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY o.order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- I-026 | Tutorial 6 | Intermediate | Catalog with category and supplier
-- Q: For the first 10 products by product_id show product_name, category_name and supplier_name.
-- Why this works: Chain joins from the table holding the foreign keys.
-- Common mistake: Joining categories to suppliers directly (they are not related).
SELECT p.product_name, c.category_name, s.supplier_name
FROM products AS p
JOIN categories AS c ON c.category_id = p.category_id
JOIN suppliers  AS s ON s.supplier_id = p.supplier_id
ORDER BY p.product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- I-027 | Tutorial 6 | Intermediate | Customers who never bought
-- Q: List customer_id, first_name, last_name and signup_date for customers who have never placed an order, using LEFT JOIN ... IS NULL. Order by customer_id, first 15 rows only.
-- Why this works: LEFT JOIN keeps all customers; rows with no order have NULL order_id.
-- Common mistake: Testing a non-key column that can itself be NULL.
SELECT c.customer_id, c.first_name, c.last_name, c.signup_date
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-028 | Tutorial 6 | Intermediate | Products that never sold
-- Q: List product_id, product_name and launch_date for products that appear in no order_items row. Order by product_id.
-- Why this works: These are candidates for the slow-moving / never-sold review.
-- Common mistake: INNER JOIN, which can only ever return products that did sell.
SELECT p.product_id, p.product_name, p.launch_date
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;

-- --------------------------------------------------------------------
-- I-029 | Tutorial 6 | Intermediate | Revenue by sub-category
-- Q: Net product revenue by category: for Completed orders only, show category_name and net_revenue = SUM(quantity * unit_price * (1 - discount_pct/100)) rounded to 2 decimals, excluding shipping. Highest revenue first.
-- Why this works: Revenue is defined from order_items of Completed orders; shipping fees and Returned/Cancelled orders are excluded by definition.
-- Common mistake: Summing orders.shipping_fee after joining to order_items (duplicate multiplication).
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN categories AS c ON c.category_id = p.category_id
WHERE o.order_status = 'Completed'
GROUP BY c.category_id, c.category_name
ORDER BY net_revenue DESC;

-- --------------------------------------------------------------------
-- I-030 | Tutorial 6 | Intermediate | Revenue by customer region
-- Q: For Completed orders show each customer region with order_count (distinct orders) and net_revenue (line revenue excl. shipping, 2 decimals). Highest revenue first.
-- Why this works: Joining to order_items multiplies order rows, so COUNT(*) would count items not orders.
-- Common mistake: COUNT(*) after a one-to-many join.
SELECT c.region,
       COUNT(DISTINCT o.order_id) AS order_count,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.region
ORDER BY net_revenue DESC;

-- --------------------------------------------------------------------
-- I-031 | Tutorial 6 | Intermediate | ON versus WHERE in outer joins
-- Q: For customers in the Khulna region show customer_id and orders_2025, the number of orders they placed in 2025 (0 if none). Customers with no 2025 orders must still appear. Order by orders_2025 DESC then customer_id, first 15 rows.
-- Why this works: A date test in WHERE would remove the NULL-extended rows and silently turn the LEFT JOIN into an INNER JOIN.
-- Common mistake: WHERE o.order_date >= '2025-01-01' after a LEFT JOIN drops customers with no 2025 orders.
SELECT c.customer_id, COUNT(o.order_id) AS orders_2025
FROM customers AS c
LEFT JOIN orders AS o
       ON o.customer_id = c.customer_id
      AND o.order_date >= '2025-01-01'
      AND o.order_date <  '2026-01-01'
WHERE c.region = 'Khulna'
GROUP BY c.customer_id
ORDER BY orders_2025 DESC, c.customer_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-032 | Tutorial 6 | Intermediate | Who reports to whom
-- Q: Using a self join on employees, show employee_id, employee_name, and manager_name (NULL for the CEO) for employee_id 1 to 12.
-- Why this works: The CEO has no manager, so LEFT JOIN keeps them with NULL.
-- Common mistake: INNER JOIN, which drops the CEO.
SELECT e.employee_id,
       CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM employees AS e
LEFT JOIN employees AS m ON m.employee_id = e.manager_id
WHERE e.employee_id BETWEEN 1 AND 12
ORDER BY e.employee_id;

-- --------------------------------------------------------------------
-- I-033 | Tutorial 6 | Intermediate | Top referrers
-- Q: Using a self join on customers, list the 5 customers who referred the most other customers: referrer_id, referrer_name and referred_count. Most referrals first, ties by referrer_id.
-- Why this works: Group the referred customers by the referrer.
-- Common mistake: Grouping by the referred customer instead of the referrer.
SELECT r.customer_id AS referrer_id,
       CONCAT(r.first_name, ' ', r.last_name) AS referrer_name,
       COUNT(*) AS referred_count
FROM customers AS c
JOIN customers AS r ON r.customer_id = c.referred_by_customer_id
GROUP BY r.customer_id, r.first_name, r.last_name
ORDER BY referred_count DESC, r.customer_id
LIMIT 5;

-- --------------------------------------------------------------------
-- I-034 | Tutorial 6 | Intermediate | Completed orders without a Paid payment
-- Q: List order_id and order_date for Completed orders that have no payment row with status 'Paid'. Order by order_id.
-- Why this works: Orders with only Failed or no payment rows qualify; a WHERE on payment_status would hide them.
-- Common mistake: WHERE p.payment_status <> 'Paid' misses orders with no payments at all.
SELECT o.order_id, o.order_date
FROM orders AS o
LEFT JOIN payments AS p
       ON p.order_id = o.order_id
      AND p.payment_status = 'Paid'
WHERE o.order_status = 'Completed'
  AND p.payment_id IS NULL
ORDER BY o.order_id;

-- --------------------------------------------------------------------
-- I-035 | Tutorial 6 | Intermediate | Avoiding duplicate multiplication
-- Q: Return order_count and total_shipping_fee for Completed orders placed in 2024, without letting joins multiply the fee. (Use only the orders table.)
-- Why this works: Joining to order_items repeats each order's shipping_fee once per line, inflating the total.
-- Common mistake: SUM(o.shipping_fee) after JOIN order_items.
SELECT COUNT(*) AS order_count, SUM(shipping_fee) AS total_shipping_fee
FROM orders
WHERE order_status = 'Completed'
  AND order_date >= '2024-01-01'
  AND order_date <  '2025-01-01';

-- --------------------------------------------------------------------
-- I-036 | Tutorial 6 | Intermediate | Low stock in Khulna
-- Q: For 'Khulna Depot' list product_name, quantity_on_hand and reorder_level for products below reorder level. Order by product_name.
-- Why this works: A three-table join where inventory is the bridge.
-- Common mistake: Filtering warehouse_id by guessing its number instead of joining on the name.
SELECT p.product_name, i.quantity_on_hand, i.reorder_level
FROM inventory AS i
JOIN warehouses AS w ON w.warehouse_id = i.warehouse_id
JOIN products   AS p ON p.product_id   = i.product_id
WHERE w.warehouse_name = 'Khulna Depot'
  AND i.quantity_on_hand < i.reorder_level
ORDER BY p.product_name;

-- --------------------------------------------------------------------
-- I-037 | Tutorial 6 | Intermediate | Warehouse by top-level category grid
-- Q: Use a CROSS JOIN to list every combination of warehouse_name and top-level category (parent_category_id IS NULL). Order by warehouse_name then category_name.
-- Why this works: 5 warehouses x 4 top-level categories = 20 rows, a scaffold for later LEFT JOINs.
-- Common mistake: Accidentally cross joining large tables by omitting ON.
SELECT w.warehouse_name, c.category_name
FROM warehouses AS w
CROSS JOIN categories AS c
WHERE c.parent_category_id IS NULL
ORDER BY w.warehouse_name, c.category_name;

-- --------------------------------------------------------------------
-- I-038 | Tutorial 6 | Intermediate | Warehouse delivery performance
-- Q: For shipments with status 'Delivered' show warehouse_name, shipments_delivered and avg_transit_days (DATEDIFF, rounded to 2 decimals). Order by warehouse_name.
-- Why this works: Average transit days are only meaningful where delivered_date exists; a few bad rows slightly distort the average (see the debugging lab).
-- Common mistake: Including In Transit rows with NULL delivered_date and assuming they count as zero days.
SELECT w.warehouse_name,
       COUNT(*) AS shipments_delivered,
       ROUND(AVG(DATEDIFF(s.delivered_date, s.shipped_date)), 2) AS avg_transit_days
FROM shipments AS s
JOIN warehouses AS w ON w.warehouse_id = s.warehouse_id
WHERE s.shipment_status = 'Delivered'
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY w.warehouse_name;

-- --------------------------------------------------------------------
-- I-039 | Tutorial 6 | Intermediate | Clicks per campaign
-- Q: For every campaign show campaign_id, campaign_name and click_count (interaction_type = 'Click'), including campaigns with zero clicks. Order by campaign_id.
-- Why this works: COUNT(i.interaction_id) counts only matched rows.
-- Common mistake: Filtering the type in WHERE and losing campaigns without clicks.
SELECT m.campaign_id, m.campaign_name, COUNT(i.interaction_id) AS click_count
FROM marketing_campaigns AS m
LEFT JOIN campaign_interactions AS i
       ON i.campaign_id = m.campaign_id
      AND i.interaction_type = 'Click'
GROUP BY m.campaign_id, m.campaign_name
ORDER BY m.campaign_id;

-- --------------------------------------------------------------------
-- I-040 | Tutorial 6 | Intermediate | RIGHT JOIN supplier catalogue
-- Q: Using RIGHT JOIN from products to suppliers, list supplier_id, supplier_name and product_count for every supplier (including suppliers with no products). Order by supplier_id.
-- Why this works: RIGHT JOIN keeps every supplier; rewriting it as LEFT JOIN with the tables swapped is equivalent.
-- Common mistake: COUNT(*), which counts the NULL-extended row as 1.
SELECT s.supplier_id, s.supplier_name, COUNT(p.product_id) AS product_count
FROM products AS p
RIGHT JOIN suppliers AS s ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_id, s.supplier_name
ORDER BY s.supplier_id;

-- --------------------------------------------------------------------
-- I-041 | Tutorial 7 | Intermediate | Above-average prices
-- Q: List products priced above the average unit_price of all products: product_id, product_name, unit_price. Highest price first, ties by product_id.
-- Why this works: The inner query is computed once; WHERE compares each product to it.
-- Common mistake: Hard-coding the average, which becomes stale.
SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC, product_id;

-- --------------------------------------------------------------------
-- I-042 | Tutorial 7 | Intermediate | Customers with a returned order
-- Q: List customer_id, first_name and last_name of customers with at least one order whose status is 'Returned', using IN with a subquery. Order by customer_id, first 15 rows only.
-- Why this works: IN tests membership; duplicates in the list do not matter.
-- Common mistake: Using = with a subquery that returns many rows (error).
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders WHERE order_status = 'Returned')
ORDER BY customer_id
LIMIT 15;

-- --------------------------------------------------------------------
-- I-043 | Tutorial 7 | Intermediate | Never-ordered count with NOT EXISTS
-- Q: Using NOT EXISTS, return never_ordered_customers: the number of customers with no orders.
-- Why this works: NOT EXISTS is NULL-safe and usually the clearest anti-join.
-- Common mistake: NOT IN over a column that may contain NULL, which can return no rows.
SELECT COUNT(*) AS never_ordered_customers
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.customer_id);

-- --------------------------------------------------------------------
-- I-044 | Tutorial 7 | Intermediate | NOT IN done safely
-- Q: List product_id and product_name of products that never appear in order_items, using NOT IN. Make sure the subquery cannot return NULL. Order by product_id.
-- Why this works: If the subquery list contains a single NULL, NOT IN never evaluates to true for any row.
-- Common mistake: NOT IN on a nullable column without the IS NOT NULL guard.
SELECT product_id, product_name
FROM products
WHERE product_id NOT IN (SELECT product_id FROM order_items WHERE product_id IS NOT NULL)
ORDER BY product_id;

-- --------------------------------------------------------------------
-- I-045 | Tutorial 7 | Intermediate | Price versus category average
-- Q: For products in category_id 5 show product_id, product_name, unit_price and category_avg_price (average unit_price of that product's category, rounded to 2 decimals) using a correlated subquery. Order by product_id.
-- Why this works: The inner query re-evaluates per outer row.
-- Common mistake: Forgetting the correlation, so every row gets the global average.
SELECT p.product_id, p.product_name, p.unit_price,
       (SELECT ROUND(AVG(p2.unit_price), 2)
        FROM products AS p2
        WHERE p2.category_id = p.category_id) AS category_avg_price
FROM products AS p
WHERE p.category_id = 5
ORDER BY p.product_id;

-- --------------------------------------------------------------------
-- I-046 | Tutorial 7 | Intermediate | Average orders per buying customer
-- Q: Using a derived table, return the average number of orders per customer among customers who have at least one order, rounded to 2 decimals, as avg_orders_per_buyer.
-- Why this works: You cannot nest AVG(COUNT(*)) directly; a derived table does the two-step aggregation.
-- Common mistake: AVG(COUNT(*)) which is invalid.
SELECT ROUND(AVG(t.order_count), 2) AS avg_orders_per_buyer
FROM (SELECT customer_id, COUNT(*) AS order_count
      FROM orders
      GROUP BY customer_id) AS t;

-- --------------------------------------------------------------------
-- I-047 | Tutorial 7 | Intermediate | Large baskets
-- Q: List order_id and order_date for orders that have more than 5 line items in order_items, using IN with a grouped subquery. Order by order_id. Show the first 10 rows only.
-- Why this works: IN accepts the grouped subquery result.
-- Common mistake: Joining and filtering COUNT in WHERE.
SELECT order_id, order_date
FROM orders
WHERE order_id IN (SELECT order_id FROM order_items GROUP BY order_id HAVING COUNT(*) > 5)
ORDER BY order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- I-048 | Tutorial 7 | Intermediate | Above department average
-- Q: List employees earning more than the average salary of their own department: employee_id, first_name, department_id, salary. Use a correlated subquery. Order by department_id then employee_id.
-- Why this works: Each employee is compared against the average of their own department.
-- Common mistake: Comparing with the company-wide average.
SELECT e.employee_id, e.first_name, e.department_id, e.salary
FROM employees AS e
WHERE e.salary > (SELECT AVG(e2.salary) FROM employees AS e2 WHERE e2.department_id = e.department_id)
ORDER BY e.department_id, e.employee_id;

-- --------------------------------------------------------------------
-- I-049 | Tutorial 7 | Intermediate | Customers who had a failed payment
-- Q: Using EXISTS, list the first 10 customers (by customer_id) who have at least one order with a payment of status 'Failed': customer_id, first_name, last_name.
-- Why this works: EXISTS avoids row duplication that a join would create.
-- Common mistake: Joining customers to orders to payments and forgetting DISTINCT.
SELECT c.customer_id, c.first_name, c.last_name
FROM customers AS c
WHERE EXISTS (SELECT 1
              FROM orders AS o
              JOIN payments AS p ON p.order_id = o.order_id
              WHERE o.customer_id = c.customer_id
                AND p.payment_status = 'Failed')
ORDER BY c.customer_id
LIMIT 10;

-- --------------------------------------------------------------------
-- I-050 | Tutorial 7 | Intermediate | Priced above every Men's Wear item
-- Q: List product_id, product_name and unit_price of products priced higher than every product in the 'Men''s Wear' category (category_id 11), using > ALL. Order by unit_price DESC, product_id. First 10 rows.
-- Why this works: > ALL is equivalent to > (SELECT MAX(...)) when the list is not empty.
-- Common mistake: Using > ANY, which compares with the minimum.
SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price > ALL (SELECT unit_price FROM products WHERE category_id = 11)
ORDER BY unit_price DESC, product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- I-051 | Tutorial 8 | Intermediate | Average order value with a CTE
-- Q: Using a CTE, compute for Completed orders: order_count, avg_order_value (average of per-order net item revenue, excluding shipping) and max_order_value, all rounded to 2 decimals.
-- Why this works: The CTE gives one row per order so AVG works at order grain.
-- Common mistake: Averaging line revenue instead of order revenue.
WITH order_revenue AS (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id
)
SELECT COUNT(*) AS order_count,
       ROUND(AVG(revenue), 2) AS avg_order_value,
       ROUND(MAX(revenue), 2) AS max_order_value
FROM order_revenue;

-- --------------------------------------------------------------------
-- I-052 | Tutorial 8 | Intermediate | Months above the 2025 average
-- Q: Using chained CTEs, list the months of 2025 whose net revenue (Completed orders, excluding shipping) exceeds the average monthly revenue of 2025: month_start and revenue (2 decimals). Order by month_start.
-- Why this works: Later CTEs can reference earlier ones.
-- Common mistake: Computing the average over order rows instead of months.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2025-01-01'
      AND o.order_date <  '2026-01-01'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
),
avg_month AS (
    SELECT AVG(revenue) AS avg_revenue FROM monthly
)
SELECT m.month_start, ROUND(m.revenue, 2) AS revenue
FROM monthly AS m
CROSS JOIN avg_month AS a
WHERE m.revenue > a.avg_revenue
ORDER BY m.month_start;

-- --------------------------------------------------------------------
-- I-053 | Tutorial 8 | Intermediate | Calendar scaffold
-- Q: Use a recursive CTE to list the 12 first-of-month dates of 2025 as month_start.
-- Why this works: The anchor seeds the recursion; UNION ALL adds each next month; the WHERE clause stops it.
-- Common mistake: Omitting the stop condition, causing an infinite loop until cte_max_recursion_depth (default 1000) is hit.
WITH RECURSIVE months AS (
    SELECT DATE('2025-01-01') AS month_start
    UNION ALL
    SELECT DATE_ADD(month_start, INTERVAL 1 MONTH)
    FROM months
    WHERE month_start < '2025-12-01'
)
SELECT month_start FROM months ORDER BY month_start;

-- --------------------------------------------------------------------
-- I-054 | Tutorial 8 | Intermediate | Org chart levels
-- Q: Using a recursive CTE, list every employee with org_level (CEO = 1, direct reports = 2, and so on): employee_id, employee_name, manager_id, org_level. Order by org_level then employee_id. First 12 rows only.
-- Why this works: Each recursion adds the next layer down the reporting tree.
-- Common mistake: Hard-coding a fixed number of self joins that breaks if the tree gets deeper.
WITH RECURSIVE org AS (
    SELECT employee_id, CONCAT(first_name, ' ', last_name) AS employee_name, manager_id, 1 AS org_level
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, CONCAT(e.first_name, ' ', e.last_name), e.manager_id, o.org_level + 1
    FROM employees AS e
    JOIN org AS o ON e.manager_id = o.employee_id
)
SELECT employee_id, employee_name, manager_id, org_level
FROM org
ORDER BY org_level, employee_id
LIMIT 12;

-- --------------------------------------------------------------------
-- I-055 | Tutorial 9 | Intermediate | Create and fill a practice table
-- Q: Create a table practice_regions(region_id INT PRIMARY KEY, region_name VARCHAR(30) NOT NULL UNIQUE, is_priority BOOLEAN NOT NULL DEFAULT FALSE), insert Dhaka (priority), Khulna and Sylhet, then SELECT all rows ordered by region_id.
-- Why this works: Constraints reject duplicate names; omitted columns use defaults.
-- Common mistake: Forgetting the column list in INSERT, which breaks when the table changes.
CREATE TABLE practice_regions (
    region_id   INT PRIMARY KEY,
    region_name VARCHAR(30) NOT NULL UNIQUE,
    is_priority BOOLEAN NOT NULL DEFAULT FALSE
);
INSERT INTO practice_regions (region_id, region_name, is_priority) VALUES (1, 'Dhaka', TRUE);
INSERT INTO practice_regions (region_id, region_name) VALUES (2, 'Khulna'), (3, 'Sylhet');
SELECT region_id, region_name, is_priority FROM practice_regions ORDER BY region_id;
-- cleanup
DROP TABLE IF EXISTS practice_regions;

-- --------------------------------------------------------------------
-- I-056 | Tutorial 9 | Intermediate | Preview, then UPDATE
-- Q: Copy customers into practice_customers (CREATE TABLE ... AS SELECT customer_id, segment, loyalty_points). Preview the rows with segment 'Corporate', then UPDATE their loyalty_points by adding 100, and finally show the Corporate customer count and total points.
-- Why this works: Previewing with the identical WHERE shows exactly which rows will change.
-- Common mistake: Running UPDATE without WHERE, changing every row.
CREATE TABLE practice_customers AS
SELECT customer_id, segment, loyalty_points FROM customers;
SELECT COUNT(*) AS rows_to_change FROM practice_customers WHERE segment = 'Corporate';
UPDATE practice_customers SET loyalty_points = loyalty_points + 100 WHERE segment = 'Corporate';
SELECT COUNT(*) AS corporate_customers, SUM(loyalty_points) AS total_points
FROM practice_customers WHERE segment = 'Corporate';
-- cleanup
DROP TABLE IF EXISTS practice_customers;

-- --------------------------------------------------------------------
-- I-057 | Tutorial 9 | Intermediate | Preview, then DELETE
-- Q: Copy customers into practice_customers (customer_id, is_active, loyalty_points). Preview how many inactive customers have fewer than 50 points, delete exactly those rows, then return the remaining row count as remaining_rows.
-- Why this works: Deleting from a copy lets you rehearse destructive statements safely.
-- Common mistake: Using TRUNCATE or DELETE with no WHERE on the real table.
CREATE TABLE practice_customers AS
SELECT customer_id, is_active, loyalty_points FROM customers;
SELECT COUNT(*) AS rows_to_delete FROM practice_customers WHERE is_active = 0 AND loyalty_points < 50;
DELETE FROM practice_customers WHERE is_active = 0 AND loyalty_points < 50;
SELECT COUNT(*) AS remaining_rows FROM practice_customers;
-- cleanup
DROP TABLE IF EXISTS practice_customers;

-- --------------------------------------------------------------------
-- I-058 | Tutorial 9 | Intermediate | INSERT ... SELECT summary table
-- Q: Create practice_monthly_orders(month_start DATE, order_count INT), fill it with INSERT ... SELECT from orders for 2025 (one row per month), then return its rows ordered by month_start.
-- Why this works: INSERT ... SELECT materialises a query result into a table.
-- Common mistake: Selecting columns in a different order than the INSERT column list.
CREATE TABLE practice_monthly_orders (month_start DATE, order_count INT);
INSERT INTO practice_monthly_orders (month_start, order_count)
SELECT DATE_FORMAT(order_date, '%Y-%m-01'), COUNT(*)
FROM orders
WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01'
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01');
SELECT month_start, order_count FROM practice_monthly_orders ORDER BY month_start;
-- cleanup
DROP TABLE IF EXISTS practice_monthly_orders;

-- --------------------------------------------------------------------
-- I-059 | Tutorial 9 | Intermediate | Upsert pattern
-- Q: Create practice_stock(product_id INT PRIMARY KEY, qty INT NOT NULL). Insert (1, 10) and (2, 5). Then run INSERT ... ON DUPLICATE KEY UPDATE for (1, 7) adding to the existing qty, and for (3, 4). Return all rows ordered by product_id.
-- Why this works: If the key exists the row updates; otherwise it inserts.
-- Common mistake: REPLACE INTO, which deletes then re-inserts and can trigger cascades.
CREATE TABLE practice_stock (product_id INT PRIMARY KEY, qty INT NOT NULL);
INSERT INTO practice_stock (product_id, qty) VALUES (1, 10), (2, 5);
INSERT INTO practice_stock (product_id, qty) VALUES (1, 7), (3, 4) AS new_row
ON DUPLICATE KEY UPDATE qty = practice_stock.qty + new_row.qty;
SELECT product_id, qty FROM practice_stock ORDER BY product_id;
-- cleanup
DROP TABLE IF EXISTS practice_stock;

-- --------------------------------------------------------------------
-- I-060 | Tutorial 9 | Intermediate | Transactions as a safety net
-- Q: Copy products (product_id, unit_price) into practice_products. Start a transaction, raise every price by 10 percent, show the changed total as total_inside_transaction, ROLLBACK, then show the total again as total_after_rollback. Return both totals in the final result using two SELECTs (the last SELECT must show total_after_rollback).
-- Why this works: ROLLBACK undoes the UPDATE; the final total equals the original total.
-- Common mistake: Expecting ROLLBACK to undo a DROP TABLE or TRUNCATE (DDL auto-commits).
CREATE TABLE practice_products AS SELECT product_id, unit_price FROM products;
START TRANSACTION;
UPDATE practice_products SET unit_price = unit_price * 1.10;
SELECT ROUND(SUM(unit_price), 2) AS total_inside_transaction FROM practice_products;
ROLLBACK;
SELECT ROUND(SUM(unit_price), 2) AS total_after_rollback FROM practice_products;
-- cleanup
DROP TABLE IF EXISTS practice_products;

-- --------------------------------------------------------------------
-- A-001 | Tutorial 6 | Advanced | Region coverage check
-- Q: MySQL has no FULL OUTER JOIN. Emulate one between the distinct customer regions and the warehouse regions: show customer_region and warehouse_region, with NULL where a side has no match. Order by customer_region then warehouse_region.
-- Why this works: Rows that match appear in both halves; UNION de-duplicates them. Unmatched rows on either side survive with NULLs. Regions without a warehouse show NULL on the right.
-- Common mistake: Using UNION ALL, which duplicates matched rows.
SELECT c.region AS customer_region, w.region AS warehouse_region
FROM (SELECT DISTINCT region FROM customers) AS c
LEFT JOIN warehouses AS w ON w.region = c.region
UNION
SELECT c.region, w.region
FROM (SELECT DISTINCT region FROM customers) AS c
RIGHT JOIN warehouses AS w ON w.region = c.region
ORDER BY customer_region, warehouse_region;

-- --------------------------------------------------------------------
-- A-002 | Tutorial 6 | Advanced | Bought together
-- Q: For Completed orders, find the 10 most frequent product pairs bought in the same order. Show product_a, product_b (product_id values, product_a < product_b) and orders_together. Most frequent first, ties by product_a then product_b.
-- Why this works: The < condition counts each pair once and removes a product paired with itself.
-- Common mistake: Using <> which counts every pair twice (A,B and B,A).
SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together
FROM order_items AS a
JOIN order_items AS b ON b.order_id = a.order_id AND a.product_id < b.product_id
JOIN orders AS o ON o.order_id = a.order_id
WHERE o.order_status = 'Completed'
GROUP BY a.product_id, b.product_id
ORDER BY orders_together DESC, product_a, product_b
LIMIT 10;

-- --------------------------------------------------------------------
-- A-003 | Tutorial 6 | Advanced | Two one-to-many joins without fan-out
-- Q: For Completed orders in January 2025 show order_id, item_revenue (sum of line revenue) and paid_amount (sum of 'Paid' payments) correctly. Do not let order_items and payments multiply each other. Order by order_id, first 10 rows.
-- Why this works: Joining both child tables directly makes each payment repeat once per item (and vice versa), inflating both sums.
-- Common mistake: Joining orders, order_items and payments together and then using SUM.
SELECT o.order_id,
       ROUND(i.item_revenue, 2) AS item_revenue,
       COALESCE(p.paid_amount, 0) AS paid_amount
FROM orders AS o
JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount_pct / 100)) AS item_revenue
      FROM order_items GROUP BY order_id) AS i ON i.order_id = o.order_id
LEFT JOIN (SELECT order_id, SUM(amount) AS paid_amount
           FROM payments WHERE payment_status = 'Paid' GROUP BY order_id) AS p ON p.order_id = o.order_id
WHERE o.order_status = 'Completed'
  AND o.order_date >= '2025-01-01'
  AND o.order_date <  '2025-02-01'
ORDER BY o.order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- A-004 | Tutorial 6 | Advanced | Return rate by product
-- Q: Among Completed and Returned orders, show for the 10 products with the most units sold: product_name, units_sold, units_returned and return_rate_pct (units_returned / units_sold * 100, 1 decimal). Order by units_sold DESC, product_id.
-- Why this works: The denominator is units sold in shipped orders; stating this denominator is part of the metric definition.
-- Common mistake: Dividing by the number of return rows instead of units sold.
SELECT p.product_name,
       SUM(oi.quantity) AS units_sold,
       COALESCE(SUM(r.quantity_returned), 0) AS units_returned,
       ROUND(COALESCE(SUM(r.quantity_returned), 0) / SUM(oi.quantity) * 100, 1) AS return_rate_pct
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN products AS p ON p.product_id = oi.product_id
LEFT JOIN returns AS r ON r.order_item_id = oi.order_item_id
WHERE o.order_status IN ('Completed', 'Returned')
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC, p.product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- A-005 | Tutorial 7 | Advanced | Latest order per customer
-- Q: For customers 1 to 15 who have orders, show customer_id, order_id and order_date of their most recent order using a correlated subquery. Order by customer_id.
-- Why this works: Works when order_date is unique per customer; ties would return several rows.
-- Common mistake: Using MAX in a plain GROUP BY query and also selecting order_id (order_id would be arbitrary).
SELECT o.customer_id, o.order_id, o.order_date
FROM orders AS o
WHERE o.customer_id BETWEEN 1 AND 15
  AND o.order_date = (SELECT MAX(o2.order_date) FROM orders AS o2 WHERE o2.customer_id = o.customer_id)
ORDER BY o.customer_id;

-- --------------------------------------------------------------------
-- A-006 | Tutorial 7 | Advanced | Second-highest salary
-- Q: In each department find the employee(s) with the second-highest DISTINCT salary: department_id, employee_id, salary. Use a correlated subquery counting higher distinct salaries. Order by department_id, employee_id.
-- Why this works: COUNT(DISTINCT higher salary) = 1 identifies rank 2 without window functions.
-- Common mistake: Using LIMIT 1,1 globally rather than per department.
SELECT e.department_id, e.employee_id, e.salary
FROM employees AS e
WHERE (SELECT COUNT(DISTINCT e2.salary)
       FROM employees AS e2
       WHERE e2.department_id = e.department_id AND e2.salary > e.salary) = 1
ORDER BY e.department_id, e.employee_id;

-- --------------------------------------------------------------------
-- A-007 | Tutorial 7 | Advanced | Above-average spenders
-- Q: Customer net spend = line revenue of their Completed orders. List the 10 highest-spending customers whose spend exceeds the average spend of buying customers: customer_id, spend (2 decimals), ordered by spend DESC.
-- Why this works: A subquery in HAVING compares each group with a statistic over all groups.
-- Common mistake: Comparing with the average line value instead of the average customer total.
SELECT o.customer_id,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS spend
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.customer_id
HAVING SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) >
       (SELECT AVG(t.spend)
        FROM (SELECT SUM(oi2.quantity * oi2.unit_price * (1 - oi2.discount_pct / 100)) AS spend
              FROM orders AS o2
              JOIN order_items AS oi2 ON oi2.order_id = o2.order_id
              WHERE o2.order_status = 'Completed'
              GROUP BY o2.customer_id) AS t)
ORDER BY spend DESC
LIMIT 10;

-- --------------------------------------------------------------------
-- A-008 | Tutorial 7 | Advanced | Warehouse share of stock
-- Q: For each warehouse show warehouse_id, units_on_hand and share_pct of company-wide units on hand (1 decimal) using a scalar subquery for the denominator. Order by warehouse_id.
-- Why this works: Shares add to 100 (subject to rounding) because the denominator is constant.
-- Common mistake: Dividing by the group's own total, giving 100 percent for every row.
SELECT warehouse_id,
       SUM(quantity_on_hand) AS units_on_hand,
       ROUND(100 * SUM(quantity_on_hand) / (SELECT SUM(quantity_on_hand) FROM inventory), 1) AS share_pct
FROM inventory
GROUP BY warehouse_id
ORDER BY warehouse_id;

-- --------------------------------------------------------------------
-- A-009 | Tutorial 7 | Advanced | Churned between 2024 and 2025
-- Q: Return churned_customers: the number of customers who placed at least one non-cancelled order in 2024 but none in 2025. Use EXISTS and NOT EXISTS.
-- Why this works: Each condition is an independent correlated check on the same customer.
-- Common mistake: Comparing counts of orders per year, which mislabels customers with fewer orders as churned.
SELECT COUNT(*) AS churned_customers
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.customer_id AND o.order_status <> 'Cancelled'
                AND o.order_date >= '2024-01-01' AND o.order_date < '2025-01-01')
  AND NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.customer_id AND o.order_status <> 'Cancelled'
                    AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01');

-- --------------------------------------------------------------------
-- A-010 | Tutorial 7 | Advanced | Most expensive product per leaf category
-- Q: For each leaf category (parent_category_id IS NOT NULL) show category_id, product_name and unit_price of its most expensive product, using a correlated subquery. Order by category_id.
-- Why this works: Equality with a correlated MAX returns the top row per group (several rows if prices tie).
-- Common mistake: Selecting product_name with MAX in a GROUP BY query.
SELECT p.category_id, p.product_name, p.unit_price
FROM products AS p
WHERE p.category_id IN (SELECT category_id FROM categories WHERE parent_category_id IS NOT NULL)
  AND p.unit_price = (SELECT MAX(p2.unit_price) FROM products AS p2 WHERE p2.category_id = p.category_id)
ORDER BY p.category_id;

-- --------------------------------------------------------------------
-- A-011 | Tutorial 8 | Advanced | Order status funnel
-- Q: Using CTEs, show each order_status with order_count and pct_of_orders (1 decimal) of all orders. Largest first.
-- Why this works: Separating the total into its own CTE makes the percentage logic readable.
-- Common mistake: Hard-coding 3000 as the denominator.
WITH status_counts AS (
    SELECT order_status, COUNT(*) AS order_count FROM orders GROUP BY order_status
),
total AS (
    SELECT SUM(order_count) AS all_orders FROM status_counts
)
SELECT s.order_status, s.order_count, ROUND(100 * s.order_count / t.all_orders, 1) AS pct_of_orders
FROM status_counts AS s
CROSS JOIN total AS t
ORDER BY s.order_count DESC;

-- --------------------------------------------------------------------
-- A-012 | Tutorial 8 | Advanced | Daily orders with zero days
-- Q: Using a recursive CTE date series, show every day of December 2025 with order_count (0 for days without orders). Order by day. First 10 rows only.
-- Why this works: A plain GROUP BY on orders cannot show days with no orders; the date scaffold can.
-- Common mistake: Grouping orders alone and missing zero-order days.
WITH RECURSIVE days AS (
    SELECT DATE('2025-12-01') AS day
    UNION ALL
    SELECT DATE_ADD(day, INTERVAL 1 DAY) FROM days WHERE day < '2025-12-31'
)
SELECT d.day, COUNT(o.order_id) AS order_count
FROM days AS d
LEFT JOIN orders AS o ON o.order_date >= d.day AND o.order_date < DATE_ADD(d.day, INTERVAL 1 DAY)
GROUP BY d.day
ORDER BY d.day
LIMIT 10;

-- --------------------------------------------------------------------
-- A-013 | Tutorial 8 | Advanced | Reporting path
-- Q: Using a recursive CTE show the reporting path for every employee as path (employee_ids joined by ' > ' from the CEO down) and depth (CEO = 1). Order by path. First 12 rows only.
-- Why this works: The path is built top-down one level per recursion.
-- Common mistake: Omitting a column data type length so the accumulated string is truncated (use a long enough path).
WITH RECURSIVE tree AS (
    SELECT employee_id, 1 AS depth, CAST(employee_id AS CHAR(200)) AS path
    FROM employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, t.depth + 1, CONCAT(t.path, ' > ', e.employee_id)
    FROM employees AS e JOIN tree AS t ON e.manager_id = t.employee_id
)
SELECT employee_id, depth, path FROM tree ORDER BY path LIMIT 12;

-- --------------------------------------------------------------------
-- A-014 | Tutorial 8 | Advanced | Span of control
-- Q: Using a recursive CTE, count how many people report to each manager directly or indirectly. Show the 5 managers with the largest total: manager_id, total_reports. Ties by manager_id.
-- Why this works: The recursion carries the original manager forward while walking down.
-- Common mistake: Counting only direct reports with a simple GROUP BY.
WITH RECURSIVE reach AS (
    SELECT manager_id AS root_id, employee_id FROM employees WHERE manager_id IS NOT NULL
    UNION ALL
    SELECT r.root_id, e.employee_id
    FROM reach AS r JOIN employees AS e ON e.manager_id = r.employee_id
)
SELECT root_id AS manager_id, COUNT(*) AS total_reports
FROM reach
GROUP BY root_id
ORDER BY total_reports DESC, manager_id
LIMIT 5;

-- --------------------------------------------------------------------
-- A-015 | Tutorial 8 | Advanced | Category breadcrumbs
-- Q: Using a recursive CTE, show category_id and breadcrumb (e.g. 'Electronics > Mobile Phones') for every category. Order by breadcrumb.
-- Why this works: Each recursion level adds one more name to the breadcrumb.
-- Common mistake: Self joining twice, which only handles two levels.
WITH RECURSIVE tree AS (
    SELECT category_id, CAST(category_name AS CHAR(200)) AS breadcrumb
    FROM categories WHERE parent_category_id IS NULL
    UNION ALL
    SELECT c.category_id, CONCAT(t.breadcrumb, ' > ', c.category_name)
    FROM categories AS c JOIN tree AS t ON c.parent_category_id = t.category_id
)
SELECT category_id, breadcrumb FROM tree ORDER BY breadcrumb;

-- --------------------------------------------------------------------
-- A-016 | Tutorial 8 | Advanced | 2024 acquisition cohorts
-- Q: A customer's cohort month is the month of their first non-cancelled order. Using CTEs, show for cohort months in 2024: cohort_month (first day of month) and customers. Order by cohort_month.
-- Why this works: Grouping customers by first-order month builds the cohort table used in retention analysis.
-- Common mistake: Using signup_date instead of first order date when the definition says first order.
WITH first_orders AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
)
SELECT DATE_FORMAT(first_order_date, '%Y-%m-01') AS cohort_month, COUNT(*) AS customers
FROM first_orders
WHERE first_order_date >= '2024-01-01' AND first_order_date < '2025-01-01'
GROUP BY DATE_FORMAT(first_order_date, '%Y-%m-01')
ORDER BY cohort_month;

-- --------------------------------------------------------------------
-- A-017 | Tutorial 8 | Advanced | Year-over-year revenue growth
-- Q: Net revenue (Completed orders, line revenue excl. shipping) per year, with prior-year revenue and growth_pct (1 decimal). Show years 2023 to 2025 using CTEs. Columns: order_year, revenue, prior_revenue, growth_pct.
-- Why this works: Self-joining a CTE is a common pre-window-function way to compute period-over-period change.
-- Common mistake: Dividing by the current year instead of the prior year.
WITH yearly AS (
    SELECT YEAR(o.order_date) AS order_year,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY YEAR(o.order_date)
)
SELECT cur.order_year,
       ROUND(cur.revenue, 2) AS revenue,
       ROUND(prev.revenue, 2) AS prior_revenue,
       ROUND((cur.revenue - prev.revenue) / prev.revenue * 100, 1) AS growth_pct
FROM yearly AS cur
JOIN yearly AS prev ON prev.order_year = cur.order_year - 1
WHERE cur.order_year BETWEEN 2023 AND 2025
ORDER BY cur.order_year;

-- --------------------------------------------------------------------
-- A-018 | Tutorial 8 | Advanced | Top customers and their share
-- Q: Using CTEs, show the 5 highest-spending customers (Completed orders, line revenue): customer_id, spend (2 decimals) and share_of_total_pct (1 decimal) of all customers' spend.
-- Why this works: One CTE avoids repeating the expensive aggregation.
-- Common mistake: Using the top-5 total as the denominator.
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS spend
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
)
SELECT customer_id, ROUND(spend, 2) AS spend,
       ROUND(100 * spend / (SELECT SUM(spend) FROM spend), 1) AS share_of_total_pct
FROM spend
ORDER BY spend DESC
LIMIT 5;

-- --------------------------------------------------------------------
-- A-019 | Tutorial 9 | Advanced | UPDATE with a join
-- Q: Copy products (product_id, category_id, unit_price) to practice_products. Raise unit_price by 5 percent (rounded to 2 decimals) for products in the category named 'Footwear' using UPDATE ... JOIN. Return footwear_total_after, the SUM of unit_price in Footwear after the update.
-- Why this works: A join identifies the target rows by category name without hard-coding ids.
-- Common mistake: Forgetting the WHERE, which raises prices for every category.
CREATE TABLE practice_products AS SELECT product_id, category_id, unit_price FROM products;
UPDATE practice_products AS pp
JOIN categories AS c ON c.category_id = pp.category_id
SET pp.unit_price = ROUND(pp.unit_price * 1.05, 2)
WHERE c.category_name = 'Footwear';
SELECT ROUND(SUM(pp.unit_price), 2) AS footwear_total_after
FROM practice_products AS pp
JOIN categories AS c ON c.category_id = pp.category_id
WHERE c.category_name = 'Footwear';
-- cleanup
DROP TABLE IF EXISTS practice_products;

-- --------------------------------------------------------------------
-- A-020 | Tutorial 9 | Advanced | DELETE with a join
-- Q: Copy order_items to practice_order_items. Delete the lines belonging to Cancelled orders using DELETE ... JOIN, then return remaining_lines.
-- Why this works: 8,439 lines minus the lines of 326 cancelled orders.
-- Common mistake: Using TRUNCATE (removes all rows, cannot be rolled back).
CREATE TABLE practice_order_items AS SELECT * FROM order_items;
DELETE poi
FROM practice_order_items AS poi
JOIN orders AS o ON o.order_id = poi.order_id
WHERE o.order_status = 'Cancelled';
SELECT COUNT(*) AS remaining_lines FROM practice_order_items;
-- cleanup
DROP TABLE IF EXISTS practice_order_items;

-- --------------------------------------------------------------------
-- A-021 | Tutorial 9 | Advanced | Add a column and backfill it
-- Q: Copy customers (customer_id, loyalty_points) to practice_customers. ALTER it to add loyalty_tier VARCHAR(10), fill it with 'Gold' (>= 1000 points), 'Silver' (>= 300), else 'Bronze', and return tier and customers per tier ordered by tier.
-- Why this works: Schema change followed by a data backfill is a standard migration.
-- Common mistake: Running the backfill UPDATE before the column exists.
CREATE TABLE practice_customers AS SELECT customer_id, loyalty_points FROM customers;
ALTER TABLE practice_customers ADD COLUMN loyalty_tier VARCHAR(10) NULL;
UPDATE practice_customers
SET loyalty_tier = CASE WHEN loyalty_points >= 1000 THEN 'Gold'
                        WHEN loyalty_points >= 300  THEN 'Silver'
                        ELSE 'Bronze' END;
SELECT loyalty_tier, COUNT(*) AS customers FROM practice_customers GROUP BY loyalty_tier ORDER BY loyalty_tier;
-- cleanup
DROP TABLE IF EXISTS practice_customers;

-- --------------------------------------------------------------------
-- A-022 | Tutorial 9 | Advanced | DELETE versus TRUNCATE and AUTO_INCREMENT
-- Q: Create practice_log_a and practice_log_b (id INT AUTO_INCREMENT PRIMARY KEY, msg VARCHAR(20)). Insert 3 rows into each. Empty A with DELETE and B with TRUNCATE, insert one more row into each, then return id_after_delete and id_after_truncate (the MAX id in each table).
-- Why this works: DELETE keeps the AUTO_INCREMENT counter (next id is 4); TRUNCATE recreates the table and restarts at 1.
-- Common mistake: Assuming DELETE FROM t resets ids, or that TRUNCATE can be rolled back.
CREATE TABLE practice_log_a (id INT AUTO_INCREMENT PRIMARY KEY, msg VARCHAR(20));
CREATE TABLE practice_log_b (id INT AUTO_INCREMENT PRIMARY KEY, msg VARCHAR(20));
INSERT INTO practice_log_a (msg) VALUES ('a'), ('b'), ('c');
INSERT INTO practice_log_b (msg) VALUES ('a'), ('b'), ('c');
DELETE FROM practice_log_a;
TRUNCATE TABLE practice_log_b;
INSERT INTO practice_log_a (msg) VALUES ('new');
INSERT INTO practice_log_b (msg) VALUES ('new');
SELECT (SELECT MAX(id) FROM practice_log_a) AS id_after_delete,
       (SELECT MAX(id) FROM practice_log_b) AS id_after_truncate;
-- cleanup
DROP TABLE IF EXISTS practice_log_a;
DROP TABLE IF EXISTS practice_log_b;

-- --------------------------------------------------------------------
-- A-023 | Tutorial 10 | Advanced | Designing constraints
-- Q: Create practice_reviews with: review_id INT AUTO_INCREMENT primary key; customer_id and product_id foreign keys to customers and products; rating TINYINT NOT NULL with a CHECK between 1 and 5; review_text VARCHAR(500) NULL; one review per customer per product (UNIQUE). Name every constraint (pk is PRIMARY). Then list constraint_name and constraint_type from information_schema.table_constraints for the table, ordered by constraint_name.
-- Why this works: Named constraints give readable error messages and easier ALTERs.
-- Common mistake: Leaving constraints unnamed, giving auto-generated names like practice_reviews_chk_1.
CREATE TABLE practice_reviews (
    review_id   INT AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    rating      TINYINT NOT NULL,
    review_text VARCHAR(500) NULL,
    PRIMARY KEY (review_id),
    CONSTRAINT uq_practice_reviews UNIQUE (customer_id, product_id),
    CONSTRAINT fk_practice_reviews_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_practice_reviews_product  FOREIGN KEY (product_id)  REFERENCES products (product_id),
    CONSTRAINT chk_practice_reviews_rating  CHECK (rating BETWEEN 1 AND 5)
);
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'ador_retail' AND table_name = 'practice_reviews'
ORDER BY constraint_name;
-- cleanup
DROP TABLE IF EXISTS practice_reviews;

-- --------------------------------------------------------------------
-- A-024 | Tutorial 10 | Advanced | Cascading rules audit
-- Q: List every foreign key in ador_retail whose delete rule is CASCADE: constraint_name, table_name, referenced_table_name, delete_rule. Order by constraint_name.
-- Why this works: Only deleting an order or a customer cascades to dependants (items, addresses); everything else is RESTRICT-like, protecting financial history.
-- Common mistake: Putting ON DELETE CASCADE on payments or returns and silently erasing financial records.
SELECT constraint_name, table_name, referenced_table_name, delete_rule
FROM information_schema.referential_constraints
WHERE constraint_schema = 'ador_retail' AND delete_rule = 'CASCADE'
ORDER BY constraint_name;

-- --------------------------------------------------------------------
-- A-025 | Tutorial 10 | Advanced | CHECK constraint behaviour with IGNORE
-- Q: Create practice_prices(product_id INT PRIMARY KEY, price DECIMAL(10,2) NOT NULL, CONSTRAINT chk_practice_price CHECK (price > 0)). Run INSERT IGNORE for (1, 100.00), (2, -5.00), (3, 250.00) and return the rows that were stored, ordered by product_id.
-- Why this works: Only rows 1 and 3 are stored; production code should usually fail loudly instead of ignoring.
-- Common mistake: Relying on IGNORE everywhere and hiding data-quality problems.
CREATE TABLE practice_prices (
    product_id INT PRIMARY KEY,
    price DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_practice_price CHECK (price > 0)
);
INSERT IGNORE INTO practice_prices (product_id, price) VALUES (1, 100.00), (2, -5.00), (3, 250.00);
SELECT product_id, price FROM practice_prices ORDER BY product_id;
-- cleanup
DROP TABLE IF EXISTS practice_prices;

-- --------------------------------------------------------------------
-- A-026 | Tutorial 10 | Advanced | Rows that break a missing rule
-- Q: The shipments table has no constraint forcing delivered_date >= shipped_date. List the shipments that violate that rule: shipment_id, order_id, shipped_date, delivered_date. Order by shipment_id.
-- Why this works: Existing bad rows would block a new CHECK; find and fix them first.
-- Common mistake: Adding the CHECK first and being surprised that the ALTER fails.
SELECT shipment_id, order_id, shipped_date, delivered_date
FROM shipments
WHERE delivered_date IS NOT NULL AND delivered_date < shipped_date
ORDER BY shipment_id;

-- --------------------------------------------------------------------
-- A-027 | Tutorial 10 | Advanced | Would a UNIQUE key hold?
-- Q: Before adding UNIQUE (first_name, last_name, phone) to customers, find the combinations that already appear more than once (ignore NULL phones): first_name, last_name, phone, copies. Order by last_name, first_name, phone.
-- Why this works: These duplicates must be cleaned before the key can be created. Customers whose phone is stored in a different format will not be caught.
-- Common mistake: Grouping rows with NULL phones, which treats all NULLs as equal and invents false duplicates.
SELECT first_name, last_name, phone, COUNT(*) AS copies
FROM customers
WHERE phone IS NOT NULL
GROUP BY first_name, last_name, phone
HAVING COUNT(*) > 1
ORDER BY last_name, first_name, phone;

-- --------------------------------------------------------------------
-- A-028 | Tutorial 10 | Advanced | Adding a CHECK to an existing table
-- Q: Copy customers (customer_id, loyalty_points) to practice_customers, then ALTER TABLE to add CONSTRAINT chk_practice_points CHECK (loyalty_points >= 0). Return constraint_name and check_clause for it from information_schema.check_constraints.
-- Why this works: ADD CONSTRAINT validates existing rows; it fails if any row already violates it.
-- Common mistake: Assuming CHECK is ignored by MySQL (it was before 8.0.16).
CREATE TABLE practice_customers AS SELECT customer_id, loyalty_points FROM customers;
ALTER TABLE practice_customers ADD CONSTRAINT chk_practice_points CHECK (loyalty_points >= 0);
SELECT constraint_name, check_clause
FROM information_schema.check_constraints
WHERE constraint_schema = 'ador_retail' AND constraint_name = 'chk_practice_points';
-- cleanup
DROP TABLE IF EXISTS practice_customers;

-- --------------------------------------------------------------------
-- A-029 | Tutorial 11 | Advanced | Order sequence per customer
-- Q: For customer_id 38 number the orders chronologically (ties by order_id): order_id, order_date, order_seq. Show the first 10.
-- Why this works: The window restarts numbering for each customer.
-- Common mistake: Using a user variable counter, which is order-dependent and deprecated.
SELECT order_id, order_date,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS order_seq
FROM orders
WHERE customer_id = 38
ORDER BY order_seq
LIMIT 10;

-- --------------------------------------------------------------------
-- A-030 | Tutorial 11 | Advanced | ROW_NUMBER, RANK and DENSE_RANK
-- Q: For the lines of order_id 4, rank the items by quantity (highest first; tie-break ROW_NUMBER by order_item_id). Show order_item_id, quantity, row_num, rnk, dense_rnk. Order by row_num.
-- Why this works: ROW_NUMBER never ties; RANK leaves gaps after ties; DENSE_RANK has no gaps.
-- Common mistake: Using ROW_NUMBER when ties should share a position.
SELECT order_item_id, quantity,
       ROW_NUMBER() OVER (ORDER BY quantity DESC, order_item_id) AS row_num,
       RANK()       OVER (ORDER BY quantity DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY quantity DESC) AS dense_rnk
FROM order_items
WHERE order_id = 4
ORDER BY row_num;

-- --------------------------------------------------------------------
-- A-031 | Tutorial 11 | Advanced | Top 3 products per category
-- Q: For Completed orders show the top 3 products by units sold within each leaf category: category_name, product_name, units_sold, rank_in_category. Break ties by product_id. Order by category_name, rank_in_category.
-- Why this works: Window functions cannot be filtered in WHERE of the same query; wrap them in a CTE.
-- Common mistake: Using LIMIT 3, which limits the whole result, not each group.
WITH product_units AS (
    SELECT p.product_id, p.product_name, p.category_id, SUM(oi.quantity) AS units_sold
    FROM order_items AS oi
    JOIN orders AS o ON o.order_id = oi.order_id
    JOIN products AS p ON p.product_id = oi.product_id
    WHERE o.order_status = 'Completed'
    GROUP BY p.product_id, p.product_name, p.category_id
),
ranked AS (
    SELECT pu.*, ROW_NUMBER() OVER (PARTITION BY pu.category_id ORDER BY pu.units_sold DESC, pu.product_id) AS rank_in_category
    FROM product_units AS pu
)
SELECT c.category_name, r.product_name, r.units_sold, r.rank_in_category
FROM ranked AS r
JOIN categories AS c ON c.category_id = r.category_id
WHERE r.rank_in_category <= 3
ORDER BY c.category_name, r.rank_in_category;

-- --------------------------------------------------------------------
-- A-032 | Tutorial 11 | Advanced | Month-over-month change
-- Q: For 2025 show month_start, revenue, prev_month_revenue (LAG) and mom_change_pct (1 decimal) for Completed-order net revenue (line revenue, excl. shipping). January has no prior month in the window, so its change is NULL. Order by month_start.
-- Why this works: LAG reads the previous row in the window order.
-- Common mistake: Forgetting that a filtered WHERE hides earlier months, so January shows NULL even though December 2024 exists.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT month_start,
       ROUND(revenue, 2) AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month_start), 2) AS prev_month_revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month_start)) / LAG(revenue) OVER (ORDER BY month_start) * 100, 1) AS mom_change_pct
FROM monthly
ORDER BY month_start;

-- --------------------------------------------------------------------
-- A-033 | Tutorial 11 | Advanced | Days to next order
-- Q: For customer_id 38 show order_id, order_date, next_order_date (LEAD) and days_to_next_order (DATEDIFF). The last order has NULLs. First 10 rows ordered by order_date, order_id.
-- Why this works: LEAD peeks at the next row; it returns NULL at the end of the partition.
-- Common mistake: Self-joining orders to find the next date, which is slower and harder to read.
SELECT order_id, order_date,
       LEAD(order_date) OVER (ORDER BY order_date, order_id) AS next_order_date,
       DATEDIFF(LEAD(order_date) OVER (ORDER BY order_date, order_id), order_date) AS days_to_next_order
FROM orders
WHERE customer_id = 38
ORDER BY order_date, order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- A-034 | Tutorial 11 | Advanced | Cumulative revenue
-- Q: For 2025 show month_start, revenue and cumulative_revenue (running total from January) for Completed-order net revenue, both rounded to 2 decimals. Use an explicit ROWS frame. Order by month_start.
-- Why this works: An explicit ROWS frame avoids the default RANGE frame that treats ties as peers.
-- Common mistake: Relying on the default frame when the ORDER BY column has duplicates.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT month_start,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month_start ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_revenue
FROM monthly
ORDER BY month_start;

-- --------------------------------------------------------------------
-- A-035 | Tutorial 11 | Advanced | Three-month moving average
-- Q: For all months of 2024 and 2025 show month_start, revenue and moving_avg_3m (average of the current and previous two months of Completed net revenue; early months use the months available). Round to 2 decimals. Show the first 12 months.
-- Why this works: The first two rows average fewer than three months; document that choice.
-- Common mistake: Treating a partially filled first window as if it were a full three-month average.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2024-01-01' AND o.order_date < '2026-01-01'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT month_start,
       ROUND(revenue, 2) AS revenue,
       ROUND(AVG(revenue) OVER (ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3m
FROM monthly
ORDER BY month_start
LIMIT 12;

-- --------------------------------------------------------------------
-- A-036 | Tutorial 11 | Advanced | Category share of revenue
-- Q: For Completed orders show each leaf category with net_revenue (2 decimals) and pct_of_total (1 decimal) using SUM() OVER () for the total. Highest share first.
-- Why this works: An empty OVER () means the whole result set is one window.
-- Common mistake: Calculating the total in a separate query and hard-coding it.
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue,
       ROUND(100 * SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100))
             / SUM(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100))) OVER (), 1) AS pct_of_total
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN categories AS c ON c.category_id = p.category_id
WHERE o.order_status = 'Completed'
GROUP BY c.category_id, c.category_name
ORDER BY pct_of_total DESC, c.category_name;

-- --------------------------------------------------------------------
-- A-037 | Tutorial 11 | Advanced | Spend quartiles
-- Q: Split customers with Completed orders into 4 equal-sized spend groups using NTILE(4) (1 = lowest spend). Show quartile, customers, min_spend, max_spend and total_spend (2 decimals) ordered by quartile.
-- Why this works: NTILE divides rows as evenly as possible; bucket boundaries depend on tie handling.
-- Common mistake: Using fixed thresholds that do not adapt to the distribution.
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS spend
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
),
bucketed AS (
    SELECT customer_id, spend, NTILE(4) OVER (ORDER BY spend, customer_id) AS quartile FROM spend
)
SELECT quartile, COUNT(*) AS customers,
       ROUND(MIN(spend), 2) AS min_spend, ROUND(MAX(spend), 2) AS max_spend, ROUND(SUM(spend), 2) AS total_spend
FROM bucketed
GROUP BY quartile
ORDER BY quartile;

-- --------------------------------------------------------------------
-- A-038 | Tutorial 11 | Advanced | Days since first order
-- Q: For customer_id 38 show order_id, order_date, first_order_date (FIRST_VALUE over the customer's orders) and days_since_first. First 8 rows by order_date, order_id.
-- Why this works: FIRST_VALUE always looks at the first row of the frame, which is stable with the default frame.
-- Common mistake: Using LAST_VALUE with the default frame, which returns the current row.
SELECT order_id, order_date,
       FIRST_VALUE(order_date) OVER (ORDER BY order_date, order_id) AS first_order_date,
       DATEDIFF(order_date, FIRST_VALUE(order_date) OVER (ORDER BY order_date, order_id)) AS days_since_first
FROM orders
WHERE customer_id = 38
ORDER BY order_date, order_id
LIMIT 8;

-- --------------------------------------------------------------------
-- A-039 | Tutorial 11 | Advanced | Window versus GROUP BY
-- Q: For customer_id 77's Completed orders show order_id, order_revenue (2 decimals), customer_total (sum over that customer's Completed orders) and pct_of_customer_total (1 decimal), keeping one row per order. First 10 rows ordered by order_id.
-- Why this works: SUM() OVER (PARTITION BY customer_id) attaches the group total to each detail row.
-- Common mistake: Joining a GROUP BY subquery back to the detail query when a window is simpler.
WITH order_revenue AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed' AND o.customer_id = 77
    GROUP BY o.order_id, o.customer_id
)
SELECT order_id,
       ROUND(revenue, 2) AS order_revenue,
       ROUND(SUM(revenue) OVER (PARTITION BY customer_id), 2) AS customer_total,
       ROUND(100 * revenue / SUM(revenue) OVER (PARTITION BY customer_id), 1) AS pct_of_customer_total
FROM order_revenue
ORDER BY order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- A-040 | Tutorial 11 | Advanced | Duplicate customers to remove
-- Q: Treat customers with the same first_name, last_name and phone (phone not NULL) as duplicates. Keep the earliest signup (ties by customer_id) and list the ones to remove: customer_id, first_name, last_name, signup_date, copy_number. Order by customer_id.
-- Why this works: ROW_NUMBER picks exactly one survivor per group. The IS NOT NULL guard prevents false groups of NULL phones.
-- Common mistake: Deleting by DISTINCT on all columns, which never matches because customer_id differs.
WITH numbered AS (
    SELECT customer_id, first_name, last_name, signup_date,
           ROW_NUMBER() OVER (PARTITION BY first_name, last_name, phone ORDER BY signup_date, customer_id) AS copy_number
    FROM customers
    WHERE phone IS NOT NULL
)
SELECT customer_id, first_name, last_name, signup_date, copy_number
FROM numbered
WHERE copy_number > 1
ORDER BY customer_id;

-- --------------------------------------------------------------------
-- A-041 | Tutorial 11 | Advanced | Average gap between orders
-- Q: For customers with at least 3 non-cancelled orders compute avg_gap_days (average days between consecutive orders, 1 decimal) using LAG. Show the 10 customers with the largest average gap: customer_id, orders, avg_gap_days. Ties by customer_id.
-- Why this works: n orders have n-1 gaps; the first order's gap is NULL and is ignored by AVG.
-- Common mistake: Dividing the span between first and last order by the number of orders.
WITH gaps AS (
    SELECT customer_id, order_id,
           DATEDIFF(order_date, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id)) AS gap_days
    FROM orders
    WHERE order_status <> 'Cancelled'
)
SELECT customer_id, COUNT(*) AS orders, ROUND(AVG(gap_days), 1) AS avg_gap_days
FROM gaps
GROUP BY customer_id
HAVING COUNT(*) >= 3
ORDER BY avg_gap_days DESC, customer_id
LIMIT 10;

-- --------------------------------------------------------------------
-- A-042 | Tutorial 11 | Advanced | Ranking store staff
-- Q: Rank employees who handled Store orders by number of orders handled: employee_id, orders_handled and rank_no (RANK, ties share a rank). Show the top 8 by rank then employee_id.
-- Why this works: RANK() OVER (ORDER BY COUNT(*) DESC) ranks groups.
-- Common mistake: Nesting GROUP BY and RANK in separate queries unnecessarily.
SELECT handled_by_employee_id AS employee_id,
       COUNT(*) AS orders_handled,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_no
FROM orders
WHERE handled_by_employee_id IS NOT NULL
GROUP BY handled_by_employee_id
ORDER BY rank_no, employee_id
LIMIT 8;

-- --------------------------------------------------------------------
-- A-043 | Tutorial 11 | Advanced | Cumulative sign-ups
-- Q: For 2025 show month_start, new_customers (signup_date in that month) and cumulative_new_customers (running total within 2025). Order by month_start.
-- Why this works: Window functions can run directly over a GROUP BY result.
-- Common mistake: Using a self join with <= to build the running total.
SELECT DATE_FORMAT(signup_date, '%Y-%m-01') AS month_start,
       COUNT(*) AS new_customers,
       SUM(COUNT(*)) OVER (ORDER BY DATE_FORMAT(signup_date, '%Y-%m-01') ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_new_customers
FROM customers
WHERE signup_date >= '2025-01-01' AND signup_date < '2026-01-01'
GROUP BY DATE_FORMAT(signup_date, '%Y-%m-01')
ORDER BY month_start;

-- --------------------------------------------------------------------
-- A-044 | Tutorial 11 | Advanced | Richest customer per region
-- Q: For each region show the customer with the most loyalty points (ties by lower customer_id): region, customer_id, loyalty_points. Order by region.
-- Why this works: Deterministic tie-breaking makes the winner unique.
-- Common mistake: GROUP BY region with MAX(loyalty_points) and selecting customer_id (arbitrary row).
WITH ranked AS (
    SELECT region, customer_id, loyalty_points,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY loyalty_points DESC, customer_id) AS rn
    FROM customers
)
SELECT region, customer_id, loyalty_points
FROM ranked
WHERE rn = 1
ORDER BY region;

-- --------------------------------------------------------------------
-- A-045 | Tutorial 12 | Advanced | Reusable view
-- Q: Create view practice_v_order_revenue (order_id, order_date, revenue) giving net line revenue per Completed order, then select the 5 orders with the highest revenue (ties by order_id) with revenue rounded to 2 decimals.
-- Why this works: Views centralise business definitions (here, what counts as revenue) so every report uses the same logic.
-- Common mistake: Copying the revenue formula into dozens of queries and letting them drift.
CREATE VIEW practice_v_order_revenue AS
SELECT o.order_id, o.order_date,
       SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.order_id, o.order_date;
SELECT order_id, order_date, ROUND(revenue, 2) AS revenue
FROM practice_v_order_revenue
ORDER BY revenue DESC, order_id
LIMIT 5;
-- cleanup
DROP VIEW IF EXISTS practice_v_order_revenue;

-- --------------------------------------------------------------------
-- A-046 | Tutorial 12 | Advanced | Customer summary view
-- Q: Create view practice_v_customer_summary with customer_id, region, order_count and completed_spend (2 decimals, 0 when none) for ALL customers (including those without orders), then show the 5 customers with the most completed_spend (ties by customer_id).
-- Why this works: LEFT JOIN keeps customers without orders; COALESCE turns their NULL spend into 0.
-- Common mistake: Joining customers to orders and order_items directly, then COUNT(*) (counts item rows).
CREATE VIEW practice_v_customer_summary AS
SELECT c.customer_id, c.region,
       COUNT(DISTINCT o.order_id) AS order_count,
       ROUND(COALESCE(SUM(CASE WHEN o.order_status = 'Completed'
                               THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100) END), 0), 2) AS completed_spend
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.region;
SELECT customer_id, region, order_count, completed_spend
FROM practice_v_customer_summary
ORDER BY completed_spend DESC, customer_id
LIMIT 5;
-- cleanup
DROP VIEW IF EXISTS practice_v_customer_summary;

-- --------------------------------------------------------------------
-- A-047 | Tutorial 12 | Advanced | Stored procedure
-- Q: Create stored procedure practice_sp_region_orders(IN p_region VARCHAR(30)) that returns the region, order_count and completed_orders for customers in that region, then CALL it for 'Khulna'.
-- Why this works: A procedure packages logic with parameters; the client-side DELIMITER command only matters in the mysql client.
-- Common mistake: Using string concatenation for dynamic SQL with user input (SQL injection) instead of parameters.
DELIMITER $$
CREATE PROCEDURE practice_sp_region_orders(IN p_region VARCHAR(30))
BEGIN
    SELECT c.region, COUNT(*) AS order_count, SUM(o.order_status = 'Completed') AS completed_orders
    FROM customers AS c
    JOIN orders AS o ON o.customer_id = c.customer_id
    WHERE c.region = p_region
    GROUP BY c.region;
END$$
DELIMITER ;
CALL practice_sp_region_orders('Khulna');
-- cleanup
DROP PROCEDURE IF EXISTS practice_sp_region_orders;

-- --------------------------------------------------------------------
-- A-048 | Tutorial 12 | Advanced | Stored function
-- Q: Create a deterministic stored function practice_fn_margin_pct(price DECIMAL(10,2), cost DECIMAL(10,2)) returning margin percentage (1 decimal, NULL when price is 0), and use it for products 1 to 5: product_id, unit_price, unit_cost, margin_pct.
-- Why this works: DETERMINISTIC tells MySQL the same inputs always give the same output, which is required when binary logging is enabled.
-- Common mistake: Calling a row-by-row function on millions of rows when set-based SQL would be faster.
DELIMITER $$
CREATE FUNCTION practice_fn_margin_pct(price DECIMAL(10,2), cost DECIMAL(10,2))
RETURNS DECIMAL(6,1) DETERMINISTIC
BEGIN
    RETURN ROUND((price - cost) / NULLIF(price, 0) * 100, 1);
END$$
DELIMITER ;
SELECT product_id, unit_price, unit_cost, practice_fn_margin_pct(unit_price, unit_cost) AS margin_pct
FROM products WHERE product_id BETWEEN 1 AND 5 ORDER BY product_id;
-- cleanup
DROP FUNCTION IF EXISTS practice_fn_margin_pct;

-- --------------------------------------------------------------------
-- A-049 | Tutorial 12 | Advanced | Audit trigger
-- Q: Copy customers (customer_id, loyalty_points) to practice_customers and create practice_points_audit(customer_id, old_points, new_points). Create a BEFORE UPDATE trigger practice_trg_points that logs changes to loyalty_points. Update customer 1 by adding 50 points and select the audit rows.
-- Why this works: Triggers run automatically inside the same transaction as the statement that fires them.
-- Common mistake: Putting heavy business logic in triggers where it is invisible to developers.
CREATE TABLE practice_customers AS SELECT customer_id, loyalty_points FROM customers;
ALTER TABLE practice_customers ADD PRIMARY KEY (customer_id);
CREATE TABLE practice_points_audit (customer_id INT, old_points INT, new_points INT);
DELIMITER $$
CREATE TRIGGER practice_trg_points BEFORE UPDATE ON practice_customers
FOR EACH ROW
BEGIN
    IF NEW.loyalty_points <> OLD.loyalty_points THEN
        INSERT INTO practice_points_audit VALUES (OLD.customer_id, OLD.loyalty_points, NEW.loyalty_points);
    END IF;
END$$
DELIMITER ;
UPDATE practice_customers SET loyalty_points = loyalty_points + 50 WHERE customer_id = 1;
SELECT customer_id, old_points, new_points FROM practice_points_audit;
-- cleanup
DROP TABLE IF EXISTS practice_customers;
DROP TABLE IF EXISTS practice_points_audit;
DROP TRIGGER IF EXISTS practice_trg_points;

-- --------------------------------------------------------------------
-- A-050 | Tutorial 12 | Advanced | Savepoints
-- Q: Create practice_accounts(id INT PRIMARY KEY, balance DECIMAL(10,2)) with (1, 1000.00) and (2, 500.00). Start a transaction, move 200 from account 1 to 2, set SAVEPOINT after_transfer, then take another 300 from account 2 by mistake, ROLLBACK TO after_transfer, COMMIT and return id and balance ordered by id.
-- Why this works: Balances end at 800 and 700: the transfer is kept, the mistake is undone.
-- Common mistake: Issuing DDL inside the transaction, which commits implicitly and destroys the savepoint.
CREATE TABLE practice_accounts (id INT PRIMARY KEY, balance DECIMAL(10,2) NOT NULL);
INSERT INTO practice_accounts VALUES (1, 1000.00), (2, 500.00);
START TRANSACTION;
UPDATE practice_accounts SET balance = balance - 200 WHERE id = 1;
UPDATE practice_accounts SET balance = balance + 200 WHERE id = 2;
SAVEPOINT after_transfer;
UPDATE practice_accounts SET balance = balance - 300 WHERE id = 2;
ROLLBACK TO SAVEPOINT after_transfer;
COMMIT;
SELECT id, balance FROM practice_accounts ORDER BY id;
-- cleanup
DROP TABLE IF EXISTS practice_accounts;

-- --------------------------------------------------------------------
-- A-051 | Tutorial 12 | Advanced | Session variables, used safely
-- Q: Set a session variable @as_of to '2025-12-31' and count customers who signed up in the 30 days up to and including @as_of: return new_customers_last_30_days.
-- Why this works: Variables are connection-scoped and untyped; use them for parameters, not for row-by-row calculations whose order MySQL does not guarantee.
-- Common mistake: Using @counter := @counter + 1 inside SELECT to number rows (deprecated; use ROW_NUMBER()).
SET @as_of = '2025-12-31';
SELECT COUNT(*) AS new_customers_last_30_days
FROM customers
WHERE signup_date > DATE_SUB(@as_of, INTERVAL 30 DAY)
  AND signup_date <= @as_of;
-- cleanup
SET @as_of = NULL;

-- --------------------------------------------------------------------
-- A-052 | Tutorial 12 | Advanced | Reading an index plan
-- Q: Run EXPLAIN for: SELECT order_id FROM orders WHERE order_date >= '2025-12-01' AND order_date < '2026-01-01'. Return the plan.
-- Why this works: type = range with key = idx_orders_date shows the index narrows the read to December.
-- Common mistake: Judging a query by runtime on a tiny table instead of reading the plan.
EXPLAIN SELECT order_id FROM orders
WHERE order_date >= '2025-12-01' AND order_date < '2026-01-01';

-- --------------------------------------------------------------------
-- A-053 | Tutorial 12 | Advanced | Making a predicate sargable
-- Q: This query cannot use the order_date index: SELECT order_id FROM orders WHERE YEAR(order_date) = 2025. Rewrite it as a sargable range and show its EXPLAIN.
-- Why this works: Wrapping the indexed column in a function forces a full scan; the equivalent range lets MySQL use the index.
-- Common mistake: Applying YEAR(), DATE() or CAST() to the indexed column in WHERE.
EXPLAIN SELECT order_id FROM orders
WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01';

-- --------------------------------------------------------------------
-- A-054 | Tutorial 12 | Advanced | Composite index and the leftmost prefix
-- Q: Create practice_idx_cust_date on orders (customer_id, order_date), then EXPLAIN SELECT order_id FROM orders WHERE customer_id = 38 AND order_date >= '2025-01-01'. Return the plan.
-- Why this works: Equality on customer_id then a range on order_date matches the index order exactly.
-- Common mistake: Putting the range column first, which stops later index columns from narrowing the search.
CREATE INDEX practice_idx_cust_date ON orders (customer_id, order_date);
EXPLAIN SELECT order_id FROM orders WHERE customer_id = 38 AND order_date >= '2025-01-01';
-- cleanup
DROP INDEX practice_idx_cust_date ON orders;

-- --------------------------------------------------------------------
-- A-055 | Tutorial 12 | Advanced | EXPLAIN ANALYZE
-- Q: Run EXPLAIN ANALYZE on SELECT COUNT(*) FROM orders WHERE order_status = 'Cancelled' and read estimated versus actual rows.
-- Why this works: Large gaps between estimated and actual rows reveal stale statistics. Timings vary from run to run, so compare shapes and row counts rather than milliseconds.
-- Common mistake: Running EXPLAIN ANALYZE on a destructive statement without a safety net.
EXPLAIN ANALYZE SELECT COUNT(*) FROM orders WHERE order_status = 'Cancelled';

-- --------------------------------------------------------------------
-- A-056 | Tutorial 12 | Advanced | Temporary table staging
-- Q: Create TEMPORARY TABLE practice_tmp_top AS the 5 customers with most Completed orders (customer_id, orders), then join it to customers and return customer_id, first_name, last_name, orders ordered by orders DESC then customer_id.
-- Why this works: Staging intermediate results simplifies multi-step analysis.
-- Common mistake: Assuming other sessions can see the temporary table.
CREATE TEMPORARY TABLE practice_tmp_top AS
SELECT customer_id, COUNT(*) AS orders
FROM orders WHERE order_status = 'Completed'
GROUP BY customer_id ORDER BY orders DESC, customer_id LIMIT 5;
SELECT c.customer_id, c.first_name, c.last_name, t.orders
FROM practice_tmp_top AS t
JOIN customers AS c ON c.customer_id = t.customer_id
ORDER BY t.orders DESC, c.customer_id;
-- cleanup
DROP TABLE IF EXISTS practice_tmp_top;

-- --------------------------------------------------------------------
-- A-057 | Tutorial 12 | Advanced | JSON basics
-- Q: Create practice_events(event_id INT PRIMARY KEY, payload JSON), insert two events ({"type":"view","product_id":5,"tags":["new","sale"]} and {"type":"buy","product_id":7,"tags":["sale"]}) and return event_id, event_type (JSON_UNQUOTE of $.type), product_id and tag_count (JSON_LENGTH of $.tags).
-- Why this works: JSON suits flexible attributes; frequently filtered fields usually deserve real columns.
-- Common mistake: Storing everything as JSON and losing constraints and indexing.
CREATE TABLE practice_events (event_id INT PRIMARY KEY, payload JSON NOT NULL);
INSERT INTO practice_events VALUES
 (1, '{"type":"view","product_id":5,"tags":["new","sale"]}'),
 (2, '{"type":"buy","product_id":7,"tags":["sale"]}');
SELECT event_id,
       payload->>'$.type' AS event_type,
       JSON_EXTRACT(payload, '$.product_id') AS product_id,
       JSON_LENGTH(payload, '$.tags') AS tag_count
FROM practice_events ORDER BY event_id;
-- cleanup
DROP TABLE IF EXISTS practice_events;

-- --------------------------------------------------------------------
-- A-058 | Tutorial 12 | Advanced | Least-privilege access
-- Q: Create user 'practice_analyst'@'localhost', grant it only SELECT on ador_retail.*, show its grants, then drop the user. Return the SHOW GRANTS output.
-- Why this works: Analysts need read access, not DELETE or DDL rights. Revoke or drop accounts you no longer need.
-- Common mistake: GRANT ALL ON *.*, which gives superuser power.
CREATE USER 'practice_analyst'@'localhost' IDENTIFIED BY 'Str0ng!Passw0rd#2025';
GRANT SELECT ON ador_retail.* TO 'practice_analyst'@'localhost';
SHOW GRANTS FOR 'practice_analyst'@'localhost';
DROP USER 'practice_analyst'@'localhost';

-- --------------------------------------------------------------------
-- A-059 | Tutorial 12 | Advanced | Isolation level
-- Q: Set this session's isolation level to READ COMMITTED and return the current level as isolation_level (@@transaction_isolation).
-- Why this works: InnoDB defaults to REPEATABLE READ; READ COMMITTED lets each statement see newly committed rows, reducing gap locking.
-- Common mistake: Changing the global level casually and affecting every connection.
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT @@transaction_isolation AS isolation_level;
-- cleanup
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- --------------------------------------------------------------------
-- A-060 | Tutorial 12 | Advanced | Row locking
-- Q: Copy inventory (inventory_id, quantity_on_hand) to practice_inventory with a primary key on inventory_id. In a transaction lock row 1 with SELECT ... FOR UPDATE, subtract 5 units, COMMIT and return inventory_id and quantity_on_hand for row 1 as 'new_quantity'.
-- Why this works: Locking before updating prevents another session changing the same row in between.
-- Common mistake: Reading a value, calculating in the application, then writing it back without a lock (lost update).
CREATE TABLE practice_inventory AS SELECT inventory_id, quantity_on_hand FROM inventory;
ALTER TABLE practice_inventory ADD PRIMARY KEY (inventory_id);
START TRANSACTION;
SELECT quantity_on_hand FROM practice_inventory WHERE inventory_id = 1 FOR UPDATE;
UPDATE practice_inventory SET quantity_on_hand = quantity_on_hand - 5 WHERE inventory_id = 1;
COMMIT;
SELECT inventory_id, quantity_on_hand AS new_quantity FROM practice_inventory WHERE inventory_id = 1;
-- cleanup
DROP TABLE IF EXISTS practice_inventory;

-- --------------------------------------------------------------------
-- P-001 | Tutorial 11 | Professional | Same month last year
-- Q: Business definition: monthly net revenue = line revenue (quantity x unit_price x (1 - discount_pct/100)) of Completed orders, excluding shipping. For each month of 2025 show month_start, revenue, same_month_last_year and yoy_pct (1 decimal). Use LAG over the full monthly series and filter 2025 afterwards. Order by month_start.
-- Why this works: Filtering to 2025 before the window would remove the 2024 rows that LAG needs.
-- Common mistake: Applying WHERE year = 2025 inside the CTE, producing NULL for every YoY value.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
),
with_lag AS (
    SELECT month_start, revenue, LAG(revenue, 12) OVER w AS prior_year_revenue
    FROM monthly
    WINDOW w AS (ORDER BY month_start)
)
SELECT month_start,
       ROUND(revenue, 2) AS revenue,
       ROUND(prior_year_revenue, 2) AS same_month_last_year,
       ROUND((revenue - prior_year_revenue) / prior_year_revenue * 100, 1) AS yoy_pct
FROM with_lag
WHERE month_start >= '2025-01-01'
ORDER BY month_start;

-- --------------------------------------------------------------------
-- P-002 | Tutorial 8 | Professional | Year-to-year retention
-- Q: Definition: an active customer in a year has at least one non-cancelled order in it. Return customers_2024 (active in 2024), retained_2025 (of those, also active in 2025) and retention_rate_pct (1 decimal).
-- Why this works: The denominator is the 2024 active base; customers new in 2025 are not part of retention.
-- Common mistake: Dividing retained customers by all 2025 customers.
WITH yearly AS (
    SELECT DISTINCT customer_id, YEAR(order_date) AS order_year
    FROM orders
    WHERE order_status <> 'Cancelled'
)
SELECT COUNT(*) AS customers_2024,
       COUNT(b.customer_id) AS retained_2025,
       ROUND(100 * COUNT(b.customer_id) / COUNT(*), 1) AS retention_rate_pct
FROM yearly AS a
LEFT JOIN yearly AS b ON b.customer_id = a.customer_id AND b.order_year = 2025
WHERE a.order_year = 2024;

-- --------------------------------------------------------------------
-- P-003 | Tutorial 8 | Professional | Cohort activity matrix
-- Q: Cohort year = year of a customer's first non-cancelled order. Show cohort_year, order_year and active_customers (customers from that cohort with a non-cancelled order in that year) for all combinations, ordered by cohort_year then order_year.
-- Why this works: Reading across a cohort row shows how many original customers remain active over time.
-- Common mistake: Counting orders instead of distinct customers.
WITH yearly AS (
    SELECT DISTINCT customer_id, YEAR(order_date) AS order_year
    FROM orders WHERE order_status <> 'Cancelled'
),
cohort AS (
    SELECT customer_id, MIN(order_year) AS cohort_year FROM yearly GROUP BY customer_id
)
SELECT c.cohort_year, y.order_year, COUNT(*) AS active_customers
FROM cohort AS c
JOIN yearly AS y ON y.customer_id = c.customer_id
GROUP BY c.cohort_year, y.order_year
ORDER BY c.cohort_year, y.order_year;

-- --------------------------------------------------------------------
-- P-004 | Tutorial 5 | Professional | Repeat purchase rate
-- Q: Definition: buyers = customers with at least one non-cancelled order; repeat buyers = buyers with at least two. Return buyers, repeat_buyers and repeat_rate_pct (1 decimal).
-- Why this works: The denominator is buyers, not all registered customers.
-- Common mistake: Using all customers as the denominator and understating the rate.
SELECT COUNT(*) AS buyers,
       SUM(order_count >= 2) AS repeat_buyers,
       ROUND(100 * SUM(order_count >= 2) / COUNT(*), 1) AS repeat_rate_pct
FROM (SELECT customer_id, COUNT(*) AS order_count
      FROM orders WHERE order_status <> 'Cancelled'
      GROUP BY customer_id) AS t;

-- --------------------------------------------------------------------
-- P-005 | Tutorial 8 | Professional | New versus returning customers
-- Q: For each year show new_customers (first non-cancelled order is in that year) and returning_customers (active that year, first order in an earlier year). Order by year.
-- Why this works: A customer counts as new exactly once, in their cohort year.
-- Common mistake: Using signup_date, which includes customers who never bought.
WITH yearly AS (
    SELECT DISTINCT customer_id, YEAR(order_date) AS order_year
    FROM orders WHERE order_status <> 'Cancelled'
),
cohort AS (
    SELECT customer_id, MIN(order_year) AS cohort_year FROM yearly GROUP BY customer_id
)
SELECT y.order_year,
       SUM(c.cohort_year = y.order_year) AS new_customers,
       SUM(c.cohort_year < y.order_year) AS returning_customers
FROM yearly AS y
JOIN cohort AS c ON c.customer_id = y.customer_id
GROUP BY y.order_year
ORDER BY y.order_year;

-- --------------------------------------------------------------------
-- P-006 | Tutorial 6 | Professional | Lifetime value proxy by signup year
-- Q: Assumption: lifetime value proxy = total net revenue (line revenue, Completed orders, excl. shipping) to 2025-12-31. For each signup year show customers (all customers who signed up that year, including never-buyers), avg_spend_per_customer and total_spend (2 decimals). Older cohorts have had longer to buy; do not call this a forecast.
-- Why this works: Including never-buyers (spend 0) gives a per-customer value rather than per-buyer value.
-- Common mistake: Joining customers to order_items directly and averaging line values.
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS spend
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
)
SELECT YEAR(c.signup_date) AS signup_year,
       COUNT(*) AS customers,
       ROUND(AVG(COALESCE(s.spend, 0)), 2) AS avg_spend_per_customer,
       ROUND(SUM(COALESCE(s.spend, 0)), 2) AS total_spend
FROM customers AS c
LEFT JOIN spend AS s ON s.customer_id = c.customer_id
GROUP BY YEAR(c.signup_date)
ORDER BY signup_year;

-- --------------------------------------------------------------------
-- P-007 | Tutorial 4 | Professional | RFM-style segments
-- Q: As of 2025-12-31 compute for each customer with Completed orders: recency_days (days since last Completed order), frequency (Completed orders) and monetary (net revenue). Segment: 'Champion' (recency <= 90 and frequency >= 5), 'Loyal' (recency <= 180 and frequency >= 3), 'Recent' (recency <= 180), 'At Risk' (recency <= 365), otherwise 'Lost'. Return segment, customers and avg_monetary (2 decimals), largest segment first, ties by segment name.
-- Why this works: CASE branches are evaluated top to bottom so stricter rules come first. Segments are descriptive, not causal.
-- Common mistake: Putting the broad 'Recent' test before 'Loyal', which would swallow loyal customers.
WITH rfm AS (
    SELECT o.customer_id,
           DATEDIFF('2025-12-31', MAX(o.order_date)) AS recency_days,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS monetary
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
)
SELECT CASE
           WHEN recency_days <= 90  AND frequency >= 5 THEN 'Champion'
           WHEN recency_days <= 180 AND frequency >= 3 THEN 'Loyal'
           WHEN recency_days <= 180 THEN 'Recent'
           WHEN recency_days <= 365 THEN 'At Risk'
           ELSE 'Lost'
       END AS segment,
       COUNT(*) AS customers,
       ROUND(AVG(monetary), 2) AS avg_monetary
FROM rfm
GROUP BY segment
ORDER BY customers DESC, segment;

-- --------------------------------------------------------------------
-- P-008 | Tutorial 11 | Professional | Revenue concentration by quintile
-- Q: Rank customers with Completed orders by net revenue and split them into 5 equal groups with NTILE (1 = highest spenders). Show spend_quintile, customers, spend (2 decimals) and pct_of_revenue (1 decimal). Order by quintile.
-- Why this works: The top quintile's share quantifies revenue concentration risk.
-- Common mistake: Using NTILE ascending and mislabelling the top spenders.
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS spend
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
),
grouped AS (
    SELECT customer_id, spend, NTILE(5) OVER (ORDER BY spend DESC, customer_id) AS spend_quintile FROM spend
)
SELECT spend_quintile, COUNT(*) AS customers, ROUND(SUM(spend), 2) AS spend,
       ROUND(100 * SUM(spend) / SUM(SUM(spend)) OVER (), 1) AS pct_of_revenue
FROM grouped
GROUP BY spend_quintile
ORDER BY spend_quintile;

-- --------------------------------------------------------------------
-- P-009 | Tutorial 11 | Professional | Channel mix by year
-- Q: For Completed orders show order_year, sales_channel, revenue (2 decimals) and pct_of_year (1 decimal share of that year's revenue). Order by year then channel.
-- Why this works: The window partitions the grouped rows by year so each year sums to 100.
-- Common mistake: Using one grand total as the denominator for every year.
SELECT YEAR(o.order_date) AS order_year, o.sales_channel,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS revenue,
       ROUND(100 * SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100))
             / SUM(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100))) OVER (PARTITION BY YEAR(o.order_date)), 1) AS pct_of_year
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY YEAR(o.order_date), o.sales_channel
ORDER BY order_year, o.sales_channel;

-- --------------------------------------------------------------------
-- P-010 | Tutorial 5 | Professional | Average order value by year
-- Q: Definition: average order value (AOV) = net item revenue of Completed orders divided by the number of those orders (shipping excluded). Show order_year, orders, revenue and aov (2 decimals). Order by year.
-- Why this works: AOV needs an order-level denominator; COUNT(*) after the join counts lines.
-- Common mistake: Dividing revenue by the number of order_items rows.
SELECT YEAR(o.order_date) AS order_year,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS revenue,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY YEAR(o.order_date)
ORDER BY order_year;

-- --------------------------------------------------------------------
-- P-011 | Tutorial 5 | Professional | Discount depth by category
-- Q: For Completed orders and each leaf category show list_amount (quantity x unit_price), discount_amount, net_revenue and discount_rate_pct (discount_amount / list_amount x 100, 1 decimal), all amounts rounded to 2 decimals. Highest discount rate first.
-- Why this works: Average of percentages weights small and large lines equally and misstates the true discount rate.
-- Common mistake: AVG(discount_pct) as the category discount rate.
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS list_amount,
       ROUND(SUM(oi.quantity * oi.unit_price * oi.discount_pct / 100), 2) AS discount_amount,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue,
       ROUND(100 * SUM(oi.quantity * oi.unit_price * oi.discount_pct / 100) / SUM(oi.quantity * oi.unit_price), 1) AS discount_rate_pct
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN categories AS c ON c.category_id = p.category_id
WHERE o.order_status = 'Completed'
GROUP BY c.category_id, c.category_name
ORDER BY discount_rate_pct DESC, c.category_name;

-- --------------------------------------------------------------------
-- P-012 | Tutorial 6 | Professional | Gross margin by category
-- Q: Assumption: cost of goods = quantity x the product's current unit_cost. For Completed orders and each leaf category show net_revenue, cogs, gross_margin and margin_pct (1 decimal), amounts rounded to 2 decimals. Highest margin_pct first.
-- Why this works: Historical cost is not stored, so current unit_cost is an assumption that must be disclosed.
-- Common mistake: Using unit_price instead of unit_cost for cost.
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue,
       ROUND(SUM(oi.quantity * p.unit_cost), 2) AS cogs,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(oi.quantity * p.unit_cost), 2) AS gross_margin,
       ROUND(100 * (SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(oi.quantity * p.unit_cost))
             / SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 1) AS margin_pct
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN categories AS c ON c.category_id = p.category_id
WHERE o.order_status = 'Completed'
GROUP BY c.category_id, c.category_name
ORDER BY margin_pct DESC, c.category_name;

-- --------------------------------------------------------------------
-- P-013 | Tutorial 11 | Professional | ABC product classification
-- Q: Rank products by Completed net revenue and compute each product's cumulative revenue share. Class 'A' while cumulative share <= 80 percent, 'B' while <= 95 percent, otherwise 'C'. Return abc_class, products and revenue (2 decimals) ordered by class.
-- Why this works: A product that pushes the share past a threshold falls in the next class; document that rule.
-- Common mistake: Splitting products by count (top 20 percent) rather than by cumulative revenue.
WITH product_revenue AS (
    SELECT oi.product_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM order_items AS oi
    JOIN orders AS o ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY oi.product_id
),
cumulative AS (
    SELECT product_id, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC, product_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(revenue) OVER () AS cum_share
    FROM product_revenue
)
SELECT CASE WHEN cum_share <= 0.80 THEN 'A' WHEN cum_share <= 0.95 THEN 'B' ELSE 'C' END AS abc_class,
       COUNT(*) AS products,
       ROUND(SUM(revenue), 2) AS revenue
FROM cumulative
GROUP BY abc_class
ORDER BY abc_class;

-- --------------------------------------------------------------------
-- P-014 | Tutorial 6 | Professional | Slow-moving stock
-- Q: As of 2025-12-31 list the 10 products with the most total units on hand across warehouses that sold zero units in the last 90 days (Completed orders with order_date >= 2025-10-02). Show product_id, product_name, units_on_hand and units_sold_90d (0). Order by units_on_hand DESC, product_id.
-- Why this works: Joining inventory and sales directly would multiply rows; COALESCE turns missing sales into 0.
-- Common mistake: Joining inventory (many rows per product) directly to order_items.
SELECT p.product_id, p.product_name, st.units_on_hand, COALESCE(u.units, 0) AS units_sold_90d
FROM products AS p
JOIN (SELECT product_id, SUM(quantity_on_hand) AS units_on_hand FROM inventory GROUP BY product_id) AS st
  ON st.product_id = p.product_id
LEFT JOIN (SELECT oi.product_id, SUM(oi.quantity) AS units
           FROM order_items AS oi
           JOIN orders AS o ON o.order_id = oi.order_id
           WHERE o.order_status = 'Completed'
             AND o.order_date >= '2025-10-02' AND o.order_date < '2026-01-01'
           GROUP BY oi.product_id) AS u ON u.product_id = p.product_id
WHERE COALESCE(u.units, 0) = 0 AND st.units_on_hand > 0
ORDER BY st.units_on_hand DESC, p.product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- P-015 | Tutorial 5 | Professional | Network-wide stock shortages
-- Q: For each product compare total units on hand with the sum of its warehouse reorder levels. List the 10 products with the biggest shortfall (total_reorder_level - total_on_hand, only where positive): product_name, total_on_hand, total_reorder_level, shortfall. Ties by product_id.
-- Why this works: A network-wide view complements per-warehouse shortages.
-- Common mistake: Comparing rows one warehouse at a time and missing network totals.
SELECT p.product_name,
       SUM(i.quantity_on_hand) AS total_on_hand,
       SUM(i.reorder_level) AS total_reorder_level,
       SUM(i.reorder_level) - SUM(i.quantity_on_hand) AS shortfall
FROM inventory AS i
JOIN products AS p ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(i.reorder_level) - SUM(i.quantity_on_hand) > 0
ORDER BY shortfall DESC, p.product_id
LIMIT 10;

-- --------------------------------------------------------------------
-- P-016 | Tutorial 6 | Professional | Supplier scorecard
-- Q: For orders with status Completed or Returned, show the 8 suppliers with the most units sold: supplier_name, products_sold (distinct products with sales), units_sold, units_returned, return_rate_pct (1 decimal) and lead_time_days. Order by units_sold DESC, supplier_name.
-- Why this works: Return rate uses units returned over units sold in shipped orders.
-- Common mistake: Counting return rows rather than units, or including Cancelled/Pending orders in the denominator.
SELECT s.supplier_name,
       COUNT(DISTINCT p.product_id) AS products_sold,
       SUM(oi.quantity) AS units_sold,
       COALESCE(SUM(r.quantity_returned), 0) AS units_returned,
       ROUND(100 * COALESCE(SUM(r.quantity_returned), 0) / SUM(oi.quantity), 1) AS return_rate_pct,
       s.lead_time_days
FROM suppliers AS s
JOIN products AS p ON p.supplier_id = s.supplier_id
JOIN order_items AS oi ON oi.product_id = p.product_id
JOIN orders AS o ON o.order_id = oi.order_id
LEFT JOIN returns AS r ON r.order_item_id = oi.order_item_id
WHERE o.order_status IN ('Completed', 'Returned')
GROUP BY s.supplier_id, s.supplier_name, s.lead_time_days
ORDER BY units_sold DESC, s.supplier_name
LIMIT 8;

-- --------------------------------------------------------------------
-- P-017 | Tutorial 7 | Professional | Suppliers with above-average returns
-- Q: Using the units definition (Completed and Returned orders), list suppliers whose return rate is higher than the overall return rate: supplier_name, return_rate_pct and overall_rate_pct (1 decimal). Highest rate first, ties by supplier_name.
-- Why this works: Benchmarks must use the same definition and denominator as the segments.
-- Common mistake: Benchmarking against an average of the supplier percentages (unweighted).
WITH base AS (
    SELECT p.supplier_id, SUM(oi.quantity) AS sold, COALESCE(SUM(r.quantity_returned), 0) AS ret
    FROM order_items AS oi
    JOIN orders AS o ON o.order_id = oi.order_id
    JOIN products AS p ON p.product_id = oi.product_id
    LEFT JOIN returns AS r ON r.order_item_id = oi.order_item_id
    WHERE o.order_status IN ('Completed', 'Returned')
    GROUP BY p.supplier_id
)
SELECT s.supplier_name,
       ROUND(100 * b.ret / b.sold, 1) AS return_rate_pct,
       ROUND(100 * (SELECT SUM(ret) / SUM(sold) FROM base), 1) AS overall_rate_pct
FROM base AS b
JOIN suppliers AS s ON s.supplier_id = b.supplier_id
WHERE b.ret / b.sold > (SELECT SUM(ret) / SUM(sold) FROM base)
ORDER BY return_rate_pct DESC, s.supplier_name;

-- --------------------------------------------------------------------
-- P-018 | Tutorial 5 | Professional | Warehouse delivery performance
-- Q: Use shipments with status 'Delivered' and delivered_date >= shipped_date (exclude the invalid rows). Per warehouse show warehouse_id, shipments, avg_transit_days (2 decimals) and late_pct, the percentage taking more than 5 days (1 decimal). Order by warehouse_id.
-- Why this works: Excluding impossible dates avoids negative transit times distorting averages.
-- Common mistake: Averaging all rows including delivered-before-shipped records.
SELECT warehouse_id,
       COUNT(*) AS shipments,
       ROUND(AVG(DATEDIFF(delivered_date, shipped_date)), 2) AS avg_transit_days,
       ROUND(100 * SUM(DATEDIFF(delivered_date, shipped_date) > 5) / COUNT(*), 1) AS late_pct
FROM shipments
WHERE shipment_status = 'Delivered' AND delivered_date >= shipped_date
GROUP BY warehouse_id
ORDER BY warehouse_id;

-- --------------------------------------------------------------------
-- P-019 | Tutorial 5 | Professional | Carrier performance
-- Q: With the same validity rules as the warehouse exercise, show per carrier: shipments, avg_transit_days (2 decimals) and late_pct (more than 5 days, 1 decimal). Slowest average first, ties by carrier.
-- Why this works: Differences between carriers may be small; a sample-size caveat belongs in the interpretation.
-- Common mistake: Ranking carriers by late_pct when some have very few shipments.
SELECT carrier,
       COUNT(*) AS shipments,
       ROUND(AVG(DATEDIFF(delivered_date, shipped_date)), 2) AS avg_transit_days,
       ROUND(100 * SUM(DATEDIFF(delivered_date, shipped_date) > 5) / COUNT(*), 1) AS late_pct
FROM shipments
WHERE shipment_status = 'Delivered' AND delivered_date >= shipped_date
GROUP BY carrier
ORDER BY avg_transit_days DESC, carrier;

-- --------------------------------------------------------------------
-- P-020 | Tutorial 5 | Professional | Order return rate by year
-- Q: Definition: order return rate = Returned orders / (Completed + Returned orders). For each year show order_year, shipped_orders, returned_orders and return_rate_pct (1 decimal). Order by year.
-- Why this works: Cancelled and Pending orders never shipped so they are outside the denominator.
-- Common mistake: Dividing by all orders, including Cancelled and Pending.
SELECT YEAR(order_date) AS order_year,
       COUNT(*) AS shipped_orders,
       SUM(order_status = 'Returned') AS returned_orders,
       ROUND(100 * SUM(order_status = 'Returned') / COUNT(*), 1) AS return_rate_pct
FROM orders
WHERE order_status IN ('Completed', 'Returned')
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- --------------------------------------------------------------------
-- P-021 | Tutorial 6 | Professional | Refunds larger than the sale
-- Q: Find return rows whose refund_amount exceeds the value of the returned units (quantity_returned x unit_price x (1 - discount_pct/100), rounded to 2 decimals) by more than 0.01. Show return_id, order_item_id, refund_amount, line_value and excess. Order by return_id.
-- Why this works: A small tolerance avoids flagging rounding noise.
-- Common mistake: Comparing refund_amount to the whole order total instead of the returned units' value.
SELECT r.return_id, r.order_item_id, r.refund_amount,
       ROUND(r.quantity_returned * oi.unit_price * (1 - oi.discount_pct / 100), 2) AS line_value,
       r.refund_amount - ROUND(r.quantity_returned * oi.unit_price * (1 - oi.discount_pct / 100), 2) AS excess
FROM returns AS r
JOIN order_items AS oi ON oi.order_item_id = r.order_item_id
WHERE r.refund_amount > ROUND(r.quantity_returned * oi.unit_price * (1 - oi.discount_pct / 100), 2) + 0.01
ORDER BY r.return_id;

-- --------------------------------------------------------------------
-- P-022 | Tutorial 6 | Professional | Paid amount versus order total
-- Q: Expected order total = sum of line revenue + shipping_fee. For Completed orders compare it with the sum of 'Paid' payments and list orders where the absolute difference is more than 0.05 (rounding tolerance): order_id, expected_total, paid_total (0 if none) and difference (paid - expected). Order by order_id.
-- Why this works: Missing payments appear as a full-amount shortfall; partial or wrong payments appear as small differences.
-- Common mistake: Joining items and payments together and comparing inflated sums.
SELECT o.order_id,
       ROUND(i.items_total + o.shipping_fee, 2) AS expected_total,
       COALESCE(p.paid_total, 0) AS paid_total,
       ROUND(COALESCE(p.paid_total, 0) - (i.items_total + o.shipping_fee), 2) AS difference
FROM orders AS o
JOIN (SELECT order_id, SUM(quantity * unit_price * (1 - discount_pct / 100)) AS items_total
      FROM order_items GROUP BY order_id) AS i ON i.order_id = o.order_id
LEFT JOIN (SELECT order_id, SUM(amount) AS paid_total
           FROM payments WHERE payment_status = 'Paid' GROUP BY order_id) AS p ON p.order_id = o.order_id
WHERE o.order_status = 'Completed'
  AND ABS(COALESCE(p.paid_total, 0) - (i.items_total + o.shipping_fee)) > 0.05
ORDER BY o.order_id;

-- --------------------------------------------------------------------
-- P-023 | Tutorial 7 | Professional | Cancelled but charged
-- Q: List Cancelled orders that have a 'Paid' payment but no 'Refunded' payment: order_id, paid_amount. Order by order_id.
-- Why this works: These customers were charged for an order that never happened, a financial and reputational risk.
-- Common mistake: Checking only that a Paid row exists and ignoring later refunds.
SELECT o.order_id,
       (SELECT SUM(p.amount) FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Paid') AS paid_amount
FROM orders AS o
WHERE o.order_status = 'Cancelled'
  AND EXISTS (SELECT 1 FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Paid')
  AND NOT EXISTS (SELECT 1 FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Refunded')
ORDER BY o.order_id;

-- --------------------------------------------------------------------
-- P-024 | Tutorial 7 | Professional | Returned but never refunded
-- Q: List Returned orders that have no payment row with status 'Refunded': order_id and order_total_paid (sum of Paid payments). Order by order_id. Show the first 10.
-- Why this works: Returned orders without a refund payment are potential customer disputes.
-- Common mistake: Using NOT IN over a subquery that can contain NULL.
SELECT o.order_id,
       (SELECT SUM(p.amount) FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Paid') AS order_total_paid
FROM orders AS o
WHERE o.order_status = 'Returned'
  AND NOT EXISTS (SELECT 1 FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Refunded')
ORDER BY o.order_id
LIMIT 10;

-- --------------------------------------------------------------------
-- P-025 | Tutorial 11 | Professional | Order status versus latest payment status
-- Q: For each order use its latest payment (by payment_date, then payment_id) and cross-tabulate: order_status, latest_payment_status ('No payment' when none) and orders. Order by order_status then latest_payment_status.
-- Why this works: Unusual pairs, such as Completed with Failed, are the investigative leads.
-- Common mistake: Joining all payments and counting orders more than once.
WITH last_payment AS (
    SELECT order_id, payment_status,
           ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY payment_date DESC, payment_id DESC) AS rn
    FROM payments
)
SELECT o.order_status, COALESCE(lp.payment_status, 'No payment') AS latest_payment_status, COUNT(*) AS orders
FROM orders AS o
LEFT JOIN last_payment AS lp ON lp.order_id = o.order_id AND lp.rn = 1
GROUP BY o.order_status, COALESCE(lp.payment_status, 'No payment')
ORDER BY o.order_status, latest_payment_status;

-- --------------------------------------------------------------------
-- P-026 | Tutorial 7 | Professional | Recovered after a failed payment
-- Q: Return recovered_orders: the number of orders that have a 'Failed' payment followed by a later 'Paid' payment.
-- Why this works: This approximates payment retry success.
-- Common mistake: Counting orders that have both statuses without checking the order of events.
SELECT COUNT(*) AS recovered_orders
FROM orders AS o
WHERE EXISTS (SELECT 1
              FROM payments AS f
              JOIN payments AS p ON p.order_id = f.order_id
              WHERE f.order_id = o.order_id
                AND f.payment_status = 'Failed' AND p.payment_status = 'Paid'
                AND p.payment_date > f.payment_date);

-- --------------------------------------------------------------------
-- P-027 | Tutorial 5 | Professional | Campaign funnel
-- Q: For each campaign show campaign_name, impressions, clicks, ctr_pct (clicks / impressions x 100, 1 decimal), purchases and click_to_purchase_pct (purchases / clicks x 100, 1 decimal). Order by campaign_id. Define purchases as interactions of type 'Purchase'.
-- Why this works: A conversion rate must name numerator and denominator; here clicks are the denominator for purchases.
-- Common mistake: Dividing purchases by impressions and calling it conversion.
SELECT m.campaign_name,
       SUM(i.interaction_type = 'Impression') AS impressions,
       SUM(i.interaction_type = 'Click') AS clicks,
       ROUND(100 * SUM(i.interaction_type = 'Click') / NULLIF(SUM(i.interaction_type = 'Impression'), 0), 1) AS ctr_pct,
       SUM(i.interaction_type = 'Purchase') AS purchases,
       ROUND(100 * SUM(i.interaction_type = 'Purchase') / NULLIF(SUM(i.interaction_type = 'Click'), 0), 1) AS click_to_purchase_pct
FROM marketing_campaigns AS m
JOIN campaign_interactions AS i ON i.campaign_id = m.campaign_id
GROUP BY m.campaign_id, m.campaign_name
ORDER BY m.campaign_id;

-- --------------------------------------------------------------------
-- P-028 | Tutorial 8 | Professional | Last-click attributed revenue
-- Q: Attribution rule: an order linked to a 'Purchase' interaction is credited entirely to the campaign whose 'Click' by the same customer was most recent within the 14 days before the purchase (ties by lower campaign_id). Using Completed orders only, show campaign_id, campaign_name, attributed_orders and attributed_revenue (net item revenue, 2 decimals). Order by campaign_id. This is descriptive attribution, not proof of causation.
-- Why this works: Each order is counted once, even if several campaigns touched the customer. Other attribution rules would produce different revenue per campaign.
-- Common mistake: Giving the full order revenue to every campaign that touched the customer (double counting).
WITH purchases AS (
    SELECT order_id, customer_id, interaction_datetime AS purchase_dt
    FROM campaign_interactions WHERE interaction_type = 'Purchase'
),
touches AS (
    SELECT p.order_id, c.campaign_id,
           ROW_NUMBER() OVER (PARTITION BY p.order_id ORDER BY c.interaction_datetime DESC, c.campaign_id) AS rn
    FROM purchases AS p
    JOIN campaign_interactions AS c
      ON c.customer_id = p.customer_id
     AND c.interaction_type = 'Click'
     AND c.interaction_datetime <= p.purchase_dt
     AND c.interaction_datetime >= DATE_SUB(p.purchase_dt, INTERVAL 14 DAY)
),
winner AS (SELECT order_id, campaign_id FROM touches WHERE rn = 1),
order_revenue AS (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id
)
SELECT m.campaign_id, m.campaign_name, COUNT(*) AS attributed_orders, ROUND(SUM(r.revenue), 2) AS attributed_revenue
FROM winner AS w
JOIN order_revenue AS r ON r.order_id = w.order_id
JOIN marketing_campaigns AS m ON m.campaign_id = w.campaign_id
GROUP BY m.campaign_id, m.campaign_name
ORDER BY m.campaign_id;

-- --------------------------------------------------------------------
-- P-029 | Tutorial 11 | Professional | Campaign return on budget
-- Q: Using the same last-click attribution, show for each campaign: campaign_name, budget, attributed_revenue (2 decimals), roas (attributed revenue / budget, 2 decimals) and roas_rank (RANK, highest roas = 1). Order by roas_rank, campaign_name. Interpret roas descriptively only.
-- Why this works: ROAS ignores margin, organic sales and timing, so a high ROAS is not proof of profit.
-- Common mistake: Comparing campaigns on revenue only, ignoring budget size.
WITH purchases AS (
    SELECT order_id, customer_id, interaction_datetime AS purchase_dt
    FROM campaign_interactions WHERE interaction_type = 'Purchase'
),
touches AS (
    SELECT p.order_id, c.campaign_id,
           ROW_NUMBER() OVER (PARTITION BY p.order_id ORDER BY c.interaction_datetime DESC, c.campaign_id) AS rn
    FROM purchases AS p
    JOIN campaign_interactions AS c
      ON c.customer_id = p.customer_id AND c.interaction_type = 'Click'
     AND c.interaction_datetime <= p.purchase_dt
     AND c.interaction_datetime >= DATE_SUB(p.purchase_dt, INTERVAL 14 DAY)
),
winner AS (SELECT order_id, campaign_id FROM touches WHERE rn = 1),
order_revenue AS (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed' GROUP BY o.order_id
),
camp AS (
    SELECT w.campaign_id, SUM(r.revenue) AS attributed_revenue
    FROM winner AS w JOIN order_revenue AS r ON r.order_id = w.order_id
    GROUP BY w.campaign_id
)
SELECT m.campaign_name, m.budget,
       ROUND(c.attributed_revenue, 2) AS attributed_revenue,
       ROUND(c.attributed_revenue / m.budget, 2) AS roas,
       RANK() OVER (ORDER BY c.attributed_revenue / m.budget DESC) AS roas_rank
FROM camp AS c
JOIN marketing_campaigns AS m ON m.campaign_id = c.campaign_id
ORDER BY roas_rank, m.campaign_name;

-- --------------------------------------------------------------------
-- P-030 | Tutorial 5 | Professional | Funnel by marketing channel
-- Q: Aggregate the funnel by campaign channel: channel, campaigns (count), impressions, clicks, purchases and click_to_purchase_pct (1 decimal). Order by click_to_purchase_pct DESC, channel.
-- Why this works: Channel comparisons mix campaigns of different sizes and periods; treat them as descriptive.
-- Common mistake: Counting campaigns without DISTINCT after joining interactions.
SELECT m.channel,
       COUNT(DISTINCT m.campaign_id) AS campaigns,
       SUM(i.interaction_type = 'Impression') AS impressions,
       SUM(i.interaction_type = 'Click') AS clicks,
       SUM(i.interaction_type = 'Purchase') AS purchases,
       ROUND(100 * SUM(i.interaction_type = 'Purchase') / NULLIF(SUM(i.interaction_type = 'Click'), 0), 1) AS click_to_purchase_pct
FROM marketing_campaigns AS m
JOIN campaign_interactions AS i ON i.campaign_id = m.campaign_id
GROUP BY m.channel
ORDER BY click_to_purchase_pct DESC, m.channel;

-- --------------------------------------------------------------------
-- P-031 | Tutorial 4 | Professional | Activation speed
-- Q: For every customer show how long it took from signup_date to their first non-cancelled order and bucket them: '0-7 days', '8-30 days', '31-90 days', '90+ days', 'Never ordered'. Return bucket and customers, ordered by the bucket's minimum days ('Never ordered' last).
-- Why this works: NULL first-order dates must be handled explicitly or never-buyers vanish from the report.
-- Common mistake: INNER JOIN, dropping all customers who never ordered.
WITH first_order AS (
    SELECT customer_id, MIN(DATE(order_date)) AS first_order_date
    FROM orders WHERE order_status <> 'Cancelled' GROUP BY customer_id
)
SELECT CASE
           WHEN f.first_order_date IS NULL THEN 'Never ordered'
           WHEN DATEDIFF(f.first_order_date, c.signup_date) <= 7  THEN '0-7 days'
           WHEN DATEDIFF(f.first_order_date, c.signup_date) <= 30 THEN '8-30 days'
           WHEN DATEDIFF(f.first_order_date, c.signup_date) <= 90 THEN '31-90 days'
           ELSE '90+ days'
       END AS activation_bucket,
       COUNT(*) AS customers
FROM customers AS c
LEFT JOIN first_order AS f ON f.customer_id = c.customer_id
GROUP BY activation_bucket
ORDER BY MIN(COALESCE(DATEDIFF(f.first_order_date, c.signup_date), 99999));

-- --------------------------------------------------------------------
-- P-032 | Tutorial 6 | Professional | Payroll versus budget
-- Q: Assumption: salary is monthly, so annual payroll = 12 x the sum of salaries of ACTIVE employees. For each department show department_name, active_headcount, annual_payroll, annual_budget and payroll_pct_of_budget (1 decimal). Order by payroll_pct_of_budget DESC.
-- Why this works: A department with no active staff would disappear with an INNER JOIN; here every department has staff.
-- Common mistake: Mixing monthly salaries and an annual budget without converting units.
SELECT d.department_name,
       COUNT(*) AS active_headcount,
       12 * SUM(e.salary) AS annual_payroll,
       d.annual_budget,
       ROUND(100 * 12 * SUM(e.salary) / d.annual_budget, 1) AS payroll_pct_of_budget
FROM departments AS d
JOIN employees AS e ON e.department_id = d.department_id AND e.is_active = 1
GROUP BY d.department_id, d.department_name, d.annual_budget
ORDER BY payroll_pct_of_budget DESC;

-- --------------------------------------------------------------------
-- P-033 | Tutorial 11 | Professional | Salary deviation within department
-- Q: For active employees show the 10 largest absolute deviations from their department's average salary: employee_id, department_id, salary, dept_avg_salary (2 decimals) and deviation (salary - average, 2 decimals). Order by ABS(deviation) DESC, employee_id.
-- Why this works: Window averages avoid a self join to a grouped subquery.
-- Common mistake: Comparing against the company-wide average.
SELECT employee_id, department_id, salary,
       ROUND(AVG(salary) OVER (PARTITION BY department_id), 2) AS dept_avg_salary,
       ROUND(salary - AVG(salary) OVER (PARTITION BY department_id), 2) AS deviation
FROM employees
WHERE is_active = 1
ORDER BY ABS(salary - AVG(salary) OVER (PARTITION BY department_id)) DESC, employee_id
LIMIT 10;

-- --------------------------------------------------------------------
-- P-034 | Tutorial 6 | Professional | Store sales leaders
-- Q: For Completed 'Store' orders show the 5 employees with the highest net item revenue: employee_id, employee_name, orders (distinct) and revenue (2 decimals). Order by revenue DESC, employee_id.
-- Why this works: Only Store orders have a handling employee; other channels are NULL by design.
-- Common mistake: Using INNER JOIN on a nullable foreign key and expecting online orders to appear.
SELECT e.employee_id, CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS revenue
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN employees AS e ON e.employee_id = o.handled_by_employee_id
WHERE o.order_status = 'Completed' AND o.sales_channel = 'Store'
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY revenue DESC, e.employee_id
LIMIT 5;

-- --------------------------------------------------------------------
-- P-035 | Tutorial 7 | Professional | Quantity outliers
-- Q: Investigate outliers: list order lines whose quantity is more than 3 population standard deviations above the mean quantity of all lines: order_item_id, order_id, product_id, quantity, ordered by quantity DESC then order_item_id.
-- Why this works: Outliers may be errors, bulk corporate orders or fraud; the query only flags them for review.
-- Common mistake: Deleting outliers automatically without investigation.
SELECT oi.order_item_id, oi.order_id, oi.product_id, oi.quantity
FROM order_items AS oi
WHERE oi.quantity > (SELECT AVG(quantity) + 3 * STDDEV_POP(quantity) FROM order_items)
ORDER BY oi.quantity DESC, oi.order_item_id;

-- --------------------------------------------------------------------
-- P-036 | Tutorial 4 | Professional | Customer data-quality profile
-- Q: In one row profile customers: total_customers, missing_email, missing_birth_date, missing_phone, nonstandard_phone (starts with +880 or contains a hyphen), inactive_customers and missing_email_pct (1 decimal).
-- Why this works: A profile row is a standard first step before analysis or migration.
-- Common mistake: Running one query per check and losing a combined view.
SELECT COUNT(*) AS total_customers,
       SUM(email IS NULL) AS missing_email,
       SUM(birth_date IS NULL) AS missing_birth_date,
       SUM(phone IS NULL) AS missing_phone,
       SUM(phone LIKE '+880%' OR phone LIKE '%-%') AS nonstandard_phone,
       SUM(is_active = 0) AS inactive_customers,
       ROUND(100 * SUM(email IS NULL) / COUNT(*), 1) AS missing_email_pct
FROM customers;

-- --------------------------------------------------------------------
-- P-037 | Tutorial 10 | Professional | Integrity check suite
-- Q: Build a single result with check_name and issue_count (ordered by check_name) for these checks: (1) 'completed_or_returned_without_shipment', (2) 'pending_or_cancelled_with_shipment', (3) 'completed_without_paid_payment', (4) 'delivered_before_shipped', (5) 'order_before_signup' (order date earlier than the customer's signup_date), (6) 'products_missing_weight'.
-- Why this works: A zero count (order_before_signup) is a valid, reassuring result. Scheduling this query turns it into a monitor.
-- Common mistake: Using UNION, which would also drop a check that happened to return the same count as another.
SELECT 'completed_or_returned_without_shipment' AS check_name, COUNT(*) AS issue_count
FROM orders AS o
WHERE o.order_status IN ('Completed', 'Returned')
  AND NOT EXISTS (SELECT 1 FROM shipments AS s WHERE s.order_id = o.order_id)
UNION ALL
SELECT 'pending_or_cancelled_with_shipment', COUNT(*)
FROM orders AS o
WHERE o.order_status IN ('Pending', 'Cancelled')
  AND EXISTS (SELECT 1 FROM shipments AS s WHERE s.order_id = o.order_id)
UNION ALL
SELECT 'completed_without_paid_payment', COUNT(*)
FROM orders AS o
WHERE o.order_status = 'Completed'
  AND NOT EXISTS (SELECT 1 FROM payments AS p WHERE p.order_id = o.order_id AND p.payment_status = 'Paid')
UNION ALL
SELECT 'delivered_before_shipped', COUNT(*)
FROM shipments WHERE delivered_date IS NOT NULL AND delivered_date < shipped_date
UNION ALL
SELECT 'order_before_signup', COUNT(*)
FROM orders AS o JOIN customers AS c ON c.customer_id = o.customer_id
WHERE DATE(o.order_date) < c.signup_date
UNION ALL
SELECT 'products_missing_weight', COUNT(*) FROM products WHERE weight_kg IS NULL
ORDER BY check_name;

-- --------------------------------------------------------------------
-- P-038 | Tutorial 8 | Professional | Quarterly executive KPIs for 2025
-- Q: For each quarter of 2025 show quarter_label ('2025-Q1' ...), completed_orders, net_revenue, aov (net_revenue / completed_orders) and active_customers (distinct customers with a Completed order), money rounded to 2 decimals. Order by quarter_label.
-- Why this works: One consistent filter and grain keeps all KPIs comparable.
-- Common mistake: Using COUNT(*) after the item join and inflating orders and AOV.
SELECT CONCAT('2025-Q', QUARTER(o.order_date)) AS quarter_label,
       COUNT(DISTINCT o.order_id) AS completed_orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS net_revenue,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) / COUNT(DISTINCT o.order_id), 2) AS aov,
       COUNT(DISTINCT o.customer_id) AS active_customers
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
  AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
GROUP BY CONCAT('2025-Q', QUARTER(o.order_date))
ORDER BY quarter_label;

-- --------------------------------------------------------------------
-- P-039 | Tutorial 11 | Professional | Top 5 products of 2025
-- Q: Rank products by 2025 net revenue of Completed orders using RANK. Show the top 5: revenue_rank, product_name, revenue (2 decimals) and share_pct (1 decimal) of total 2025 Completed revenue. Order by rank, product_name.
-- Why this works: If the share were computed after the filter, the denominator would only cover the five products.
-- Common mistake: Filtering to the top 5 in the same query level as the share calculation.
WITH product_revenue AS (
    SELECT p.product_name,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS revenue
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    JOIN products AS p ON p.product_id = oi.product_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
    GROUP BY p.product_id, p.product_name
),
ranked AS (
    SELECT product_name, revenue,
           RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
           100 * revenue / SUM(revenue) OVER () AS share_pct
    FROM product_revenue
)
SELECT revenue_rank, product_name, ROUND(revenue, 2) AS revenue, ROUND(share_pct, 1) AS share_pct
FROM ranked
WHERE revenue_rank <= 5
ORDER BY revenue_rank, product_name;

-- --------------------------------------------------------------------
-- P-040 | Tutorial 8 | Professional | Top-customer concentration in 2025
-- Q: What share of 2025 Completed net revenue came from the 10 highest-spending customers of 2025? Return top10_revenue, total_revenue and top10_share_pct (1 decimal), all money rounded to 2 decimals.
-- Why this works: A high concentration indicates dependence on a few customers.
-- Common mistake: Summing the top 10 order lines instead of top 10 customers.
WITH spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) AS spend
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
      AND o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
    GROUP BY o.customer_id
),
top10 AS (SELECT spend FROM spend ORDER BY spend DESC LIMIT 10)
SELECT ROUND((SELECT SUM(spend) FROM top10), 2) AS top10_revenue,
       ROUND((SELECT SUM(spend) FROM spend), 2) AS total_revenue,
       ROUND(100 * (SELECT SUM(spend) FROM top10) / (SELECT SUM(spend) FROM spend), 1) AS top10_share_pct;


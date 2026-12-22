-- =====================================================================
-- Smartphone Market & Pricing Analysis - SQL Queries
-- Database : SQLite (data/smartphone.db)
-- Table    : smartphones  (created from data/smartphone_features.csv)
--
-- How to use:
--   Notebook 05_sql_analysis.ipynb reads this file and runs every query.
--   Each query starts with a title line (query number, colon, short title).
--   You can also run these queries in any SQLite tool (DB Browser, VS Code SQLite).
-- =====================================================================


-- Query 01: Market overview (total phones, average, lowest and highest price)
SELECT
    COUNT(*)                   AS total_phones,
    COUNT(DISTINCT brand)      AS total_brands,
    ROUND(AVG(price), 0)       AS avg_price,
    MIN(price)                 AS min_price,
    MAX(price)                 AS max_price
FROM smartphones;


-- Query 02: Top 10 brands by number of phones (with average price)
SELECT
    brand,
    COUNT(*)               AS total_phones,
    ROUND(AVG(price), 0)   AS avg_price,
    MIN(price)             AS min_price,
    MAX(price)             AS max_price
FROM smartphones
GROUP BY brand
ORDER BY total_phones DESC
LIMIT 10;


-- Query 03: Price segment summary (count, share and average rating)
SELECT
    price_segment,
    COUNT(*)                                              AS total_phones,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM smartphones), 1) AS share_percent,
    ROUND(AVG(CASE WHEN rating_missing = 0 THEN rating END), 1)     AS avg_rating
FROM smartphones
GROUP BY price_segment
ORDER BY MIN(price);


-- Query 04: 5G vs non-5G phones
SELECT
    CASE WHEN is_5g = 1 THEN '5G' ELSE 'Non-5G' END AS network,
    COUNT(*)                AS total_phones,
    ROUND(AVG(price), 0)    AS avg_price,
    ROUND(AVG(ram_gb), 1)   AS avg_ram_gb,
    ROUND(AVG(battery_mah), 0) AS avg_battery_mah
FROM smartphones
GROUP BY is_5g;


-- Query 05: Average price and specs by RAM size
SELECT
    ram_gb,
    COUNT(*)                     AS total_phones,
    ROUND(AVG(price), 0)         AS avg_price,
    ROUND(AVG(storage_gb), 0)    AS avg_storage_gb
FROM smartphones
GROUP BY ram_gb
HAVING COUNT(*) >= 5
ORDER BY ram_gb;


-- Query 06: Top 10 most expensive phones
SELECT
    model, brand, price, ram_gb, storage_gb, processor_brand
FROM smartphones
ORDER BY price DESC
LIMIT 10;


-- Query 07: Top 10 best value phones (most spec points per Rs 10,000) among phones above Rs 10,000
SELECT
    model, brand, price, spec_score, value_score
FROM smartphones
WHERE price >= 10000
ORDER BY value_score DESC
LIMIT 10;


-- Query 08: 5G share by brand (brands with at least 15 phones)
SELECT
    brand,
    COUNT(*)                                   AS total_phones,
    SUM(is_5g)                                 AS phones_with_5g,
    ROUND(SUM(is_5g) * 100.0 / COUNT(*), 1)    AS share_5g_percent
FROM smartphones
GROUP BY brand
HAVING COUNT(*) >= 15
ORDER BY share_5g_percent DESC;


-- Query 09: Operating system summary
SELECT
    os_name,
    COUNT(*)               AS total_phones,
    ROUND(AVG(price), 0)   AS avg_price,
    ROUND(AVG(os_version), 1) AS avg_os_version
FROM smartphones
GROUP BY os_name
ORDER BY total_phones DESC;


-- Query 10: Processor brand summary
SELECT
    processor_brand,
    COUNT(*)                   AS total_phones,
    ROUND(AVG(price), 0)       AS avg_price,
    ROUND(AVG(clock_speed_ghz), 2) AS avg_clock_ghz
FROM smartphones
GROUP BY processor_brand
ORDER BY total_phones DESC;


-- Query 11: Battery group vs price and fast charging
SELECT
    battery_group,
    COUNT(*)                          AS total_phones,
    ROUND(AVG(price), 0)              AS avg_price,
    ROUND(AVG(fast_charging_watt), 1) AS avg_charging_watt
FROM smartphones
GROUP BY battery_group
ORDER BY MIN(battery_mah);


-- Query 12: Refresh rate group vs price
SELECT
    refresh_group,
    COUNT(*)               AS total_phones,
    ROUND(AVG(price), 0)   AS avg_price
FROM smartphones
GROUP BY refresh_group
ORDER BY MIN(refresh_rate_hz);


-- Query 13: Brands whose average price is above the overall average price (uses a CTE)
WITH brand_avg AS (
    SELECT brand, COUNT(*) AS total_phones, AVG(price) AS avg_price
    FROM smartphones
    GROUP BY brand
    HAVING COUNT(*) >= 10
)
SELECT
    brand,
    total_phones,
    ROUND(avg_price, 0) AS avg_price
FROM brand_avg
WHERE avg_price > (SELECT AVG(price) FROM smartphones)
ORDER BY avg_price DESC;


-- Query 14: Most expensive phone of each brand (uses a window function)
SELECT brand, model, price
FROM (
    SELECT
        brand, model, price,
        ROW_NUMBER() OVER (PARTITION BY brand ORDER BY price DESC) AS price_rank,
        COUNT(*)     OVER (PARTITION BY brand)                      AS brand_total
    FROM smartphones
)
WHERE price_rank = 1 AND brand_total >= 15
ORDER BY price DESC;


-- Query 15: Price segment by brand (how many phones each brand has in every segment)
SELECT
    brand,
    SUM(CASE WHEN price_segment = 'Budget (<10k)'       THEN 1 ELSE 0 END) AS budget,
    SUM(CASE WHEN price_segment = 'Lower Mid (10-20k)'  THEN 1 ELSE 0 END) AS lower_mid,
    SUM(CASE WHEN price_segment = 'Mid (20-35k)'        THEN 1 ELSE 0 END) AS mid,
    SUM(CASE WHEN price_segment = 'Premium (35-60k)'    THEN 1 ELSE 0 END) AS premium,
    SUM(CASE WHEN price_segment = 'Flagship (60k+)'     THEN 1 ELSE 0 END) AS flagship,
    COUNT(*) AS total_phones
FROM smartphones
GROUP BY brand
HAVING COUNT(*) >= 30
ORDER BY total_phones DESC;

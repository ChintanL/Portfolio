-- Retail Sales & Inventory Performance: sample analytical SQL

-- 1. Monthly revenue and gross margin by region
SELECT
    d.calendar_year,
    d.calendar_month,
    s.region,
    SUM(f.sales_amount) AS revenue,
    SUM(f.sales_amount - f.cost_amount) AS gross_margin,
    SAFE_DIVIDE(SUM(f.sales_amount - f.cost_amount), SUM(f.sales_amount)) AS gross_margin_pct
FROM fact_sales f
JOIN dim_date d ON d.date_key = f.date_key
JOIN dim_store s ON s.store_key = f.store_key
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- 2. Product performance: revenue, margin, and growth
WITH product_summary AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(CASE WHEN d.calendar_year = 2025 THEN f.sales_amount ELSE 0 END) AS revenue_2025,
        SUM(CASE WHEN d.calendar_year = 2024 THEN f.sales_amount ELSE 0 END) AS revenue_2024,
        SUM(f.sales_amount - f.cost_amount) AS gross_margin
    FROM fact_sales f
    JOIN dim_product p ON p.product_key = f.product_key
    JOIN dim_date d ON d.date_key = f.date_key
    GROUP BY 1, 2, 3
)
SELECT
    *,
    revenue_2025 - revenue_2024 AS revenue_change,
    SAFE_DIVIDE(revenue_2025 - revenue_2024, revenue_2024) AS revenue_growth_pct
FROM product_summary
ORDER BY revenue_2025 DESC;

-- 3. Inventory health and stockout risk
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(i.units_on_hand) AS units_on_hand,
    AVG(f.daily_units_sold) AS avg_daily_units_sold,
    SAFE_DIVIDE(SUM(i.units_on_hand), NULLIF(AVG(f.daily_units_sold), 0)) AS days_of_supply,
    CASE
        WHEN SAFE_DIVIDE(SUM(i.units_on_hand), NULLIF(AVG(f.daily_units_sold), 0)) < 14 THEN 'High stockout risk'
        WHEN SAFE_DIVIDE(SUM(i.units_on_hand), NULLIF(AVG(f.daily_units_sold), 0)) > 90 THEN 'Excess inventory'
        ELSE 'Healthy'
    END AS inventory_status
FROM fact_inventory i
JOIN dim_product p ON p.product_key = i.product_key
JOIN fact_daily_sales f ON f.product_key = i.product_key
GROUP BY 1, 2, 3;

-- 4. Contact-centre service-level performance by vendor and interval
SELECT
    c.vendor_name,
    c.queue_name,
    d.hour_of_day,
    COUNT(*) AS contacts,
    SUM(CASE WHEN c.answered_within_target = 1 THEN 1 ELSE 0 END) AS contacts_answered_within_target,
    SAFE_DIVIDE(SUM(CASE WHEN c.answered_within_target = 1 THEN 1 ELSE 0 END), COUNT(*)) AS service_level,
    AVG(c.speed_of_answer_seconds) AS avg_speed_of_answer_seconds,
    AVG(c.handle_time_seconds) AS avg_handle_time_seconds
FROM fact_contact c
JOIN dim_date d ON d.date_key = c.date_key
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- 5. Territory and customer growth segmentation
WITH customer_performance AS (
    SELECT
        t.territory_name,
        c.customer_id,
        c.customer_name,
        SUM(CASE WHEN d.calendar_year = 2025 THEN f.sales_amount ELSE 0 END) AS revenue_2025,
        SUM(CASE WHEN d.calendar_year = 2024 THEN f.sales_amount ELSE 0 END) AS revenue_2024
    FROM fact_sales f
    JOIN dim_customer c ON c.customer_key = f.customer_key
    JOIN dim_territory t ON t.territory_key = f.territory_key
    JOIN dim_date d ON d.date_key = f.date_key
    GROUP BY 1, 2, 3
)
SELECT
    *,
    revenue_2025 - revenue_2024 AS revenue_change,
    CASE
        WHEN revenue_2024 = 0 THEN 'New customer'
        WHEN revenue_2025 > revenue_2024 * 1.10 THEN 'Growth customer'
        WHEN revenue_2025 < revenue_2024 * 0.90 THEN 'At-risk customer'
        ELSE 'Stable customer'
    END AS customer_segment
FROM customer_performance;

-- Portfolio SQL Examples: Chintan Rajesh Lodaya
-- These queries demonstrate reporting, KPI development, data quality, and operational analysis.

-- 1. Monthly operational KPI performance
SELECT
    report_date,
    business_unit,
    COUNT(*) AS total_records,
    AVG(processing_time_minutes) AS avg_processing_time,
    SUM(CASE WHEN sla_met = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS sla_compliance_pct
FROM operational_metrics
GROUP BY report_date, business_unit
ORDER BY report_date DESC;

-- 2. Inventory accuracy and safety-stock analysis
SELECT
    item_id,
    item_name,
    SUM(units_on_hand) AS current_inventory,
    AVG(daily_usage) AS avg_daily_usage,
    SAFE_DIVIDE(SUM(units_on_hand), NULLIF(AVG(daily_usage), 0)) AS days_of_supply,
    CASE
        WHEN SAFE_DIVIDE(SUM(units_on_hand), NULLIF(AVG(daily_usage), 0)) < 14 THEN 'High stockout risk'
        WHEN SAFE_DIVIDE(SUM(units_on_hand), NULLIF(AVG(daily_usage), 0)) > 90 THEN 'Excess inventory'
        ELSE 'Healthy'
    END AS inventory_status
FROM inventory_snapshot
GROUP BY item_id, item_name;

-- 3. Incident resolution performance by priority
SELECT
    priority,
    COUNT(*) AS total_incidents,
    AVG(resolution_time_hours) AS avg_resolution_time,
    SUM(CASE WHEN resolved_within_sla = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS sla_compliance_pct
FROM incident_data
GROUP BY priority
ORDER BY avg_resolution_time;

-- 4. Data-quality validation for customer records
SELECT
    record_type,
    COUNT(*) AS total_records,
    SUM(CASE WHEN customer_name IS NULL OR customer_name = '' THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN account_status IS NULL THEN 1 ELSE 0 END) AS missing_status,
    SUM(CASE WHEN validation_flag = 'Failed' THEN 1 ELSE 0 END) AS failed_validations
FROM customer_account_records
GROUP BY record_type;

-- 5. UAT test coverage summary
SELECT
    test_module,
    COUNT(*) AS total_test_cases,
    SUM(CASE WHEN test_status = 'Passed' THEN 1 ELSE 0 END) AS passed_tests,
    SUM(CASE WHEN test_status = 'Failed' THEN 1 ELSE 0 END) AS failed_tests,
    SUM(CASE WHEN test_status = 'Passed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS pass_rate_pct
FROM uat_test_results
GROUP BY test_module
ORDER BY pass_rate_pct;

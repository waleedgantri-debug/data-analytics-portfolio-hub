-- =============================================================================
-- Customer Cohort Retention Analysis Pipeline
-- Author: Waleed Algantri (Google Certified Data Analyst)
-- Engine: PostgreSQL 14+
-- =============================================================================

WITH user_first_purchase AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY user_id
),

user_activities AS (
    SELECT
        o.user_id,
        DATE_TRUNC('month', o.order_date) AS activity_month,
        o.order_amount
    FROM orders o
    WHERE o.status = 'completed'
),

cohort_activity AS (
    SELECT
        u.cohort_month,
        a.activity_month,
        (EXTRACT(YEAR FROM a.activity_month) - EXTRACT(YEAR FROM u.cohort_month)) * 12 +
        (EXTRACT(MONTH FROM a.activity_month) - EXTRACT(MONTH FROM u.cohort_month)) AS month_number,
        COUNT(DISTINCT a.user_id) AS active_users,
        SUM(a.order_amount) AS total_revenue
    FROM user_first_purchase u
    JOIN user_activities a ON u.user_id = a.user_id
    GROUP BY u.cohort_month, a.activity_month
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM user_first_purchase
    GROUP BY cohort_month
)

SELECT
    ca.cohort_month,
    cs.cohort_size,
    ca.month_number,
    ca.active_users,
    ROUND((ca.active_users::DECIMAL / cs.cohort_size) * 100, 2) AS retention_rate_percentage,
    ca.total_revenue
FROM cohort_activity ca
JOIN cohort_sizes cs ON ca.cohort_month = cs.cohort_month
ORDER BY ca.cohort_month, ca.month_number;

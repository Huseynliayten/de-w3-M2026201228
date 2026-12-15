WITH branch_monthly AS (
    SELECT
        d.year,
        d.month,
        d.month_name,
        b.branch_name,
        COUNT(f.event_id) AS event_count,
        SUM(f.quantity) AS total_quantity,
        ROUND(SUM(f.total_amount), 2) AS total_revenue
    FROM fact_events f
    JOIN dim_date d ON f.date_key = d.date_key
    JOIN dim_branch b ON f.branch_key = b.branch_key
    GROUP BY
        d.year,
        d.month,
        d.month_name,
        b.branch_name
)
SELECT
    year,
    month,
    month_name,
    branch_name,
    event_count,
    total_quantity,
    total_revenue
FROM branch_monthly
ORDER BY
    year,
    month,
    branch_name;

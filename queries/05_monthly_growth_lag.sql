WITH monthly_rev AS (
    SELECT
        d.year,
        d.month,
        d.month_name,
        b.branch_name,
        ROUND(SUM(f.total_amount), 2) AS total_revenue
    FROM fact_events f
    JOIN dim_date d ON f.date_key = d.date_key
    JOIN dim_branch b ON f.branch_key = b.branch_key
    GROUP BY
        d.year,
        d.month,
        d.month_name,
        b.branch_name
),
with_prev AS (
    SELECT
        year,
        month,
        month_name,
        branch_name,
        total_revenue,
        LAG(total_revenue) OVER (
            PARTITION BY branch_name
            ORDER BY year, month
        ) AS prev_month_revenue
    FROM monthly_rev
)
SELECT
    year,
    month,
    month_name,
    branch_name,
    total_revenue,
    prev_month_revenue,
    CASE
        WHEN prev_month_revenue IS NULL OR prev_month_revenue = 0 THEN NULL
        ELSE ROUND(((total_revenue - prev_month_revenue) / prev_month_revenue) * 100.0, 2)
    END AS mom_growth_pct
FROM with_prev
ORDER BY
    branch_name,
    year,
    month;

WITH monthly_item_rev AS (
    SELECT
        d.year,
        d.month,
        d.month_name,
        i.item_id,
        i.title,
        i.category,
        SUM(f.quantity) AS total_quantity,
        ROUND(SUM(f.total_amount), 2) AS total_revenue
    FROM fact_events f
    JOIN dim_date d ON f.date_key = d.date_key
    JOIN dim_items i ON f.item_key = i.item_key
    GROUP BY
        d.year,
        d.month,
        d.month_name,
        i.item_id,
        i.title,
        i.category
),
ranked_items AS (
    SELECT
        year,
        month,
        month_name,
        item_id,
        title,
        category,
        total_quantity,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY year, month
            ORDER BY total_revenue DESC, item_id ASC
        ) AS month_rank
    FROM monthly_item_rev
)
SELECT
    year,
    month,
    month_name,
    month_rank,
    item_id,
    title,
    category,
    total_quantity,
    total_revenue
FROM ranked_items
WHERE month_rank <= 3
ORDER BY
    year,
    month,
    month_rank,
    item_id;

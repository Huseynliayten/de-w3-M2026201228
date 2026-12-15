WITH item_rev AS (
    SELECT
        i.category,
        i.item_id,
        i.title,
        SUM(f.quantity) AS total_quantity,
        ROUND(SUM(f.total_amount), 2) AS total_revenue
    FROM fact_events f
    JOIN dim_items i ON f.item_key = i.item_key
    GROUP BY
        i.category,
        i.item_id,
        i.title
)
SELECT
    category,
    item_id,
    title,
    total_quantity,
    total_revenue,
    DENSE_RANK() OVER (
        PARTITION BY category
        ORDER BY total_revenue DESC, item_id ASC
    ) AS revenue_rank
FROM item_rev
QUALIFY revenue_rank <= 3
ORDER BY
    category,
    revenue_rank,
    item_id;

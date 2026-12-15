WITH scd2_rev AS (
    SELECT
        b.branch_name,
        ROUND(SUM(f.total_amount), 2) AS scd2_revenue
    FROM fact_events f
    JOIN dim_branch b ON f.branch_key = b.branch_key
    GROUP BY b.branch_name
),
current_person_branch AS (
    SELECT DISTINCT
        person_id,
        branch AS current_branch
    FROM dim_people
    WHERE is_current = TRUE
),
scd1_rev AS (
    SELECT
        cpb.current_branch AS branch_name,
        ROUND(SUM(f.total_amount), 2) AS scd1_revenue
    FROM fact_events f
    JOIN dim_people p ON f.person_key = p.person_key
    JOIN current_person_branch cpb ON p.person_id = cpb.person_id
    GROUP BY cpb.current_branch
)
SELECT
    COALESCE(s2.branch_name, s1.branch_name) AS branch_name,
    COALESCE(s2.scd2_revenue, 0.00) AS scd2_revenue,
    COALESCE(s1.scd1_revenue, 0.00) AS scd1_revenue,
    ROUND(COALESCE(s2.scd2_revenue, 0.00) - COALESCE(s1.scd1_revenue, 0.00), 2) AS diff_scd2_minus_scd1
FROM scd2_rev s2
FULL OUTER JOIN scd1_rev s1 ON s2.branch_name = s1.branch_name
ORDER BY branch_name;

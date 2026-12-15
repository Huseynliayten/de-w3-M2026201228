WITH change_counts AS (
    SELECT
        person_id,
        COUNT(*) AS version_count
    FROM dim_people
    GROUP BY person_id
),
max_changes AS (
    SELECT MAX(version_count) AS max_ver
    FROM change_counts
),
top_changed_people AS (
    SELECT cc.person_id
    FROM change_counts cc
    CROSS JOIN max_changes mc
    WHERE cc.version_count = mc.max_ver
)
SELECT
    p.person_id,
    p.name,
    p.person_key,
    p.branch,
    p.plan,
    p.valid_from,
    p.valid_to,
    p.is_current,
    COUNT(f.event_id) AS event_count,
    COALESCE(ROUND(SUM(f.total_amount), 2), 0.00) AS total_revenue
FROM dim_people p
JOIN top_changed_people tcp ON p.person_id = tcp.person_id
LEFT JOIN fact_events f ON p.person_key = f.person_key
GROUP BY
    p.person_id,
    p.name,
    p.person_key,
    p.branch,
    p.plan,
    p.valid_from,
    p.valid_to,
    p.is_current
ORDER BY
    p.person_id,
    p.valid_from;

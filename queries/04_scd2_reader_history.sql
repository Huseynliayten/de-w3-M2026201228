WITH changed_people AS (
    SELECT DISTINCT person_id
    FROM dim_people
    GROUP BY person_id
    HAVING COUNT(*) > 1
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
    COUNT(f.event_id) AS events_in_version,
    COALESCE(ROUND(SUM(f.total_amount), 2), 0.00) AS revenue_in_version
FROM dim_people p
JOIN changed_people cp ON p.person_id = cp.person_id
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

-- Week 1 SQL analysis for SQLite.
-- Load the approved local CSV into a `tickets` table before running these queries.
-- Example (SQLite CLI): .mode csv, .import --skip 1 data/raw/IT_Support_Tickets.csv tickets
-- Keep tickets.db local and untracked; see the .gitignore.

-- Small lookup used to provide a stable ordering for priority comparisons.
DROP TABLE IF EXISTS priority_lookup;
CREATE TABLE priority_lookup (
    priority TEXT PRIMARY KEY,
    sort_order INTEGER NOT NULL
);
INSERT INTO priority_lookup(priority, sort_order) VALUES
    ('Urgent', 1), ('High', 2), ('Medium', 3), ('Low', 4);

-- Full-data volume by category, assigned team (department proxy), and priority.
SELECT category, assigned_team, priority, COUNT(*) AS ticket_count
FROM tickets
GROUP BY category, assigned_team, priority
ORDER BY ticket_count DESC, category, assigned_team;

-- Full-data volume by month and month-on-month change (window function: LAG).
WITH monthly AS (
    SELECT strftime('%Y-%m', created_at) AS month,
           COUNT(*) AS ticket_count
    FROM tickets
    WHERE created_at IS NOT NULL AND datetime(created_at) IS NOT NULL
    GROUP BY strftime('%Y-%m', created_at)
)
SELECT month,
       ticket_count,
       ticket_count - LAG(ticket_count) OVER (ORDER BY month) AS change_vs_previous_month
FROM monthly
ORDER BY month;

-- Resolution time by priority. Excludes missing or reversed timestamps.
SELECT priority,
       COUNT(*) AS valid_resolved_tickets,
       ROUND(AVG((julianday(resolved_at) - julianday(created_at)) * 24.0), 2) AS mean_wallclock_hours
FROM tickets
WHERE created_at IS NOT NULL
  AND resolved_at IS NOT NULL
  AND datetime(created_at) IS NOT NULL
  AND datetime(resolved_at) IS NOT NULL
  AND julianday(resolved_at) >= julianday(created_at)
GROUP BY priority
ORDER BY CASE priority WHEN 'Urgent' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 WHEN 'Low' THEN 4 ELSE 99 END;

-- Join to the lookup and rank support teams within each priority (JOIN + aggregation + window function).
WITH team_volume AS (
    SELECT t.priority,
           t.assigned_team,
           p.sort_order,
           COUNT(*) AS ticket_count
    FROM tickets AS t
    INNER JOIN priority_lookup AS p ON p.priority = t.priority
    GROUP BY t.priority, t.assigned_team, p.sort_order
)
SELECT priority,
       assigned_team,
       ticket_count,
       RANK() OVER (PARTITION BY priority ORDER BY ticket_count DESC) AS rank_within_priority
FROM team_volume
ORDER BY sort_order, rank_within_priority, assigned_team;

-- Audit: missing and earlier-than-created timestamps, before trusting duration statistics.
SELECT COUNT(*) AS total_tickets,
       SUM(CASE WHEN resolved_at IS NULL OR trim(resolved_at) = '' THEN 1 ELSE 0 END) AS missing_resolved_at,
       SUM(CASE WHEN created_at IS NOT NULL AND resolved_at IS NOT NULL
                     AND datetime(created_at) IS NOT NULL AND datetime(resolved_at) IS NOT NULL
                     AND julianday(resolved_at) < julianday(created_at) THEN 1 ELSE 0 END) AS resolved_before_created
FROM tickets;

-- Label consistency: each issue_type_id should map consistently to one category.
SELECT issue_type_id,
       COUNT(DISTINCT category) AS category_count,
       GROUP_CONCAT(DISTINCT category) AS observed_categories,
       COUNT(*) AS ticket_count
FROM tickets
GROUP BY issue_type_id
HAVING COUNT(DISTINCT category) > 1
ORDER BY ticket_count DESC;

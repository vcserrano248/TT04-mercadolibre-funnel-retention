-- ============================================================
-- PROJECT 4: Funnel & Retention Analysis — MercadoLibre
-- FILE 04: User Retention — by Country and by Cohort
-- ============================================================
-- Purpose: Measure how well MercadoLibre retains users over
--          time, at D7 / D14 / D21 / D28 post-signup.
--          Analysed in two cuts: by country and by monthly cohort.
-- Source:  mercadolibre_retention
-- Period:  signups 2025-01-01 → 2025-06-01
--          activity window 2025-01-01 → 2025-08-31
-- ============================================================


-- ------------------------------------------------------------
-- 4.1  Retention rates by country (D7 / D14 / D21 / D28)
-- ------------------------------------------------------------
-- Logic:
--   - "Active at D7" = user was active (active = 1) on at least
--     one day where day_after_signup >= 7.
--   - Denominator = all distinct users in that country
--     (regardless of activity status).
--   - Using COUNT DISTINCT CASE WHEN avoids a self-join and
--     keeps the query in a single pass over the table.

WITH base AS (
    SELECT
        country,
        -- Cumulative active users at each milestone
        COUNT(DISTINCT CASE WHEN day_after_signup >= 7  AND active = 1 THEN user_id END) AS users_d7,
        COUNT(DISTINCT CASE WHEN day_after_signup >= 14 AND active = 1 THEN user_id END) AS users_d14,
        COUNT(DISTINCT CASE WHEN day_after_signup >= 21 AND active = 1 THEN user_id END) AS users_d21,
        COUNT(DISTINCT CASE WHEN day_after_signup >= 28 AND active = 1 THEN user_id END) AS users_d28,
        COUNT(DISTINCT user_id) AS all_users
    FROM mercadolibre_retention
    WHERE activity_date BETWEEN '2025-01-01' AND '2025-08-31'
    GROUP BY country
)

SELECT
    country,
    ROUND(users_d7  * 100.0 / NULLIF(all_users, 0), 1) AS retention_d7_pct,
    ROUND(users_d14 * 100.0 / NULLIF(all_users, 0), 1) AS retention_d14_pct,
    ROUND(users_d21 * 100.0 / NULLIF(all_users, 0), 1) AS retention_d21_pct,
    ROUND(users_d28 * 100.0 / NULLIF(all_users, 0), 1) AS retention_d28_pct
FROM base
ORDER BY retention_d28_pct DESC;


-- ------------------------------------------------------------
-- 4.2  Assign each user to a monthly cohort
-- ------------------------------------------------------------
-- A cohort = the calendar month a user first signed up.
-- MIN(signup_date) handles edge cases where a user appears
-- with multiple signup records — we always take the earliest.
-- DATE_TRUNC truncates to the first day of the month;
-- TO_CHAR formats as 'YYYY-MM' for readable cohort labels.
--
-- (Validation query — LIMIT 5 for sanity check)

SELECT
    user_id,
    MIN(signup_date) AS signup_date,
    TO_CHAR(DATE_TRUNC('month', MIN(signup_date::date)), 'YYYY-MM') AS cohort
FROM mercadolibre_retention
GROUP BY user_id
LIMIT 5;


-- ------------------------------------------------------------
-- 4.3  Retention rates by monthly cohort (D7 / D14 / D21 / D28)
-- ------------------------------------------------------------
-- Two CTEs:
--   cohort  → assigns each user to their signup month.
--   activity → joins cohort labels back to the retention table
--              and applies the activity_date filter.
--
-- Final SELECT reuses the same COUNT DISTINCT CASE WHEN pattern
-- from query 4.1, now grouped by cohort instead of country.
--
-- What to look for:
--   - A cohort with D7 significantly below others → onboarding issue
--     during that month (promotion ended, UX change, etc.).
--   - Steep drop between D7 and D14 → users are not forming habits.
--   - Cohort with anomalously low retention across ALL periods
--     (e.g., August 2025 in this dataset) → investigate external
--     cause (seasonality, product outage, campaign change).

WITH cohort AS (
    SELECT
        user_id,
        TO_CHAR(DATE_TRUNC('month', MIN(signup_date)), 'YYYY-MM') AS cohort
    FROM mercadolibre_retention
    GROUP BY user_id
),
activity AS (
    -- Join retention events with cohort labels; apply date filter
    SELECT
        r.user_id,
        c.cohort,
        r.day_after_signup,
        r.active
    FROM mercadolibre_retention r
    LEFT JOIN cohort c ON r.user_id = c.user_id
    WHERE r.activity_date BETWEEN '2025-01-01' AND '2025-08-31'
)

SELECT
    cohort,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN day_after_signup >= 7  AND active = 1 THEN user_id END)
               / NULLIF(COUNT(DISTINCT user_id), 0), 1) AS retention_d7_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN day_after_signup >= 14 AND active = 1 THEN user_id END)
               / NULLIF(COUNT(DISTINCT user_id), 0), 1) AS retention_d14_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN day_after_signup >= 21 AND active = 1 THEN user_id END)
               / NULLIF(COUNT(DISTINCT user_id), 0), 1) AS retention_d21_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN day_after_signup >= 28 AND active = 1 THEN user_id END)
               / NULLIF(COUNT(DISTINCT user_id), 0), 1) AS retention_d28_pct
FROM activity
GROUP BY cohort
ORDER BY cohort;

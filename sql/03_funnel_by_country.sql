-- ============================================================
-- PROJECT 4: Funnel & Retention Analysis — MercadoLibre
-- FILE 03: Conversion Funnel — Segmented by Country
-- ============================================================
-- Purpose: Replicate the general funnel (file 02) broken down
--          by country to detect geographic patterns in drop-off.
-- Period:  2025-01-01 → 2025-08-31
-- Output:  One row per country, ordered by purchase conversion.
-- ============================================================


-- ------------------------------------------------------------
-- 3.1  Funnel counts and conversion rates by country
-- ------------------------------------------------------------
-- Key difference from file 02:
--   - Each CTE now selects (user_id, country).
--   - LEFT JOINs match on BOTH user_id AND country to avoid
--     cross-country contamination.
--   - GROUP BY fv.country isolates each market.
--
-- Reading the output:
--   - Highest conversion_purchase = most efficient market end-to-end.
--   - Large gap between conversion_select_item and
--     conversion_add_to_cart = intent problem (browsing but not buying).
--   - Large gap between conversion_begin_checkout and
--     conversion_purchase = checkout friction (UX or payment issue).

WITH
first_visits AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'first_visit'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
select_item AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name IN ('select_item', 'select_promotion')
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_to_cart AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'add_to_cart'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
begin_checkout AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'begin_checkout'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_shipping_info AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'add_shipping_info'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_payment_info AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'add_payment_info'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
purchase AS (
    SELECT DISTINCT user_id, country
    FROM mercadolibre_funnel
    WHERE event_name = 'purchase'
      AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
funnel_counts AS (
    SELECT
        fv.country,
        COUNT(DISTINCT fv.user_id)   AS usuarios_first_visit,
        COUNT(DISTINCT si.user_id)   AS usuarios_select_item,
        COUNT(DISTINCT a.user_id)    AS usuarios_add_to_cart,
        COUNT(DISTINCT bc.user_id)   AS usuarios_begin_checkout,
        COUNT(DISTINCT asi.user_id)  AS usuarios_add_shipping_info,
        COUNT(DISTINCT api.user_id)  AS usuarios_add_payment_info,
        COUNT(DISTINCT p.user_id)    AS usuarios_purchase
    FROM first_visits fv
    LEFT JOIN select_item     si  ON fv.user_id = si.user_id  AND fv.country = si.country
    LEFT JOIN add_to_cart     a   ON fv.user_id = a.user_id   AND fv.country = a.country
    LEFT JOIN begin_checkout  bc  ON fv.user_id = bc.user_id  AND fv.country = bc.country
    LEFT JOIN add_shipping_info asi ON fv.user_id = asi.user_id AND fv.country = asi.country
    LEFT JOIN add_payment_info  api ON fv.user_id = api.user_id AND fv.country = api.country
    LEFT JOIN purchase          p   ON fv.user_id = p.user_id   AND fv.country = p.country
    GROUP BY fv.country
)

SELECT
    country,
    usuarios_first_visit,
    ROUND(usuarios_select_item       * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_select_item,
    ROUND(usuarios_add_to_cart       * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_add_to_cart,
    ROUND(usuarios_begin_checkout    * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_begin_checkout,
    ROUND(usuarios_add_shipping_info * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_add_shipping_info,
    ROUND(usuarios_add_payment_info  * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_add_payment_info,
    ROUND(usuarios_purchase          * 100.0 / NULLIF(usuarios_first_visit, 0), 2) AS conversion_purchase
FROM funnel_counts
ORDER BY conversion_purchase DESC;

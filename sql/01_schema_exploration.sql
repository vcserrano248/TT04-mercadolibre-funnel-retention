-- ============================================================
-- PROJECT 4: Funnel & Retention Analysis — MercadoLibre
-- FILE 01: Schema Exploration
-- ============================================================
-- Purpose: Familiarize with table structures and confirm
--          the event sequence before writing analysis queries.
-- Tables:  mercadolibre_funnel, mercadolibre_retention
-- ============================================================


-- ------------------------------------------------------------
-- 1.1  Preview: mercadolibre_funnel
-- ------------------------------------------------------------
-- Each row = one user event during the purchase journey.
-- Key columns: user_id, session_id, event_name, event_date,
--              country, device_category, platform, price.

SELECT *
FROM mercadolibre_funnel
LIMIT 5;


-- ------------------------------------------------------------
-- 1.2  Preview: mercadolibre_retention
-- ------------------------------------------------------------
-- Each row = one user on one activity_date, with a binary
-- active flag and a day_after_signup counter.
-- Key columns: user_id, signup_date, country, day_after_signup,
--              activity_date, active.

SELECT *
FROM mercadolibre_retention
LIMIT 5;


-- ------------------------------------------------------------
-- 1.3  Distinct event types (funnel sequence validation)
-- ------------------------------------------------------------
-- Confirms the 7-stage macro journey is present in the data:
-- first_visit → select_item/select_promotion → add_to_cart
-- → begin_checkout → add_shipping_info → add_payment_info
-- → purchase

SELECT DISTINCT event_name
FROM mercadolibre_funnel
ORDER BY event_name;

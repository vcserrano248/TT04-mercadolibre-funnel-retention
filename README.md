# Funnel & Retention Analysis — MercadoLibre

**Role:** Data Analyst — Growth & Retention Team  
**Tools:** SQL (PostgreSQL) · Excel  
**Period analysed:** January – August 2025  

---

## Business Context

The product director posed two questions:

> *"At which stage of the purchase journey are we losing users — and how well are we retaining them over time?"*

This project answers both using two complementary lenses:
- **Funnel analysis** — where users drop off across the 7-step purchase journey, both overall and by country.
- **Cohort retention** — how many users return at D7, D14, D21 and D28 after signup, segmented by country and by monthly cohort.

---

## Dataset

| Table | Description | Key columns |
|---|---|---|
| `mercadolibre_funnel` | One row per user event during the purchase journey | `user_id`, `event_name`, `event_date`, `country`, `session_id` |
| `mercadolibre_retention` | Daily activity per user with signup reference date | `user_id`, `signup_date`, `day_after_signup`, `active`, `country` |

### Purchase journey (macro funnel)

| Stage | Event |
|---|---|
| 🟢 Discovery | `first_visit` |
| 🟡 Interest | `select_item` / `select_promotion` |
| 🟠 Purchase intent | `add_to_cart` |
| 🔵 Checkout start | `begin_checkout` |
| 🟣 Shipping | `add_shipping_info` |
| 🟤 Payment | `add_payment_info` |
| 🔴 Conversion | `purchase` |

---

## SQL Files

```
sql/
├── 01_schema_exploration.sql   — Table preview and event sequence validation
├── 02_funnel_general.sql       — Funnel counts + cumulative conversion rates (overall)
├── 03_funnel_by_country.sql    — Same funnel segmented by country
└── 04_retention_cohorts.sql    — D7/D14/D21/D28 retention by country and monthly cohort
```

### SQL techniques used
- **CTEs** (`WITH`) — one per funnel stage, chained with `LEFT JOIN` to preserve the full user base
- **Window-safe counting** — `COUNT(DISTINCT CASE WHEN ... THEN user_id END)` for multi-condition aggregation in a single pass
- **Cohort assignment** — `DATE_TRUNC` + `TO_CHAR` to group users by signup month
- **Safe division** — `NULLIF(..., 0)` throughout to prevent divide-by-zero errors
- **Type casting** — `::date`, `::integer` for clean aggregation
- **QA pattern** — validation queries with `LIMIT 5` before committing to full aggregations

---

## Key Findings

### Funnel

| Stage | Conversion (% of first_visit) |
|---|---|
| select_item | 76.9% |
| add_to_cart | **11.0%** ← largest drop |
| begin_checkout | 4.0% |
| add_shipping_info | 2.4% |
| add_payment_info | 2.1% |
| purchase | 1.25% |

**Critical drop:** `select_item → add_to_cart` loses **66% of users** — the largest single-stage fall in the funnel. Once a user adds to cart, the completion rate through to purchase is comparatively stable (~31% of cart additions reach purchase).

**Country highlights:**
- 🇺🇾 **Uruguay** and 🇧🇴 **Bolivia** show the highest end-to-end purchase conversion and zero user loss from `begin_checkout` onwards — worth studying for replication.
- 🇵🇾 **Paraguay** shows 0% purchase conversion despite normal upper-funnel engagement — likely a checkout or payment configuration issue.

### Retention

| Country | D7 | D14 | D21 | D28 |
|---|---|---|---|---|
| Brazil | 87.2% | 54.4% | 24.4% | 2.5% |
| Mexico | 86.1% | 55.8% | 25.5% | **3.1%** |
| Peru | 84.3% | 51.1% | 22.9% | **3.2%** |

- Retention drops sharply between D21 and D28 across all markets, suggesting the platform does not generate sufficient habit-forming touchpoints in the fourth week.
- **Peru and Mexico** lead at D28 — their re-engagement mechanisms (notifications, promotions, recommendations) are worth benchmarking.
- The **August 2025 cohort** is a clear outlier: D7 retention drops to 70.8% vs. ~86–88% for all other months, and D28 collapses to 0.2%. This is an isolated event, not a trend — a targeted investigation is warranted before attributing it to seasonality.

---

## Recommendations

1. **Prioritise the `select_item → add_to_cart` gap.** A 66% drop at this stage is a product problem, not a traffic problem. Test: clearer CTAs, price anchoring, social proof (reviews/ratings) on item pages.

2. **Investigate Paraguay's checkout failure.** Zero purchase conversion with normal upper-funnel activity points to a technical or payment method issue, not user behaviour.

3. **Benchmark Uruguay and Bolivia at the checkout stage.** Their zero drop-off from `begin_checkout` to `purchase` is anomalous in a positive direction — identify what they do differently (payment options, UX, shipping partners).

4. **Investigate August 2025 cohort collapse.** The 70.8% D7 vs. 86%+ average and near-zero D28 suggest a specific event (product outage, failed onboarding campaign, or attribution error). Resolve before it contaminates the next cohort cycle.

5. **Build a D21→D28 re-engagement campaign.** All countries show a sharp drop in week 4. A targeted notification or incentive at day 18–20 could materially improve D28 numbers.

---

## Project Structure

```
proyecto-04-mercadolibre-funnel/
├── README.md
├── sql/
│   ├── 01_schema_exploration.sql
│   ├── 02_funnel_general.sql
│   ├── 03_funnel_by_country.sql
│   └── 04_retention_cohorts.sql
└── reports/
    └── executive_summary.xlsx      ← full C→F→I report + pivot tables
```

---

## Personal Reflection

> **Which stage would you improve first?**  
> `add_to_cart`. It's the largest single drop in the funnel and it sits at the moment of highest intent — the user already chose a product. Recovering even 5% of lost users there has more downstream impact than optimising any later stage.

> **What did you learn about user behaviour?**  
> Once a user commits to the cart, they follow through at a surprisingly consistent rate across countries. The problem is getting them there. The funnel is not leaking everywhere — it has one dominant fracture point.

---

*Completed as part of the TripleTen Data Analysis programme — Sprint 7.*

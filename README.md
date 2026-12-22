# dbt + DuckDB Data Warehouse for Shopify & Amazon Profitability

By **Sarthak Anand**

> **Sample project with synthetic data.** Vela Home is a fictional brand; Shopify, Amazon, ShipStation and Sheets data are generated.

- **dbt docs and lineage (live):** https://anandsarthak.github.io/dbt-duckdb-omnichannel-warehouse/
- CI: ![dbt CI](https://github.com/anandsarthak/dbt-duckdb-omnichannel-warehouse/actions/workflows/dbt_ci.yml/badge.svg)

![dbt + DuckDB Data Warehouse for Shopify & Amazon Profitability](screenshots/dbt_lineage.png)

One tested star schema for a home-goods brand that sells on **Shopify** and **Amazon**, ships through a
**3PL (ShipStation)** and keeps product costs in **Google Sheets**. The output answers: *what does each
order, product and channel really earn after fees, refunds, fulfilment and landed cost?*

*Portfolio sample: Vela Home is fictional and all data is synthetic.*

## Run it (≈ 10 seconds)
```bash
pip install -r requirements.txt
python load_raw.py                      # EL: land raw CSV exports in DuckDB (raw_* schemas, all text)
dbt build --profiles-dir .              # seeds + 17 models + 57 data tests
dbt docs generate --profiles-dir . --static   # docs site with lineage graph → target/static_index.html
```
Or simply `make all`. A pre-built docs site is in `docs/dbt_docs.html`.

## Layers
| Layer | Models | Purpose |
|---|---|---|
| Raw | `raw_shopify.*`, `raw_amazon.*`, `raw_shipstation.*`, `raw_gsheets.*` | Exports exactly as delivered (all text) |
| Staging (views) | `stg_<source>__<entity>` × 8 | Types, renames, de-duplication, UTC timestamps, test-order flags |
| Intermediate (ephemeral) | `int_shopify__order_lines_enriched`, `int_order_lines__unioned`, `int_unit_costs__on_order_date` | FX conversion, allocation of order-level amounts to lines, channel union, date-effective costs |
| Marts (tables) | `fct_order_lines`, `dim_products`, `dim_customers`, `dim_dates`, `fct_daily_channel_pnl`, `mart_product_channel_profitability` | Star schema + finance marts for BI tools |

## Data problems handled
- Duplicate Shopify webhook deliveries → keep the latest `updated_at` per order
- Mixed-case emails with stray spaces → `lower(trim())` before hashing the customer key
- Test orders tagged in Shopify → excluded
- CAD orders → converted with daily FX rates (seed)
- Amazon reports ASINs, not SKUs → `seed_asin_sku_map`
- Amazon fees arrive as negative rows by type → pivoted to positive costs per order
- Unit costs change mid-year (tariffs) → cost joined on the order date via validity ranges
- Order dates reported in the business's time zone (America/New_York), not UTC

## Tests (57)
Generic: `unique`, `not_null`, `relationships`, `accepted_values` plus custom `non_negative`, `within_range`,
`unique_combination`, `no_overlapping_ranges`. Singular reconciliation tests prove that fact revenue matches
Shopify order subtotals and Amazon item totals to the cent, and that allocated refunds add back to each order.

## CI
`.github/workflows/dbt_ci.yml` loads the data, runs `dbt build` and generates docs on every pull request.
To move to the cloud, switch the `prod` target in `profiles.yml` to MotherDuck (or swap the adapter for
Snowflake/BigQuery — models use standard SQL apart from `qualify` and `timezone()`).

Full write-up: [Case_Study.pdf](Case_Study.pdf).

## Copyright

© 2026 Sarthak Anand. All rights reserved. Published for viewing only: please do not copy, reuse or present any part of it as your own. See [LICENSE](LICENSE).

-- Helper: the landed unit cost valid on a given date, per SKU (range join).
select sku, valid_from, valid_to, unit_cost_usd from {{ ref('stg_gsheets__unit_costs') }}

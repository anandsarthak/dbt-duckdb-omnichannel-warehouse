with products as (select * from {{ ref('stg_gsheets__products') }}),
current_cost as (
    select sku, unit_cost_usd from {{ ref('stg_gsheets__unit_costs') }} where valid_to = date '9999-12-31'
)
select
    {{ surrogate_key(['p.sku']) }}         as product_key,
    p.sku, p.product_name, p.category, p.list_price_usd, p.weight_lb,
    c.unit_cost_usd                        as current_unit_cost_usd,
    1 - c.unit_cost_usd / p.list_price_usd as list_gross_margin_pct,
    p.weight_lb >= 10                      as is_bulky
from products p
left join current_cost c using (sku)

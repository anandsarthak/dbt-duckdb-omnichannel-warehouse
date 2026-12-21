-- Net revenue in the fact (converted back to local currency) must equal the Shopify order subtotal.
with fact as (
    select order_id, sum(net_revenue_usd / fx_rate) as net_local
    from {{ ref('fct_order_lines') }} where channel = 'Shopify DTC' group by 1
),
src as (
    select cast(order_id as varchar) as order_id, subtotal_amount
    from {{ ref('stg_shopify__orders') }} where not is_test_order
)
select s.order_id, s.subtotal_amount, f.net_local
from src s left join fact f using (order_id)
where f.net_local is null or abs(f.net_local - s.subtotal_amount) > 0.05

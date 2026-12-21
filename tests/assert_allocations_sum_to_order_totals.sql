-- Allocated refunds per Shopify order must add back to the refund recorded on the order.
with alloc as (
    select order_id, sum(refund_usd / fx_rate) as refund_local
    from {{ ref('fct_order_lines') }} where channel = 'Shopify DTC' group by 1
),
src as (
    select cast(order_id as varchar) as order_id, sum(refund_amount) as refund_amount
    from {{ ref('stg_shopify__refunds') }} group by 1
)
select s.order_id, s.refund_amount, a.refund_local
from src s join alloc a using (order_id)
where abs(s.refund_amount - a.refund_local) > 0.05

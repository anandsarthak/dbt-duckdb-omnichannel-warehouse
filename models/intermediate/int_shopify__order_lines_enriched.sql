-- Shopify lines in USD with order-level amounts (shipping, refunds, card fees) allocated by each line's share of net revenue.
with orders as (
    select * from {{ ref('stg_shopify__orders') }} where not is_test_order
),
lines as (
    select * from {{ ref('stg_shopify__order_lines') }}
),
refunds as (
    select order_id, sum(refund_amount) as refund_amount from {{ ref('stg_shopify__refunds') }} group by 1
),
shipments as (
    select order_id, sum(fulfillment_cost_usd) as fulfillment_cost_usd from {{ ref('stg_shipstation__shipments') }} group by 1
),
fx as (
    select rate_date, currency, usd_per_unit from {{ ref('seed_fx_rates') }}
),
joined as (
    select
        l.order_line_id,
        o.order_id,
        o.ordered_at_utc,
        o.order_date,
        o.customer_email,
        o.is_wholesale_order,
        o.currency,
        case when o.currency = 'USD' then 1.0 else fx.usd_per_unit end                   as fx_rate,
        l.sku,
        l.quantity,
        l.unit_price * l.quantity                                                         as gross_local,
        l.discount_amount                                                                 as discount_local,
        o.shipping_amount,
        coalesce(r.refund_amount, 0)                                                      as order_refund_local,
        coalesce(sh.fulfillment_cost_usd, 0)                                              as order_fulfillment_usd,
        (l.unit_price * l.quantity - l.discount_amount)
            / nullif(sum(l.unit_price * l.quantity - l.discount_amount) over (partition by o.order_id), 0) as line_share,
        o.total_amount
    from lines l
    join orders o on o.order_id = l.order_id
    left join refunds r on r.order_id = o.order_id
    left join shipments sh on sh.order_id = o.order_id
    left join fx on fx.rate_date = o.order_date and fx.currency = o.currency
)
select
    *,
    gross_local * fx_rate                                                                   as gross_revenue_usd,
    discount_local * fx_rate                                                                as discount_usd,
    (gross_local - discount_local) * fx_rate                                                as net_revenue_usd,
    shipping_amount * line_share * fx_rate                                                  as shipping_income_usd,
    order_refund_local * line_share * fx_rate                                               as refund_usd,
    order_fulfillment_usd * line_share                                                      as fulfillment_cost_usd,   -- 3PL bills in USD
    (total_amount * {{ var('shopify_card_fee_pct') }} + {{ var('shopify_card_fee_fixed') }}) * line_share * fx_rate as payment_fees_usd
from joined

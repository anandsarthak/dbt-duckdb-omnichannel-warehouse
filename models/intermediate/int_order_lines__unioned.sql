-- Shopify and Amazon sales at one grain (order line), in USD, with costs needed for contribution margin.
with shopify as (
    select
        'Shopify DTC'                                   as channel,
        cast(order_id as varchar)                       as order_id,
        cast(order_line_id as varchar)                  as source_line_id,
        ordered_at_utc, order_date,
        {{ surrogate_key(['customer_email']) }}         as customer_key,
        is_wholesale_order,
        sku, quantity, currency, fx_rate,
        gross_revenue_usd, discount_usd, net_revenue_usd, shipping_income_usd, refund_usd,
        0.0                                             as marketplace_fees_usd,
        payment_fees_usd,
        fulfillment_cost_usd
    from {{ ref('int_shopify__order_lines_enriched') }}
),
amazon as (
    select
        'Amazon'                                        as channel,
        o.amazon_order_id                               as order_id,
        o.amazon_order_id || ':' || o.asin              as source_line_id,
        o.ordered_at_utc, o.order_date,
        cast(null as varchar)                           as customer_key,     -- Amazon does not share buyer identity
        false                                           as is_wholesale_order,
        o.sku, o.quantity, o.currency, 1.0              as fx_rate,
        o.item_amount                                   as gross_revenue_usd,
        0.0                                             as discount_usd,
        o.item_amount                                   as net_revenue_usd,
        0.0                                             as shipping_income_usd,
        0.0                                             as refund_usd,
        coalesce(f.referral_fee, 0) + coalesce(f.fba_fee, 0) + coalesce(f.other_fees, 0) as marketplace_fees_usd,
        0.0                                             as payment_fees_usd,
        0.0                                             as fulfillment_cost_usd   -- FBA fulfilment is inside marketplace fees
    from {{ ref('stg_amazon__orders') }} o
    left join {{ ref('stg_amazon__fees') }} f
      on f.amazon_order_id = o.amazon_order_id and f.asin = o.asin
    where not o.is_cancelled
),
unioned as (
    select * from shopify
    union all
    select * from amazon
)
select
    u.*,
    u.quantity * c.unit_cost_usd                        as cogs_usd
from unioned u
left join {{ ref('int_unit_costs__on_order_date') }} c
  on c.sku = u.sku and u.order_date between c.valid_from and c.valid_to

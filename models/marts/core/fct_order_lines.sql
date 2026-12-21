-- Grain: one row per order line per channel. All amounts in USD.
-- contribution_margin = net revenue + shipping income − refunds − marketplace fees − payment fees − fulfilment − COGS
select
    {{ surrogate_key(['channel', 'source_line_id']) }}                     as order_line_key,
    channel,
    order_id,
    source_line_id,
    customer_key,
    {{ surrogate_key(['sku']) }}                                           as product_key,
    cast(strftime(order_date, '%Y%m%d') as integer)                        as date_key,
    order_date,
    ordered_at_utc,
    is_wholesale_order,
    sku,
    quantity,
    currency,
    fx_rate,
    round(gross_revenue_usd, 2)                                            as gross_revenue_usd,
    round(discount_usd, 2)                                                 as discount_usd,
    round(net_revenue_usd, 2)                                              as net_revenue_usd,
    round(shipping_income_usd, 2)                                          as shipping_income_usd,
    round(refund_usd, 2)                                                   as refund_usd,
    round(marketplace_fees_usd, 2)                                         as marketplace_fees_usd,
    round(payment_fees_usd, 2)                                             as payment_fees_usd,
    round(fulfillment_cost_usd, 2)                                         as fulfillment_cost_usd,
    round(cogs_usd, 2)                                                     as cogs_usd,
    round(net_revenue_usd + shipping_income_usd - refund_usd - marketplace_fees_usd
          - payment_fees_usd - fulfillment_cost_usd - cogs_usd, 2)                                as contribution_margin_usd
from {{ ref('int_order_lines__unioned') }}

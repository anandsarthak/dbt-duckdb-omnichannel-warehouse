-- Daily P&L by sales channel down to contribution margin (before marketing and overhead).
select
    order_date,
    channel,
    count(distinct order_id)                       as orders,
    sum(quantity)                                  as units,
    sum(gross_revenue_usd)                         as gross_revenue_usd,
    sum(discount_usd)                              as discounts_usd,
    sum(net_revenue_usd)                           as net_revenue_usd,
    sum(shipping_income_usd)                       as shipping_income_usd,
    sum(refund_usd)                                as refunds_usd,
    sum(marketplace_fees_usd)                      as marketplace_fees_usd,
    sum(payment_fees_usd)                          as payment_fees_usd,
    sum(fulfillment_cost_usd)                      as fulfillment_cost_usd,
    sum(cogs_usd)                                  as cogs_usd,
    sum(contribution_margin_usd)                   as contribution_margin_usd,
    sum(contribution_margin_usd) / nullif(sum(net_revenue_usd), 0) as contribution_margin_pct
from {{ ref('fct_order_lines') }}
where not is_wholesale_order
group by 1, 2

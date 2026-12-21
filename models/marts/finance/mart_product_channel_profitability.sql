-- Which products make money on which channel? Full-year contribution margin by SKU × channel.
select
    p.sku,
    p.product_name,
    p.category,
    p.is_bulky,
    f.channel,
    sum(f.quantity)                                                    as units,
    sum(f.net_revenue_usd)                                             as net_revenue_usd,
    sum(f.marketplace_fees_usd + f.payment_fees_usd)                   as channel_fees_usd,
    sum(f.fulfillment_cost_usd)                                        as fulfillment_cost_usd,
    sum(f.cogs_usd)                                                    as cogs_usd,
    sum(f.contribution_margin_usd)                                     as contribution_margin_usd,
    sum(f.contribution_margin_usd) / nullif(sum(f.net_revenue_usd), 0) as contribution_margin_pct,
    sum(f.contribution_margin_usd) / nullif(sum(f.quantity), 0)        as contribution_per_unit_usd
from {{ ref('fct_order_lines') }} f
join {{ ref('dim_products') }} p using (product_key)
where not f.is_wholesale_order
group by all

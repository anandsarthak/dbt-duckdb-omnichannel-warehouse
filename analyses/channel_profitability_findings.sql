-- Ad-hoc analysis used for the case study (compile with `dbt compile`, run in any SQL client).
-- 1) Channel P&L for the year
select channel,
       sum(net_revenue_usd) as net_revenue, sum(marketplace_fees_usd + payment_fees_usd) as fees,
       sum(cogs_usd) as cogs, sum(contribution_margin_usd) as contribution_margin,
       sum(contribution_margin_usd) / sum(net_revenue_usd) as cm_pct
from {{ ref('fct_daily_channel_pnl') }}
group by 1;

-- 2) Products that lose money on Amazon
-- select * from {{ ref('mart_product_channel_profitability') }} where channel = 'Amazon' order by contribution_margin_pct;

-- Total Amazon revenue in the fact must equal shipped item amounts in the source report (to the cent).
select *
from (
    select
        (select sum(net_revenue_usd) from {{ ref('fct_order_lines') }} where channel = 'Amazon')            as fact_total,
        (select sum(item_amount) from {{ ref('stg_amazon__orders') }} where not is_cancelled)               as source_total
)
where abs(fact_total - source_total) > 0.01

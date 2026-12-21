-- Shopify customers (Amazon buyers are anonymous). Lifetime metrics from fct_order_lines.
with lines as (
    select * from {{ ref('fct_order_lines') }} where channel = 'Shopify DTC' and customer_key is not null
),
orders as (
    select customer_key, order_id, min(order_date) as order_date, sum(net_revenue_usd - refund_usd) as order_value
    from lines group by 1, 2
),
emails as (
    select distinct {{ surrogate_key(['customer_email']) }} as customer_key,
           split_part(customer_email, '@', 2)               as email_domain
    from {{ ref('stg_shopify__orders') }} where customer_email is not null
)
select
    o.customer_key,
    e.email_domain,
    min(o.order_date)                                         as first_order_date,
    max(o.order_date)                                         as last_order_date,
    count(*)                                                  as lifetime_orders,
    round(sum(o.order_value), 2)                              as lifetime_net_revenue_usd,
    count(*) > 1                                              as is_repeat_customer,
    strftime(min(o.order_date), '%Y-%m')                      as acquisition_cohort
from orders o
left join emails e using (customer_key)
group by 1, 2

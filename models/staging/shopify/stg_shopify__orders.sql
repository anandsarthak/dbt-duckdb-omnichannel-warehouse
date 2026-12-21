-- One row per Shopify order. Removes duplicate webhook deliveries (keeps the latest update),
-- normalises email, converts timestamps to UTC and flags test / wholesale orders.
with source as (
    select * from {{ source('shopify', 'orders') }}
),

deduped as (
    select *
    from source
    qualify row_number() over (partition by id order by cast(updated_at as timestamptz) desc) = 1
)

select
    cast(id as bigint)                                         as order_id,
    name                                                       as order_number,
    cast(cast(created_at as timestamptz) as timestamp)         as ordered_at_utc,
    {{ to_reporting_date("cast(cast(created_at as timestamptz) as timestamp)") }} as order_date,
    nullif(lower(trim(email)), '')                             as customer_email,
    upper(currency)                                            as currency,
    cast(subtotal_price as decimal(12, 2))                     as subtotal_amount,
    cast(total_shipping as decimal(12, 2))                     as shipping_amount,
    cast(total_tax as decimal(12, 2))                          as tax_amount,
    cast(total_price as decimal(12, 2))                        as total_amount,
    nullif(discount_code, '')                                  as discount_code,
    financial_status,
    coalesce(tags, '') like '%test%'                           as is_test_order,
    coalesce(tags, '') like '%wholesale%'                      as is_wholesale_order
from deduped

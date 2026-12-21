-- Amazon All Orders report. Maps ASIN to our seller SKU; cancelled orders kept but flagged.
with source as (
    select * from {{ source('amazon', 'orders') }}
)

select
    s."amazon-order-id"                                                             as amazon_order_id,
    strptime(replace(s."purchase-date", ' UTC', ''), '%Y-%m-%d %H:%M:%S')           as ordered_at_utc,
    {{ to_reporting_date("strptime(replace(s.\"purchase-date\", ' UTC', ''), '%Y-%m-%d %H:%M:%S')") }} as order_date,
    s."order-status"                                                                as order_status,
    s."order-status" = 'Cancelled'                                                  as is_cancelled,
    s.asin,
    upper(m.seller_sku)                                                             as sku,
    cast(s."quantity-purchased" as integer)                                         as quantity,
    cast(s."item-price" as decimal(12, 2))                                          as item_amount,
    s.currency
from source s
left join {{ ref('seed_asin_sku_map') }} m on m.asin = s.asin

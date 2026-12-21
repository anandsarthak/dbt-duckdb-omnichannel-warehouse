select
    cast(line_item_id as bigint)                as order_line_id,
    cast(order_id as bigint)                    as order_id,
    upper(trim(sku))                            as sku,
    title                                       as line_title,
    cast(quantity as integer)                   as quantity,
    cast(price as decimal(12, 2))               as unit_price,
    cast(total_discount as decimal(12, 2))      as discount_amount
from {{ source('shopify', 'order_lines') }}

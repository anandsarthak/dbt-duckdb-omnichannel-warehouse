select
    upper(trim("SKU"))                       as sku,
    "Product Name"                           as product_name,
    "Category"                               as category,
    cast("List Price" as decimal(12, 2))     as list_price_usd,
    cast("Weight (lb)" as double)            as weight_lb
from {{ source('gsheets', 'product_catalog') }}

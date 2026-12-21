-- Landed unit cost with validity ranges (cost changes when tariffs or suppliers change).
select
    upper(trim("SKU"))                                                as sku,
    cast("Effective From" as date)                                    as valid_from,
    coalesce(cast(nullif("Effective To", '') as date), date '9999-12-31') as valid_to,
    cast("Unit Cost (USD)" as decimal(12, 2))                         as unit_cost_usd
from {{ source('gsheets', 'unit_costs') }}

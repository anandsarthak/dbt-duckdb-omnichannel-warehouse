select
    shipment_id,
    cast(order_id as bigint)                          as order_id,
    strptime(ship_date, '%m/%d/%Y')::date             as ship_date,     -- US-format dates in the export
    carrier,
    service,
    cast(weight_lb as double)                         as weight_lb,
    cast(postage_usd as decimal(12, 2))               as postage_usd,
    cast(pick_pack_fee_usd as decimal(12, 2))         as pick_pack_fee_usd,
    cast(postage_usd as decimal(12, 2)) + cast(pick_pack_fee_usd as decimal(12, 2)) as fulfillment_cost_usd
from {{ source('shipstation', 'shipments') }}

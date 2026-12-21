select
    cast(order_id as bigint)                                        as order_id,
    cast(cast(processed_at as timestamptz) as timestamp)            as refunded_at_utc,
    cast(amount as decimal(12, 2))                                  as refund_amount,
    upper(currency)                                                 as currency,
    reason                                                          as refund_reason
from {{ source('shopify', 'refunds') }}

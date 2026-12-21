-- Settlement fees, pivoted to one row per order + ASIN. Amazon reports fees as negatives; we store positive costs.
select
    "amazon-order-id"                                                                      as amazon_order_id,
    asin,
    sum(case when "fee-type" = 'Commission'               then -cast(amount as decimal(12, 2)) else 0 end) as referral_fee,
    sum(case when "fee-type" = 'FBAPerUnitFulfillmentFee' then -cast(amount as decimal(12, 2)) else 0 end) as fba_fee,
    sum(case when "fee-type" not in ('Commission', 'FBAPerUnitFulfillmentFee')
             then -cast(amount as decimal(12, 2)) else 0 end)                              as other_fees
from {{ source('amazon', 'fees') }}
group by 1, 2

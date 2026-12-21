select
    cast(d as date)                              as date_day,
    cast(strftime(d, '%Y%m%d') as integer)      as date_key,
    year(d)                                      as year,
    quarter(d)                                   as quarter,
    month(d)                                     as month,
    strftime(d, '%b')                            as month_name,
    cast(date_trunc('week', d) as date)          as week_start,
    dayname(d)                                   as day_name,
    isodow(d) in (6, 7)                          as is_weekend
from generate_series(date '2024-01-01', date '2026-12-31', interval 1 day) as t(d)

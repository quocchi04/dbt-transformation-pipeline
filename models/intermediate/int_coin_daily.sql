with hourly_prices as (
    select
        coin_id,
        coin_name,
        symbol,
        snapshot_ts,
        (snapshot_ts at time zone 'UTC')::date as price_date,
        price_usd
    from {{ ref('stg_coin_prices') }}
),
daily_prices as (
    select
        coin_id,
        (array_agg(coin_name order by snapshot_ts desc))[1] as coin_name,
        (array_agg(symbol order by snapshot_ts desc))[1] as symbol,
        price_date,
        (array_agg(price_usd order by snapshot_ts asc)
            filter (where price_usd is not null))[1] as open_price,
        max(price_usd) as high_price,
        min(price_usd) as low_price,
        (array_agg(price_usd order by snapshot_ts desc)
            filter (where price_usd is not null))[1] as close_price,
        avg(price_usd) as avg_price,
        count(*) as total_snapshots,
        count(price_usd) as valid_snapshots,
        count(*) - count(price_usd) as missing_prices
    from hourly_prices
    group by
        coin_id,
        price_date
)
select *
from daily_prices
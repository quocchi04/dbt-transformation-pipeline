select
    nullif(trim(id), '') as coin_id,
    trim(name) as coin_name,
    upper(nullif(trim(symbol), '')) as symbol,
    current_price_usd as price_usd,
    market_cap,
    price_change_24h,
    total_volume,
    circulating_supply,
    total_supply,
    time_collected,
    snapshot_ts,
    collected_date,
    source_file,
    execution_time
from {{ source('raw', 'coin_prices') }}
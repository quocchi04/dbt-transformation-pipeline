with ranked_coins as (
    select
        coin_id,
        coin_name,
        symbol,
        snapshot_ts,
        row_number() over (
            partition by coin_id
            order by
                snapshot_ts desc,
                execution_time desc,
                source_file desc
        ) as row_num
    from {{ ref('stg_coin_prices') }}
    where coin_id is not null
)
select
    coin_id,
    coin_name,
    symbol,
    snapshot_ts as last_seen_at
from ranked_coins
where row_num = 1
select
    coin_id,
    price_date,
    -- OHLC
    open_price,
    high_price,
    low_price,
    close_price,
    avg_price,
    -- Business metrics
    daily_return_pct,
    intraday_return_pct,
    daily_range_pct,
    -- Moving averages
    ma_7d,
    ma_30d,
    -- Ranking
    growth_rank,
    -- Data quality
    total_snapshots,
    valid_snapshots,
    missing_prices,
    valid_days_7d,
    valid_days_30d
from {{ ref('int_coin_daily_metrics') }}
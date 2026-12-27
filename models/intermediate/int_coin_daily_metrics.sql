with daily_prices as (
    select *
    from {{ ref('int_coin_daily') }}
),
window_metric as (
    select *,
           lag(price_date) over coin_window as prev_date,
           lag(close_price) over coin_window as lag_close_price,
           -- 7 day moving average
           avg(close_price) over window_7d as avg_7d,
           count(close_price) over window_7d as valid_days_7d,
           -- 30 day moving average
           avg(close_price) over window_30d as avg_30d,
           count(close_price) over window_30d as valid_days_30d
    from daily_prices
    window
        coin_window as (
            partition by coin_id
            order by price_date
            ),
        window_7d as (
            partition by coin_id
            order by price_date
            range between interval '6 days' preceding and current row
            ),
        window_30d as (
            partition by coin_id
            order by price_date
            range between interval '29 days' preceding and current row
            )
),
calculate_metric as (
    select
        coin_id,
        coin_name,
        price_date,
        open_price,
        high_price,
        low_price,
        close_price,
        avg_price,
        -- daily return
        case
            when price_date - prev_date = 1
            then
                (close_price - lag_close_price) / nullif(lag_close_price, 0) * 100
        end as daily_return_pct,
        -- Intraday return
        (close_price - open_price) / nullif(open_price, 0) * 100 as intraday_return_pct,
        -- daily price range
        (high_price - low_price) / nullif(low_price, 0) * 100 as daily_range_pct,
        -- moving average
        case
            when valid_days_7d = 7
            then avg_7d
        end as ma_7d,
        case
            when valid_days_30d = 30
            then avg_30d
        end as ma_30d,
        -- data quality
        total_snapshots,
        valid_snapshots,
        missing_prices,
        valid_days_7d,
        valid_days_30d
    from window_metric
),
ranked as (
    select *,
           case
               when daily_return_pct is not null
               then dense_rank() over (
                   partition by price_date
                   order by daily_return_pct desc nulls last
                   )
           end as growth_rank
    from calculate_metric
)
select *
from ranked
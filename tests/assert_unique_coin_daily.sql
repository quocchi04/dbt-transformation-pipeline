select
    coin_id,
    price_date,
    count(*) as total

from {{ ref('fct_coin_daily') }}

group by
    coin_id,
    price_date

having count(*) > 1
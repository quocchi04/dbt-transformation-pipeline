select coin_id, price_date, count(*) as row_count
from {{ ref('int_coin_daily') }}
group by coin_id, price_date
having count(*) > 1

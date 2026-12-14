with violations as (
    select 'order_date_key' as key_name, cast(f.order_date_key as varchar) as key_value
    from {{ ref('fact_sales') }} as f
    left join {{ ref('dim_date') }} as d on f.order_date_key = d.date_key
    where d.date_key is null
)

select *
from violations

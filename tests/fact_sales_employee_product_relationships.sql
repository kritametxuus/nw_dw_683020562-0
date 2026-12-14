with violations as (
    select 'product_key' as key_name, cast(f.product_key as varchar) as key_value
    from {{ ref('fact_sales') }} as f
    left join {{ ref('dim_product') }} as d on f.product_key = d.product_key
    where d.product_key is null
)

select *
from violations

with violations as (
    select 'customer_key' as key_name, cast(customer_key as varchar) as key_value
    from {{ ref('dim_customer') }}
    group by customer_key
    having customer_key is null or count(*) > 1

    union all

    select 'customer_id' as key_name, cast(customer_id as varchar) as key_value
    from {{ ref('dim_customer') }}
    group by customer_id
    having customer_id is null or count(*) > 1

    union all

    select 'fact.customer_key' as key_name, cast(f.customer_key as varchar) as key_value
    from {{ ref('fact_sales') }} as f
    left join {{ ref('dim_customer') }} as d on f.customer_key = d.customer_key
    where d.customer_key is null
)

select *
from violations

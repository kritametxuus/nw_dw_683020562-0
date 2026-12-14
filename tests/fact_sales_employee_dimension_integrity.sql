with violations as (
    select 'employee_key' as key_name, cast(employee_key as varchar) as key_value
    from {{ ref('dim_employee') }}
    group by employee_key
    having employee_key is null or count(*) > 1

    union all

    select 'employee_id' as key_name, cast(employee_id as varchar) as key_value
    from {{ ref('dim_employee') }}
    group by employee_id
    having employee_id is null or count(*) > 1

    union all

    select 'fact.employee_key' as key_name, cast(f.employee_key as varchar) as key_value
    from {{ ref('fact_sales') }} as f
    left join {{ ref('dim_employee') }} as d on f.employee_key = d.employee_key
    where d.employee_key is null
)

select *
from violations

with totals as (
    select
        count(*) as row_count,
        sum(net_amount) as net_amount,
        sum(net_amount) filter (where source_system = 'current') as current_net_amount,
        sum(net_amount) filter (where source_system = 'legacy') as legacy_net_amount
    from {{ ref('fact_sales') }}
)

select *
from totals
where row_count <> 2213
    or round(net_amount, 2) <> 942697.65
    or round(current_net_amount, 2) <> 68137.00
    or round(legacy_net_amount, 2) <> 874560.65

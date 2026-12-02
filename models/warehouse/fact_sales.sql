with orders as (
    select * from {{ ref('stg_orders') }}

    union all

    select * from {{ ref('stg_legacy_orders') }}
),

order_details as (
    select * from {{ ref('stg_order_details') }}

    union all

    select * from {{ ref('stg_legacy_order_details') }}
)

select
    dd.date_key as order_date_key,
    dc.customer_key,
    de.employee_key,
    dp.product_key,
    coalesce(ds.shipper_key, 0) as shipper_key,
    o.source_system,
    o.order_id,
    od.quantity,
    od.unit_price,
    od.discount,
    cast(
        cast(od.quantity as decimal(18, 4))
        * cast(od.unit_price as decimal(18, 4))
        * (1 - od.discount)
        as decimal(18, 4)
    ) as net_amount,
    od.status_id,
    od.date_allocated,
    od.purchase_order_id,
    od.inventory_id,
    o.shipped_date,
    o.paid_date,
    current_timestamp as insertion_timestamp
from orders o
inner join order_details od
    on od.source_system = o.source_system
    and od.order_id = o.order_id
inner join {{ ref('dim_date') }} dd
    on dd.full_date = o.order_date
inner join {{ ref('dim_customer') }} dc
    on dc.customer_id = o.customer_id
inner join {{ ref('dim_employee') }} de
    on de.employee_id = o.employee_id
inner join {{ ref('dim_product') }} dp
    on dp.product_id = od.product_id
left join {{ ref('dim_shipper') }} ds
    on ds.shipper_id = o.shipper_id
select cast(f.shipper_key as varchar) as key_value
from {{ ref('fact_sales') }} as f
left join {{ ref('dim_shipper') }} as d on f.shipper_key = d.shipper_key
where d.shipper_key is null

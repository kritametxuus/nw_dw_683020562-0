select shipper_key
from {{ ref('fact_sales') }}
where shipper_key is null

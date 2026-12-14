select order_date_key, customer_key
from {{ ref('fact_sales') }}
where order_date_key is null
    or customer_key is null

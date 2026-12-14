select employee_key, product_key
from {{ ref('fact_sales') }}
where employee_key is null
    or product_key is null

select source_system
from {{ ref('fact_sales') }}
where source_system is null

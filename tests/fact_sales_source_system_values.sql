select source_system
from {{ ref('fact_sales') }}
where source_system not in ('current', 'legacy')

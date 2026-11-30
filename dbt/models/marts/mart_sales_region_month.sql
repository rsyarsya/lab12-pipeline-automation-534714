select
    d.ym as month,
    c.region,
    sum(f.quantity) as units_sold,
    sum(f.total_amount) as total_revenue
from {{ ref('fact_sales') }} as f
join {{ ref('dim_date') }} as d
    on f.date_key = d.date_key
join {{ ref('dim_customer') }} as c
    on f.customer_id = c.customer_id
group by d.ym, c.region
select
    c.customer_id,
    c.customer_name,
    c.region,
    count(*) as transaction_count,
    sum(f.total_amount) as total_spent
from {{ ref('fact_sales') }} as f
join {{ ref('dim_customer') }} as c
    on f.customer_id = c.customer_id
group by c.customer_id, c.customer_name, c.region
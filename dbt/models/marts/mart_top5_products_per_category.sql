with product_sales as (
    select
        p.category,
        p.product_id,
        p.product_name,
        sum(f.quantity) as units_sold,
        sum(f.total_amount) as total_revenue
    from {{ ref('fact_sales') }} as f
    join {{ ref('dim_product') }} as p
        on f.product_id = p.product_id
    group by p.category, p.product_id, p.product_name
),
ranked as (
    select
        *,
        row_number() over (
            partition by category
            order by units_sold desc, total_revenue desc, product_id
        ) as rank_in_category
    from product_sales
)
select
    category,
    rank_in_category,
    product_id,
    product_name,
    units_sold,
    total_revenue
from ranked
where rank_in_category <= 5
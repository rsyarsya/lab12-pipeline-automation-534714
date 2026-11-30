with monthly as (
    select
        d.ym as month,
        sum(f.total_amount) as revenue
    from {{ ref('fact_sales') }} as f
    join {{ ref('dim_date') }} as d
        on f.date_key = d.date_key
    group by d.ym
),
with_previous_month as (
    select
        month,
        revenue,
        lag(revenue) over (order by month) as prev_revenue
    from monthly
)
select
    month,
    revenue,
    prev_revenue,
    round(
        100.0 * (revenue - prev_revenue) / nullif(prev_revenue, 0),
        2
    ) as growth_pct
from with_previous_month
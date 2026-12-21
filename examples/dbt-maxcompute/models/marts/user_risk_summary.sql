-- 先按用户分别聚合，避免订单和事件多对多连接造成重复计数。
with paid_orders as (
    select user_id, count(*) as total_orders, sum(amount_cents) as paid_cents
    from {{ ref('stg_orders') }}
    where order_status_std = 'paid'
    group by user_id
),
event_counts as (
    select
        user_id,
        count(*) as risk_event_count,
        max(risk_level_num) as max_risk_level,
        sum(case when risk_level_num >= 3 then 1 else 0 end) as high_risk_count
    from {{ ref('stg_risk_events') }}
    group by user_id
)
select
    u.user_id,
    coalesce(o.total_orders, 0) as total_orders,
    coalesce(o.paid_cents, 0) as paid_cents,
    coalesce(e.risk_event_count, 0) as risk_event_count,
    coalesce(e.max_risk_level, 0) as max_risk_level,
    coalesce(e.high_risk_count, 0) as high_risk_count
from {{ ref('stg_users') }} u
left join paid_orders o on u.user_id = o.user_id
left join event_counts e on u.user_id = e.user_id

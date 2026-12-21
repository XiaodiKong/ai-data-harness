-- 对照四个固定样例，缺行、多行、重复计数和错误状态映射均应触发失败。
with expected as (
    select 'u01' as uid, 2 as n, 2000 as cents, 2 as events, 1 as high_count, 31 as score
    union all select 'u02', 1, 4500, 2, 2, 42
    union all select 'u03', 0, 0, 1, 0, 20
    union all select 'u04', 0, 0, 0, 0, 0
),
actual as (
    select m.*, s.demo_score
    from {{ ref('user_risk_summary') }} m
    full outer join {{ ref('risk_user_scorecard') }} s on m.user_id = s.user_id
)
select e.uid, a.user_id
from expected e
full outer join actual a on e.uid = a.user_id
where e.uid is null or a.user_id is null
   or coalesce(a.total_orders, -1) <> e.n
   or coalesce(a.paid_cents, -1) <> e.cents
   or coalesce(a.risk_event_count, -1) <> e.events
   or coalesce(a.high_risk_count, -1) <> e.high_count
   or coalesce(a.demo_score, -1) <> e.score

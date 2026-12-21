select
    event_id,
    user_id,
    case
        when upper(event_level) in ('LOW', 'L', '1') then 1
        when upper(event_level) in ('MEDIUM', 'M', 'MID', '2') then 2
        when upper(event_level) in ('HIGH', 'H', '3') then 3
        when upper(event_level) in ('CRITICAL', 'CRIT', '4') then 4
        else 0
    end as risk_level_num
from {{ ref('demo_events') }}
where event_id is not null

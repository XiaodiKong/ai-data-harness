select
    order_id,
    user_id,
    amount_cents,
    case
        when upper(order_status) in ('PAID', 'SUCCESS', 'COMPLETED') then 'paid'
        when upper(order_status) in ('PENDING', 'WAITING') then 'pending'
        when upper(order_status) in ('CANCELLED', 'REFUNDED') then 'cancelled'
        else 'unknown'
    end as order_status_std
from {{ ref('demo_orders') }}
where order_id is not null

select user_id
from {{ ref('demo_users') }}
where user_id is not null

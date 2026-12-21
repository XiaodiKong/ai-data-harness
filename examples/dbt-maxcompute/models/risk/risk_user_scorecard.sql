-- 合成数据专用的测试分数，仅用于验证依赖关系和聚合结果。
select
    user_id,
    max_risk_level * 10 + high_risk_count as demo_score
from {{ ref('user_risk_summary') }}

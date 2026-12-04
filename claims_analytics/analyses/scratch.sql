select distinct b.state_code
from {{ ref('int_cms__beneficiaries_yearly') }} b
left join {{ ref('cms_state_codes') }} s on b.state_code = s.state_code
where s.state_code is null
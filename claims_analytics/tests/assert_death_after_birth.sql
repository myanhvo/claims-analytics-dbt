select 
    beneficiary_id,
    birth_date,
    death_date
from {{ ref('dim_beneficiary') }}
where death_date < birth_date
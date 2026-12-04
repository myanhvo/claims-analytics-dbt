select *
from {{ ref('stg_cms__inpatient_claims') }}
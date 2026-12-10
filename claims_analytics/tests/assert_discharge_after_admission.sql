select 
    inpatient_claim_sk,
    claim_id,
    admission_date,
    discharge_date
from {{ ref('fct_inpatient_claims') }}
where discharge_date < admission_date
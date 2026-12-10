select 
    inpatient_claim_sk,
    claim_id,
    claim_start_date,
    claim_end_date
from {{ ref('fct_inpatient_claims') }}
where claim_end_date < claim_start_date
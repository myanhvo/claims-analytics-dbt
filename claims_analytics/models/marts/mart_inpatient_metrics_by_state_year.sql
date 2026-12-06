select
    claim_year,
    state_abbr,
    state_name,
    count(*) as claim_segment_count,
    count(distinct claim_id) as unique_claim_count,
    count(distinct beneficiary_id) as unique_beneficiaries,
    sum(coalesce(payment_amt, 0)) as total_medicare_paid,
    sum(total_beneficiary_cost_amt) as total_beneficiary_cost,
    sum(total_claim_cost_amt) as total_claim_cost,
    round(avg(payment_amt), 2) as avg_medicare_paid_per_claim,
    round(avg(length_of_stay_days), 2) as avg_length_of_stay_days,
    round(avg(cast(is_readmission_30d as integer)), 4) as readmission_30d_rate
from {{ ref('fct_inpatient_claims') }}
where claim_year is not null
group by claim_year, state_abbr, state_name
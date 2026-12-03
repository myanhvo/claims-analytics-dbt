select 
    beneficiary_id,
    file_year as latest_file_year,
    birth_date,
    death_date,
    sex,
    race_code,
    state_code,
    county_code,
    has_esrd,
    part_a_coverage_months,
    part_b_coverage_months,
    hmo_coverage_months,
    part_d_coverage_months,
    has_alzheimers,
    has_heart_failure,
    has_chronic_kidney_disease,
    has_cancer,
    has_copd,
    has_depression,
    has_diabetes,
    has_ischemic_heart_disease,
    has_osteoporosis,
    has_rheumatoid_osteo_arthritis,
    has_stroke_tia,
    inpatient_medicare_paid,
    inpatient_beneficiary_paid,
    inpatient_primary_payer_paid,
    outpatient_medicare_paid,
    outpatient_beneficiary_paid,
    outpatient_primary_payer_paid,
    carrier_medicare_paid,
    carrier_beneficiary_paid,
    carrier_primary_payer_paid
from {{ ref('int_cms__beneficiaries_yearly') }}
qualify row_number() over (
    partition by beneficiary_id
    order by file_year desc
) = 1
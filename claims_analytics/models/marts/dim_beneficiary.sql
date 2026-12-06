select 
    beneficiary_id,
    file_year as latest_file_year,
    birth_date,
    death_date,
    death_date is not null as is_deceased,
    sex,
    race_code,
    race_label,
    state_code,
    state_abbr,
    state_name,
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
    chronic_condition_count
from {{ ref('int_cms__beneficiaries_yearly') }}
qualify row_number() over (
    partition by beneficiary_id
    order by file_year desc
) = 1
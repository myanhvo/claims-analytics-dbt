select 
    beneficiary_year_sk,
    part_a_coverage_months,
    part_b_coverage_months,
    hmo_coverage_months,
    part_d_coverage_months
from {{ ref('fct_beneficiary_annual_summary') }}
where part_a_coverage_months not between 0 and 12
   or part_b_coverage_months not between 0 and 12
   or hmo_coverage_months not between 0 and 12
   or part_d_coverage_months not between 0 and 12
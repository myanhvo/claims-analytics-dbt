with b2008 as (
    select * from {{ ref('stg_cms__beneficiaries_2008') }}
),

b2009 as (
    select * from {{ ref('stg_cms__beneficiaries_2009') }}
),

b2010 as (
    select * from {{ ref('stg_cms__beneficiaries_2010') }}
),

state_codes as (
    select * from {{ ref('cms_state_codes') }}
),

race_codes as (
    select * from {{ ref('cms_race_codes') }}
),

combined as (
    select * from b2008
    union all
    select * from b2009
    union all
    select * from b2010
),

enriched as (
    select
        combined.*,
        s.state_abbr,
        s.state_name,
        r.race_label,
        cast(combined.has_alzheimers as integer)
            + cast(combined.has_heart_failure as integer)
            + cast(combined.has_chronic_kidney_disease as integer)
            + cast(combined.has_cancer as integer)
            + cast(combined.has_copd as integer)
            + cast(combined.has_depression as integer)
            + cast(combined.has_diabetes as integer)
            + cast(combined.has_ischemic_heart_disease as integer)
            + cast(combined.has_osteoporosis as integer)
            + cast(combined.has_rheumatoid_osteo_arthritis as integer)
            + cast(combined.has_stroke_tia as integer) as chronic_condition_count,
        coalesce(combined.inpatient_medicare_paid, 0)
            + coalesce(combined.outpatient_medicare_paid, 0)
            + coalesce(combined.carrier_medicare_paid, 0) as total_medicare_paid,
        coalesce(combined.inpatient_beneficiary_paid, 0)
            + coalesce(combined.outpatient_beneficiary_paid, 0)
            + coalesce(combined.carrier_beneficiary_paid, 0) as total_beneficiary_paid,
        coalesce(combined.inpatient_primary_payer_paid, 0)
            + coalesce(combined.outpatient_primary_payer_paid, 0)
            + coalesce(combined.carrier_primary_payer_paid, 0) as total_primary_payer_paid
    from combined
    left join state_codes s on combined.state_code = s.state_code
    left join race_codes r on combined.race_code = r.race_code
)

select
    *,
    total_medicare_paid + total_beneficiary_paid + total_primary_payer_paid as total_healthcare_spend
from enriched
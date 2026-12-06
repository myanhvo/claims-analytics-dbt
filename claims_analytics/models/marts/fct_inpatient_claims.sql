with claims as (
    select *
    from {{ ref('stg_cms__inpatient_claims') }}
),

beneficiaries as (
    select 
        beneficiary_id,
        birth_date,
        state_abbr,
        state_name
    from {{ ref('dim_beneficiary') }}
),

prev_stay as (
    select 
        c.*,
        b.birth_date,
        b.state_abbr,
        b.state_name,
        lag(c.claim_id) over (
            partition by c.beneficiary_id 
            order by c.admission_date, c.discharge_date, c.claim_id, c.claim_segment
        ) as prev_claim_id,
        lag(c.discharge_date) over (
            partition by c.beneficiary_id 
            order by c.admission_date, c.discharge_date, c.claim_id, c.claim_segment
        ) as prev_discharge_date
    from claims c
    left join beneficiaries b on c.beneficiary_id = b.beneficiary_id
),

enriched as (
    select 
        {{ dbt_utils.generate_surrogate_key(['claim_id', 'claim_segment']) }} as inpatient_claim_sk,
        beneficiary_id,
        claim_id,
        claim_segment,
        state_abbr,
        state_name,
        provider_id,
        attending_npi,
        operating_npi,
        other_npi,
        claim_start_date,
        claim_end_date,
        extract(year from claim_start_date) as claim_year,
        admission_date,
        discharge_date,
        date_diff('day', admission_date, discharge_date) as length_of_stay_days,
        utilization_day_count,
        date_diff('year', birth_date, admission_date) -
            case
                    when strftime(admission_date, '%m%d') < strftime(birth_date, '%m%d') then 1
                    else 0
                end as age_at_admission,
        -- financials
        payment_amt,
        primary_payer_paid_amt,
        pass_through_per_diem_amt,
        inpatient_deductible_amt,
        coinsurance_liability_amt,
        blood_deductible_liability_amt,
        coalesce(inpatient_deductible_amt, 0)
            + coalesce(coinsurance_liability_amt, 0)
            + coalesce(blood_deductible_liability_amt, 0) as total_beneficiary_cost_amt,
        coalesce(payment_amt, 0)
            + coalesce(primary_payer_paid_amt, 0)
            + coalesce(inpatient_deductible_amt, 0)
            + coalesce(coinsurance_liability_amt, 0)
            + coalesce(blood_deductible_liability_amt, 0) as total_claim_cost_amt,

        -- readmission tracking (ignores multi-segment rows of the same claim_id)
        case
            when prev_claim_id is not null and prev_claim_id != claim_id
                then date_diff('day', prev_discharge_date, admission_date)
        end as days_since_prev_discharge,
        case
            when prev_claim_id is not null
                and prev_claim_id != claim_id
                and date_diff('day', prev_discharge_date, admission_date) between 0 and 30
                then true
            else false
        end as is_readmission_30d,

        -- clinical codes
        admission_icd9_code,
        diag_group_code,
        diag_code_1, diag_code_2, diag_code_3, diag_code_4, diag_code_5,
        diag_code_6, diag_code_7, diag_code_8, diag_code_9, diag_code_10,
        proc_code_1, proc_code_2, proc_code_3, proc_code_4, proc_code_5, proc_code_6
    from prev_stay
)

select * from enriched



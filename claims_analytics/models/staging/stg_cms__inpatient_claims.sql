with source as (
    select * from {{ source('cms', 'inpatient_claims') }}
),

renamed as (
    select 
        desynpuf_id as beneficiary_id,
        clm_id as claim_id,
        segment as claim_segment,
        strptime(clm_from_dt, '%Y%m%d')::date as claim_start_date,
        strptime(clm_thru_dt, '%Y%m%d')::date as claim_end_date,
        prvdr_num as provider_id,
        cast(clm_pmt_amt as decimal(12, 2)) as payment_amt,
        cast(nch_prmry_pyr_clm_pd_amt as decimal(12, 2)) as primary_payer_paid_amt,
        at_physn_npi as attending_npi,
        op_physn_npi as operating_npi,
        ot_physn_npi as other_npi,
        strptime(clm_admsn_dt, '%Y%m%d')::date as admission_date,
        ADMTNG_ICD9_DGNS_CD as admission_icd9_code,
        cast(CLM_PASS_THRU_PER_DIEM_AMT as decimal(12, 2)) as pass_through_per_diem_amt,
        try_cast(NCH_BENE_IP_DDCTBL_AMT as decimal(12, 2)) as inpatient_deductible_amt,
        cast(NCH_BENE_PTA_COINSRNC_LBLTY_AM as decimal(12, 2)) as coinsurance_liability_amt,
        cast(NCH_BENE_BLOOD_DDCTBL_LBLTY_AM as decimal(12, 2)) as blood_deductible_liability_amt,
        try_cast(CLM_UTLZTN_DAY_CNT as integer) as utilization_day_count,
        strptime(NCH_BENE_DSCHRG_DT, '%Y%m%d')::date as discharge_date,
        CLM_DRG_CD as diag_group_code,
        ICD9_DGNS_CD_1 as diag_code_1,
        ICD9_DGNS_CD_2 as diag_code_2,
        ICD9_DGNS_CD_3 as diag_code_3,
        ICD9_DGNS_CD_4 as diag_code_4,
        ICD9_DGNS_CD_5 as diag_code_5,
        ICD9_DGNS_CD_6 as diag_code_6,
        ICD9_DGNS_CD_7 as diag_code_7,
        ICD9_DGNS_CD_8 as diag_code_8,
        ICD9_DGNS_CD_9 as diag_code_9,
        ICD9_DGNS_CD_10 as diag_code_10,
        ICD9_PRCDR_CD_1 as proc_code_1,
        ICD9_PRCDR_CD_2 as proc_code_2,
        ICD9_PRCDR_CD_3 as proc_code_3,
        ICD9_PRCDR_CD_4 as proc_code_4,
        ICD9_PRCDR_CD_5 as proc_code_5,
        ICD9_PRCDR_CD_6 as proc_code_6
    from source

)

select * from renamed

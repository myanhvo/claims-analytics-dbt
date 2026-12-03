with b2008 as (
    select * from {{ ref('stg_cms__beneficiaries_2008') }}
),

b2009 as (
    select * from {{ ref('stg_cms__beneficiaries_2009') }}
),

b2010 as (
    select * from {{ ref('stg_cms__beneficiaries_2010') }}
),

combined as (
    select * from b2008
    union all
    select * from b2009
    union all
    select * from b2010
)

select * from combined
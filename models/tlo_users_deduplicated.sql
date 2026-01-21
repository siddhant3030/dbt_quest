{{ config(materialized='table') }}

with filtered_base as (
    select *
    from {{ ref('tlo_users_progress') }}
    where 1=1
),

ranked_users as (
    select
        a.*,
        row_number() over (
            partition by a.tlo_users_id
            order by a.sub_id, a.project_id, a.p_phase_id, a.prog_name
        ) as rn,
        row_number() over (
            partition by a.tlo_users_id, a.sub_id
            order by a.sub_id, a.project_id, a.p_phase_id, a.prog_name
        ) as rns
    from filtered_base a
    where 1=1
)

select *
from ranked_users
where rns = 1  -- Keep only first occurrence per user + subject combination

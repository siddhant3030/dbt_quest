{{ config(materialized='table') }}

with filtered_base as (
    select *
    from {{ source('quest_analytics', 'main_wcc') }}
    where 1=1
),

ranked_data as (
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
),

unique_records as (
    select *
    from ranked_data
    where case
        when exists (
            select 1
            from {{ source('quest_analytics', 'main_wcc') }} m
            where m.tlo_users_id = ranked_data.tlo_users_id
              and m.sub_id = ranked_data.sub_id
              and (m.project_id < ranked_data.project_id
                   or m.p_phase_id < ranked_data.p_phase_id
                   or m.prog_name < ranked_data.prog_name)
        ) then 'Duplicate'
        else 'Unique'
    end in ('Unique')
)

select
    sub_name,
    count(distinct case
        when c_overa_less_asses_c is not null then tlo_users_id
    end) as engaged_count,
    avg(cast(nullif(c_sub_w_less_asse_c, '') as float)) / nullif(avg(cast(nullif(a_sub_w_less_asse_c, '') as float)), 0) as completion_rate,
    avg(cast(nullif(avg_score_a, '') as float)) / 100 as avg_score,
    avg(cast(nullif(avg_rating_a, '') as float)) as avg_rating

from unique_records

group by sub_name
order by engaged_count desc
limit 10

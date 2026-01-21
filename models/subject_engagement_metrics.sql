{{ config(materialized='table') }}

select
    proj_name,
    centre_name,
    state_name,
    user_type,
    sub_name,
    gender,
    count(distinct case 
        when c_overa_less_asses_c is not null then tlo_users_id 
    end) as engaged_count,
    avg(cast(nullif(c_sub_w_less_asse_c, '') as float)) / nullif(avg(cast(nullif(a_sub_w_less_asse_c, '') as float)), 0) as completion_rate,
    avg(cast(nullif(avg_score_a, '') as float)) / 100 as avg_score,
    avg(cast(nullif(avg_rating_a, '') as float)) as avg_rating

from {{ ref('tlo_users_deduplicated') }}

group by proj_name, centre_name, state_name, user_type, sub_name, gender
order by engaged_count desc

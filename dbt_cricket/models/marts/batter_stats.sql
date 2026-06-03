
{{ config(materialized='table') }}

WITH balls AS (
    SELECT * FROM {{ ref('stg_ipl_balls') }}
)
SELECT
    striker AS batter,
    season,
    COUNT(*) AS balls_faced,
    SUM(runs_off_bat) AS runs_scored,
    SUM(is_four) AS fours,
    SUM(is_six) AS sixes,
    SUM(is_dot) AS dots,
    SUM(is_wicket) AS dismissals,
    ROUND(SUM(runs_off_bat) * 100.0 / NULLIF(COUNT(*), 0), 2) AS strike_rate,
    ROUND(SUM(runs_off_bat) * 1.0 / NULLIF(SUM(is_wicket), 0), 2) AS average
FROM balls
WHERE innings <= 2
GROUP BY 1, 2
ORDER BY runs_scored DESC

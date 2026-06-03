
WITH source AS (
    SELECT * FROM raw.ipl_balls
),
parsed AS (
    SELECT
        match_id,
        season,
        start_date,
        venue,
        innings::INTEGER AS innings,
        -- Extract over and ball from the 'ball' field (e.g., '0.1' -> over=0, ball=1)
        CAST(SPLIT_PART(ball, '.', 1) AS INTEGER) AS over_num,
        CAST(SPLIT_PART(ball, '.', 2) AS INTEGER) AS ball_num,
        batting_team,
        bowling_team,
        striker,
        non_striker,
        bowler,
        runs_off_bat::INTEGER AS runs_off_bat,
        extras::INTEGER AS extras,
        wides::INTEGER AS wides,
        noballs::INTEGER AS noballs,
        byes::INTEGER AS byes,
        legbyes::INTEGER AS legbyes,
        penalty::INTEGER AS penalty,
        wicket_type,
        player_dismissed,
        other_wicket_type,
        other_player_dismissed,
        -- Derived field: total_runs
        runs_off_bat::INTEGER + extras::INTEGER AS total_runs
    FROM source
),
final AS (
    SELECT
        *,
        CASE WHEN runs_off_bat = 4 AND extras = 0 THEN 1 ELSE 0 END AS is_four,
        CASE WHEN runs_off_bat = 6 AND extras = 0 THEN 1 ELSE 0 END AS is_six,
        CASE WHEN wicket_type IS NOT NULL THEN 1 ELSE 0 END AS is_wicket,
        CASE WHEN runs_off_bat = 0 AND extras = 0 AND wicket_type IS NULL THEN 1 ELSE 0 END AS is_dot
    FROM parsed
)
SELECT * FROM final

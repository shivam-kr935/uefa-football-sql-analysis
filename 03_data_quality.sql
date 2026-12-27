-- Goals with no scorer recorded
SELECT COUNT(*) AS goals_without_scorer FROM goals WHERE pid IS NULL;

-- Matches whose scoreline differs from the goal-level records
SELECT COUNT(*) AS mismatched_matches
FROM (SELECT m.match_id
      FROM matches m LEFT JOIN goals g ON g.match_id = m.match_id
      GROUP BY m.match_id, m.home_team_score, m.away_team_score
      HAVING COUNT(g.goal_id) <> m.home_team_score + m.away_team_score) x;

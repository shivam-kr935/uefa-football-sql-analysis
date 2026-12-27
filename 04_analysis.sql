-- Q1. Top scorer in each season
SELECT season, player, goals FROM (
  SELECT m.season, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS goals,
         RANK() OVER (PARTITION BY m.season ORDER BY COUNT(*) DESC) AS rnk
  FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.pid
  GROUP BY m.season, p.player_id, p.first_name, p.last_name) t
WHERE rnk = 1 ORDER BY season;

-- Q2. Goals by player and season
SELECT m.season, p.player_id, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS goals
FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.pid
GROUP BY m.season, p.player_id, p.first_name, p.last_name
ORDER BY m.season, goals DESC, player;

-- Q3. Goals in match mt403
SELECT COUNT(*) AS total_goals FROM goals WHERE match_id = 'mt403';

-- Q4. Top assist provider in each season
SELECT season, player, assists FROM (
  SELECT m.season, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS assists,
         RANK() OVER (PARTITION BY m.season ORDER BY COUNT(*) DESC) AS rnk
  FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.assist
  GROUP BY m.season, p.player_id, p.first_name, p.last_name) t
WHERE rnk = 1 ORDER BY season;

-- Q5. Players who scored in more than 10 matches
SELECT CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(DISTINCT g.match_id) AS matches_scored
FROM goals g JOIN players p ON p.player_id = g.pid
GROUP BY p.player_id, p.first_name, p.last_name
HAVING COUNT(DISTINCT g.match_id) > 10
ORDER BY matches_scored DESC, player;

-- Q6. Average goals per match by season (includes goalless draws)
SELECT season, ROUND(AVG(home_team_score + away_team_score), 2) AS avg_goals
FROM matches GROUP BY season ORDER BY season;

-- Q7. Total goals by season
SELECT season, SUM(home_team_score + away_team_score) AS total_goals
FROM matches GROUP BY season ORDER BY season;

-- Q8. Highest-scoring team across all seasons
SELECT team, goals FROM (
  SELECT team, SUM(scored) AS goals, RANK() OVER (ORDER BY SUM(scored) DESC) AS rnk
  FROM (SELECT home_team AS team, home_team_score AS scored FROM matches
        UNION ALL
        SELECT away_team, away_team_score FROM matches) s
  GROUP BY team) t
WHERE rnk = 1;

-- Q9. Stadium with the most goals in each season
SELECT season, stadium, goals FROM (
  SELECT season, stadium, SUM(home_team_score + away_team_score) AS goals,
         RANK() OVER (PARTITION BY season ORDER BY SUM(home_team_score + away_team_score) DESC) AS rnk
  FROM matches GROUP BY season, stadium) t
WHERE rnk = 1 ORDER BY season;

-- Q10. Highest-scoring match in each season
SELECT season, match_id, home_team, away_team, home_team_score, away_team_score FROM (
  SELECT *, RANK() OVER (PARTITION BY season ORDER BY home_team_score + away_team_score DESC) AS rnk
  FROM matches) t
WHERE rnk = 1 ORDER BY season, match_id;

DROP TABLE IF EXISTS goals, matches, players, teams, stadiums;

CREATE TABLE stadiums (name TEXT, city TEXT, country TEXT, capacity INTEGER);
CREATE TABLE teams    (team_name TEXT, country TEXT, home_stadium TEXT);
CREATE TABLE players  (player_id TEXT PRIMARY KEY, first_name TEXT, last_name TEXT,
    nationality TEXT, dob DATE, team TEXT, jersey_number NUMERIC, position TEXT,
    height NUMERIC, weight NUMERIC, foot TEXT);
CREATE TABLE matches  (match_id TEXT PRIMARY KEY, season TEXT, match_date DATE,
    home_team TEXT, away_team TEXT, stadium TEXT, home_team_score INTEGER,
    away_team_score INTEGER, penalty_shoot_out INTEGER, attendance INTEGER);
CREATE TABLE goals    (goal_id TEXT PRIMARY KEY, match_id TEXT, pid TEXT,
    duration INTEGER, assist TEXT, goal_desc TEXT);

CREATE INDEX idx_goals_match  ON goals (match_id);
CREATE INDEX idx_goals_pid    ON goals (pid);
CREATE INDEX idx_goals_assist ON goals (assist);

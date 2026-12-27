# ⚽ UEFA Football SQL Analysis

## 📌 Overview

A PostgreSQL project analysing six seasons of UEFA football data (2016–17 to 2021–22): 744 matches, 2,279 goal records, 2,769 players. It answers 10 questions on players, teams, matches and stadiums.

**Workflow:** define schema → load CSVs → check data quality → analyse.

## 📁 Project Structure

```text
uefa-football-sql-analysis/
├── data/
│   ├── goals.csv
│   ├── matches.csv
│   ├── players.csv
│   ├── stadiums.csv
│   └── teams.csv
├── docs/
│   ├── data_dictionary.md
│   └── project_brief.docx
├── sql/
│   ├── 01_schema.sql
│   ├── 02_load.sql
│   ├── 03_data_quality.sql
│   └── 04_analysis.sql
├── .gitignore
└── README.md
```

| Path | Purpose |
|---|---|
| `data/` | Source CSV files |
| `docs/` | Project brief and data dictionary |
| `sql/01_schema.sql` | Tables, keys and indexes |
| `sql/02_load.sql` | CSV import |
| `sql/03_data_quality.sql` | Consistency checks |
| `sql/04_analysis.sql` | The 10 analysis queries |

## 🗂️ Data Model

```mermaid
erDiagram
    MATCHES ||--o{ GOALS : contains
    PLAYERS |o--o{ GOALS : "scores or assists"
    TEAMS ||--o{ MATCHES : "plays in"
    STADIUMS ||--o{ MATCHES : hosts
```

These are logical relationships; the schema does not enforce foreign keys.

```sql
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
```

## 🚀 Run It

```bash
createdb uefa
psql -d uefa -f sql/01_schema.sql -f sql/02_load.sql
psql -d uefa -f sql/03_data_quality.sql -f sql/04_analysis.sql
```

Run from the repository root. `01_schema.sql` drops and recreates the project tables.

## ✅ Data Quality

- Every match scoreline agrees with its number of goal records.
- 103 goals have no recorded scorer, so player rankings cover recorded scorers only.
- Match dates use two formats; `02_load.sql` sets `datestyle` to read day before month.

## ❓ Questions, SQL and Answers

### Q1. Top scorer in each season

```sql
SELECT season, player, goals FROM (
  SELECT m.season, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS goals,
         RANK() OVER (PARTITION BY m.season ORDER BY COUNT(*) DESC) AS rnk
  FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.pid
  GROUP BY m.season, p.player_id, p.first_name, p.last_name) t
WHERE rnk = 1 ORDER BY season;
```

**Answer**

| season | player | goals |
|---|---|---|
| 2016-2017 | Cristiano Ronaldo | 12 |
| 2017-2018 | Cristiano Ronaldo | 15 |
| 2018-2019 | Lionel Messi | 12 |
| 2019-2020 | Robert Lewandowski | 15 |
| 2020-2021 | Erling Haaland | 10 |
| 2021-2022 | Karim Benzema | 15 |

**Why it matters:** Identifies each season's leading finisher; useful for awards content and scouting shortlists.

### Q2. Goals by player and season

```sql
SELECT m.season, p.player_id, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS goals
FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.pid
GROUP BY m.season, p.player_id, p.first_name, p.last_name
ORDER BY m.season, goals DESC, player;
```

**Answer**

Top 3 rows per season shown; the query returns every scorer.

| season | player | goals |
|---|---|---|
| 2016-2017 | Cristiano Ronaldo | 12 |
| 2016-2017 | Lionel Messi | 11 |
| 2016-2017 | Edinson Cavani | 8 |
| 2017-2018 | Cristiano Ronaldo | 15 |
| 2017-2018 | Mo Salah | 10 |
| 2017-2018 | Roberto Firmino | 10 |
| 2018-2019 | Lionel Messi | 12 |
| 2018-2019 | Robert Lewandowski | 8 |
| 2018-2019 | Cristiano Ronaldo | 6 |
| 2019-2020 | Robert Lewandowski | 15 |
| 2019-2020 | Erling Haaland | 10 |
| 2019-2020 | Serge Gnabry | 9 |
| 2020-2021 | Erling Haaland | 10 |
| 2020-2021 | Kylian Mbappé | 8 |
| 2020-2021 | Karim Benzema | 6 |
| 2021-2022 | Karim Benzema | 15 |
| 2021-2022 | Robert Lewandowski | 13 |
| 2021-2022 | Sébastien Haller | 12 |

**Why it matters:** Gives a full player scoring record, a base for comparing form across seasons.

### Q3. Goals in match mt403

```sql
SELECT COUNT(*) AS total_goals FROM goals WHERE match_id = 'mt403';
```

**Answer**

| total_goals |
|---|
| 4 |

**Why it matters:** A quick single-match check, useful for match reports and for validating data.

### Q4. Top assist provider in each season

```sql
SELECT season, player, assists FROM (
  SELECT m.season, CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(*) AS assists,
         RANK() OVER (PARTITION BY m.season ORDER BY COUNT(*) DESC) AS rnk
  FROM goals g JOIN matches m ON m.match_id = g.match_id JOIN players p ON p.player_id = g.assist
  GROUP BY m.season, p.player_id, p.first_name, p.last_name) t
WHERE rnk = 1 ORDER BY season;
```

**Answer**

| season | player | assists |
|---|---|---|
| 2016-2017 | Neymar | 9 |
| 2017-2018 | James Milner | 8 |
| 2018-2019 | Jordi Alba | 5 |
| 2018-2019 | Kylian Mbappé | 5 |
| 2018-2019 | Leroy Sané | 5 |
| 2018-2019 | Dušan Tadić | 5 |
| 2019-2020 | Kylian Mbappé | 6 |
| 2019-2020 | Ángel Di María | 6 |
| 2019-2020 | Robert Lewandowski | 6 |
| 2020-2021 | Juan Cuadrado | 6 |
| 2021-2022 | Bruno Fernandes | 7 |

**Why it matters:** Highlights creators, not only finishers; supports recruitment of playmakers.

### Q5. Players who scored in more than 10 matches

```sql
SELECT CONCAT_WS(' ', p.first_name, p.last_name) AS player, COUNT(DISTINCT g.match_id) AS matches_scored
FROM goals g JOIN players p ON p.player_id = g.pid
GROUP BY p.player_id, p.first_name, p.last_name
HAVING COUNT(DISTINCT g.match_id) > 10
ORDER BY matches_scored DESC, player;
```

**Answer**

25 players qualify. The first 10 are shown.

| player | matches_scored |
|---|---|
| Robert Lewandowski | 36 |
| Cristiano Ronaldo | 31 |
| Karim Benzema | 27 |
| Lionel Messi | 27 |
| Mo Salah | 27 |
| Kylian Mbappé | 25 |
| Sadio Mané | 20 |
| Raheem Sterling | 18 |
| Antoine Griezmann | 17 |
| Neymar | 17 |

**Why it matters:** Shows who scores consistently across many matches rather than in a few big games.

### Q6. Average goals per match by season (includes goalless draws)

```sql
SELECT season, ROUND(AVG(home_team_score + away_team_score), 2) AS avg_goals
FROM matches GROUP BY season ORDER BY season;
```

**Answer**

| season | avg_goals |
|---|---|
| 2016-2017 | 3.04 |
| 2017-2018 | 3.21 |
| 2018-2019 | 2.93 |
| 2019-2020 | 3.24 |
| 2020-2021 | 2.93 |
| 2021-2022 | 3.04 |

**Why it matters:** Tracks how attacking the competition is over time.

### Q7. Total goals by season

```sql
SELECT season, SUM(home_team_score + away_team_score) AS total_goals
FROM matches GROUP BY season ORDER BY season;
```

**Answer**

| season | total_goals |
|---|---|
| 2016-2017 | 380 |
| 2017-2018 | 401 |
| 2018-2019 | 366 |
| 2019-2020 | 386 |
| 2020-2021 | 366 |
| 2021-2022 | 380 |

**Why it matters:** Shows total scoring volume per season; read it with the average, as match counts differ.

### Q8. Highest-scoring team across all seasons

```sql
SELECT team, goals FROM (
  SELECT team, SUM(scored) AS goals, RANK() OVER (ORDER BY SUM(scored) DESC) AS rnk
  FROM (SELECT home_team AS team, home_team_score AS scored FROM matches
        UNION ALL
        SELECT away_team, away_team_score FROM matches) s
  GROUP BY team) t
WHERE rnk = 1;
```

**Answer**

| team | goals |
|---|---|
| Bayern München | 170 |

**Why it matters:** Benchmarks attacking strength. The total also reflects how many matches a team played.

### Q9. Stadium with the most goals in each season

```sql
SELECT season, stadium, goals FROM (
  SELECT season, stadium, SUM(home_team_score + away_team_score) AS goals,
         RANK() OVER (PARTITION BY season ORDER BY SUM(home_team_score + away_team_score) DESC) AS rnk
  FROM matches GROUP BY season, stadium) t
WHERE rnk = 1 ORDER BY season;
```

**Answer**

| season | stadium | goals |
|---|---|---|
| 2016-2017 | Signal Iduna Park | 26 |
| 2016-2017 | Santiago Bernabéu | 26 |
| 2017-2018 | Anfield | 24 |
| 2018-2019 | Etihad Stadium | 26 |
| 2019-2020 | Red Bull Arena | 27 |
| 2020-2021 | Red Bull Arena | 24 |
| 2021-2022 | Etihad Stadium | 25 |
| 2021-2022 | Allianz Arena | 25 |

**Why it matters:** Shows where scoring concentrates. More matches at a venue means more chances for goals.

### Q10. Highest-scoring match in each season

```sql
SELECT season, match_id, home_team, away_team, home_team_score, away_team_score FROM (
  SELECT *, RANK() OVER (PARTITION BY season ORDER BY home_team_score + away_team_score DESC) AS rnk
  FROM matches) t
WHERE rnk = 1 ORDER BY season, match_id;
```

**Answer**

| season | match_id | home_team | away_team | home_team_score | away_team_score |
|---|---|---|---|---|---|
| 2016-2017 | mt688 | Borussia Dortmund | Legia Warszawa | 8 | 4 |
| 2017-2018 | mt516 | Paris Saint-Germain | Celtic FC | 7 | 1 |
| 2018-2019 | mt396 | Paris Saint-Germain | Crvena Zvezda | 6 | 1 |
| 2018-2019 | mt478 | Manchester City | FC Schalke 04 | 7 | 0 |
| 2018-2019 | mt489 | Manchester City | Tottenham Hotspur | 4 | 3 |
| 2019-2020 | mt365 | FC Barcelona | Bayern München | 2 | 8 |
| 2020-2021 | mt131 | RB Salzburg | Bayern München | 2 | 6 |
| 2021-2022 | mt1 | Manchester City | RB Leipzig | 6 | 3 |

**Why it matters:** Surfaces standout fixtures for highlights and storytelling.

## 💡 Impact of the Analysis

| Audience | Possible use |
|---|---|
| Coaches and scouts | Shortlist consistent scorers and creators |
| Clubs | Benchmark attacking output |
| Media | Build season stories and match highlights |
| Analysts | Reuse the queries when new seasons are added |

**Limitations:** results are descriptive. Totals are not adjusted for matches or minutes played, and they do not show cause.

## 🛠️ Skills Demonstrated

Schema design, indexing, data quality checks, joins, aggregation, `UNION ALL`, subqueries and window functions.

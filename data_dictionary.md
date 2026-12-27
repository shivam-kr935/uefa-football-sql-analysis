# Data Dictionary

| File | Rows | Columns |
|---|---|---|
| `goals.csv` | 2,279 | goal_id, match_id, pid, duration (minute), assist, goal_desc |
| `matches.csv` | 744 | match_id, season, date, home_team, away_team, stadium, home_team_score, away_team_score, penalty_shoot_out, attendance |
| `players.csv` | 2,769 | player_id, first_name, last_name, nationality, dob, team, jersey_number, position, height, weight, foot |
| `stadiums.csv` | 86 | name, city, country, capacity |
| `teams.csv` | 74 | team_name, country, home_stadium |

`matches.csv` mixes two date formats (`DD-MM-YYYY` and `DD-Mon-YY`).

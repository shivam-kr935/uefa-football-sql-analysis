# ⚽ UEFA Football SQL Analysis

PostgreSQL analysis of six seasons (2016–17 to 2021–22): 744 matches and 2,279 goals.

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

## 🚀 Run It

```bash
createdb uefa
psql -d uefa -f sql/01_schema.sql -f sql/02_load.sql
psql -d uefa -f sql/03_data_quality.sql -f sql/04_analysis.sql
```

Run from the repository root. `01_schema.sql` drops and recreates the project tables.

## 📊 Key Findings

| Season | Top scorer | Goals | Avg goals / match |
|---|---|---|---|
| 2016–17 | Cristiano Ronaldo | 12 | 3.04 |
| 2017–18 | Cristiano Ronaldo | 15 | 3.21 |
| 2018–19 | Lionel Messi | 12 | 2.93 |
| 2019–20 | Robert Lewandowski | 15 | 3.24 |
| 2020–21 | Erling Haaland | 10 | 2.93 |
| 2021–22 | Karim Benzema | 15 | 3.04 |

- **Highest-scoring team:** Bayern München, 170 goals.
- **Most matches with a goal:** Robert Lewandowski, 36.

## ✅ Data Quality

- Match scorelines agree with goal-level record counts for every match.
- 103 goals have no recorded scorer, so player rankings cover recorded scorers only.

## 🛠️ SQL Techniques

Joins, aggregation, `UNION ALL`, subqueries, window functions (`RANK`), indexing.

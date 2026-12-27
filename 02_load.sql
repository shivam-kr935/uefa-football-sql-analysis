-- Run with psql from the repository root
SET datestyle = 'ISO, DMY';
\copy stadiums FROM 'data/stadiums.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy teams    FROM 'data/teams.csv'    WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy players  FROM 'data/players.csv'  WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy matches  FROM 'data/matches.csv'  WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy goals    FROM 'data/goals.csv'    WITH (FORMAT csv, HEADER, ENCODING 'UTF8')

# Spotify Advanced SQL Project and Query Optimization

**Project Category:** Advanced

## Overview
This project demonstrates advanced SQL skills by analyzing a Spotify dataset. It includes creating a database table, performing exploratory data analysis (EDA), and executing queries of varying complexity (easy, medium, and advanced). The goal is to extract valuable insights from music streaming data, such as track popularity, artist performance, and audio features.

The project covers:
- Database schema design
- Data cleaning and validation
- Aggregations, joins, subqueries, and window functions
- Query optimization techniques

## Dataset
The dataset used in this project is sourced from [Kaggle: Spotify Dataset](https://www.kaggle.com/datasets/sanjanchaudhari/spotify-dataset). It contains information about tracks, albums, artists, and various audio features.

### Table Schema
The main table `spotify` includes the following columns:
- `artist`: The performer of the track (VARCHAR(255))
- `track`: The name of the song (VARCHAR(255))
- `album`: The album to which the track belongs (VARCHAR(255))
- `album_type`: Type of album (e.g., single, album) (VARCHAR(50))
- `danceability`, `energy`, `loudness`, `speechiness`, `acousticness`, `instrumentalness`, `liveness`, `valence`: Audio features (FLOAT)
- `tempo`: Tempo in BPM (FLOAT)
- `duration_min`: Duration in minutes (FLOAT)
- `title`: Alternative title (VARCHAR(255))
- `channel`: Associated channel (VARCHAR(255))
- `views`: Number of views (FLOAT)
- `likes`: Number of likes (BIGINT)
- `comments`: Number of comments (BIGINT)
- `licensed`: Whether the track is licensed (BOOLEAN)
- `official_video`: Whether there's an official video (BOOLEAN)
- `stream`: Number of streams (BIGINT)
- `energy_liveness`: Combined metric (FLOAT)
- `most_played_on`: Platform where most played (VARCHAR(50))

```sql
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);
```

## Setup Instructions
1. **Download the Dataset**: Obtain the CSV file from the Kaggle link above.
2. **Database Setup**: Use a SQL database like PostgreSQL, MySQL, or SQLite.
3. **Create the Table**: Run the `CREATE TABLE` statement from `spotify_sql_proj.sql`.
4. **Import Data**: Load the dataset into the `spotify` table.
5. **Run Queries**: Execute the SQL queries provided in `spotify_sql_proj.sql`.

### Prerequisites
- A SQL database management system (e.g., PostgreSQL)
- SQL client or IDE (e.g., pgAdmin, DBeaver)
- Basic knowledge of SQL

## Exploratory Data Analysis (EDA)
The project starts with EDA to understand the data:
- Total number of records
- Distinct artists and albums
- Album types
- Duration statistics (max, min, handling invalid data)
- Channels and platforms

Data cleaning includes removing tracks with zero duration.

### EDA Queries
```sql
-- Total number of records
SELECT COUNT(*) FROM spotify;

-- Distinct artists
SELECT COUNT(DISTINCT artist) FROM spotify;

-- Distinct albums
SELECT COUNT(DISTINCT album) FROM spotify;

-- Album types
SELECT DISTINCT album_type FROM spotify;

-- Maximum duration
SELECT MAX(duration_min) FROM spotify;

-- Minimum duration
SELECT MIN(duration_min) FROM spotify;

-- Tracks with zero duration (before deletion)
SELECT track, album, artist FROM spotify 
WHERE duration_min = 0.0;

-- Delete invalid records
DELETE FROM spotify
WHERE duration_min = 0.0;

-- Verify deletion
SELECT track, album, artist FROM spotify 
WHERE duration_min = 0.0;

-- Distinct channels
SELECT DISTINCT channel FROM spotify;

-- Distinct platforms
SELECT DISTINCT most_played_on FROM spotify;
```

## Data Analysis Queries
Queries are categorized by difficulty level.

### Easy Category
1. Retrieve tracks with more than 1 billion streams.
   ```sql
   SELECT track FROM spotify WHERE stream > 1000000000;
   ```

2. List all albums with their artists.
   ```sql
   SELECT DISTINCT album, artist FROM spotify ORDER BY 1;
   ```

3. Total comments for licensed tracks.
   ```sql
   SELECT SUM(comments) AS total_comments FROM spotify WHERE licensed = TRUE;
   ```

4. Tracks from single-type albums.
   ```sql
   SELECT track FROM spotify WHERE album_type = 'single';
   ```

5. Number of tracks per artist.
   ```sql
   SELECT artist, COUNT(DISTINCT track) AS total_no_songs FROM spotify GROUP BY artist;
   ```

### Medium Category
1. Average danceability per album.
   ```sql
   SELECT album, AVG(danceability) AS average_danceability FROM spotify GROUP BY album ORDER BY average_danceability DESC;
   ```

2. Top 5 tracks by energy.
   ```sql
   SELECT track, energy_liveness FROM spotify ORDER BY energy_liveness DESC LIMIT 5;
   ```

3. Views and likes for official videos.
   ```sql
   SELECT track, SUM(views) AS total_views, SUM(likes) AS total_likes FROM spotify WHERE official_video = TRUE GROUP BY 1 ORDER BY 2 DESC;
   ```

4. Total views per album.
   ```sql
   SELECT album, track, SUM(views) AS total_views FROM spotify GROUP BY album, track ORDER BY SUM(views) DESC;
   ```

5. Tracks streamed more on Spotify than YouTube.
   ```sql
   SELECT * FROM (
   SELECT
       track, 
       COALESCE(SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END), 0) AS streamed_on_Youtube,
       COALESCE(SUM(CASE WHEN most_played_on = 'Spotify' THEN stream END), 0) AS streamed_on_Spotify
   FROM spotify
   GROUP BY track
   ) AS subq1
   WHERE streamed_on_Spotify > streamed_on_Youtube
   AND streamed_on_Youtube <> 0;
   ```

### Advanced Category
1. Top 3 most-viewed tracks per artist using window functions.
   ```sql
   SELECT * FROM (
   SELECT
       artist,
       track,
       SUM(views) AS total_views,
       DENSE_RANK() OVER (PARTITION BY artist ORDER BY SUM(views) DESC) AS rank
   FROM spotify
   GROUP BY artist, track
   ) AS ranking_table
   WHERE rank <= 3;
   ```

2. Tracks with liveness above average (multiple approaches).
   
   **Approach 1:**
   ```sql
   SELECT track, liveness FROM (
   SELECT 
       track,
       liveness,
       CASE 
           WHEN liveness > AVG(liveness) OVER() THEN 1
           ELSE 0
       END AS comparison
   FROM spotify
   ) AS answer 
   WHERE comparison = 1
   ORDER BY liveness DESC;
   ```
   
   **Approach 2:**
   ```sql
   SELECT track, liveness
   FROM (
   SELECT 
       track,
       liveness,
       AVG(liveness) OVER () AS global_avg
   FROM spotify
   ) AS answer 
   WHERE liveness > global_avg
   ORDER BY liveness DESC;
   ```
   
   **Approach 3:**
   ```sql
   SELECT track, liveness
   FROM spotify
   WHERE liveness > (SELECT AVG(liveness) FROM spotify)
   ORDER BY liveness DESC;
   ```

3. Energy difference per album using CTE.
   ```sql
   WITH cte AS (
   SELECT 
       album,
       MAX(energy) AS max_energy,
       MIN(energy) AS min_energy
   FROM spotify
   GROUP BY album
   ) 
   SELECT 
       album,
       max_energy - min_energy AS energy_diff
   FROM cte
   ORDER BY 2 DESC;
   ```

4. Find tracks where the energy-to-liveness ratio is greater than 1.2.
   ```sql
   select * 
    from (
    select 
    	track,
    	energy,
    	liveness,
    	energy/liveness as ratio
    from spotify
    ) as sub_q
    where ratio >1.2
    order by ratio desc

   ```

5. Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.
   ```sql
    select
    	track,
    	views,
    	likes,
    	sum(likes) over (order by views desc) as cumulative_likes
    from spotify
    order by views desc
   ```

## Query Optimization
For performance:
- Use indexes on key columns (e.g., `artist`, `album`).
- Analyze query execution plans with `EXPLAIN`.
- Optimize aggregations and joins.

### Query Optimization Code
```sql
-- Query Optimization

-- Before index: et- 14.765ms, pt- 0.287ms
EXPLAIN ANALYZE
SELECT 
    artist,
    track,
    views
FROM spotify
WHERE artist = 'Gorillaz'
    AND most_played_on = 'Youtube'
ORDER BY stream DESC LIMIT 25;

-- Create index
CREATE INDEX artist_index ON spotify(artist);

-- After index: et- 0.332ms, pt- 0.433ms
EXPLAIN ANALYZE
SELECT 
    artist,
    track,
    views
FROM spotify
WHERE artist = 'Gorillaz'
    AND most_played_on = 'Youtube'
ORDER BY stream DESC LIMIT 25;
```

## Usage
- Clone this repository.
- Set up your database.
- Run the SQL file in your SQL client.
- Modify queries as needed for further analysis.

## Contributing
Feel free to contribute by adding more queries or optimizations.


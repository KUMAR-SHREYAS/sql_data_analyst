-- Advanced SQL
-- create table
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

--EDA
SELECT COUNT(*) FROM spotify;

SELECT COUNT(distinct artist) FROM spotify;

SELECT COUNT(distinct album) FROM spotify;

SELECT distinct album_types FROM spotify;

select max(duration_min) from spotify;

select min(duration_min) from spotify;-- some songs have 0 duration, not possible

select track,album,artist from spotify 
where duration_min = 0.0;

delete from spotify
where duration_min = 0.0;

select track,album,artist from spotify 
where duration_min = 0.0;

select distinct channel from spotify;

select distinct most_played_on from spotify;

-- -----------------------------
-- Data Analysis - Easy Category 
-- -----------------------------

-- Q1 Retrieve the names of all tracks that have more than 1 billion streams.
select track from spotify where stream > 1000000000;

-- Q2 List all albums along with their respective artists.
select distinct album, artist from spotify order by 1;

-- Q3 Get the total number of comments for tracks where licensed = TRUE.
select sum(comments) as total_comments from spotify where licensed  = TRUE;

-- Q4 Find all tracks that belong to the album type single.
select track from spotify where album_type = 'single';

-- Q5 Count the total number of tracks by each artist.
select artist, count(distinct track) as total_no_songs from spotify group by artist;


-- -----------------------------
-- Data Analysis - Medium Category 
-- -----------------------------

-- Q6 Calculate the average danceability of tracks in each album.
select album, avg(danceability) as average_danceability from spotify group by album order by average_danceability desc;

-- Q7 Find the top 5 tracks with the highest energy values.
select track, energy_liveness from spotify order by energy_liveness desc limit 5;

-- Q8 List all tracks along with their views and likes where official_video = TRUE
select track, sum(views) as total_views, sum(likes) as total_likes from spotify where official_video =TRUE group by 1 order by 2 desc;

-- Q9 For each album, calculate the total views of all associated tracks.
select album, track, sum(views) as total_views from spotify group by album, track order by sum(views) desc;

-- Q10 Retrieve the track names that have been streamed on Spotify more than YouTube
select * from
(select
	track, 
	coalesce(sum(case when most_played_on = 'Youtube' then stream end),0) as streamed_on_Youtube,
	coalesce(sum(case when most_played_on = 'Spotify' then stream end),0) as streamed_on_Spotify
from spotify
group by track
) as subq1
where streamed_on_Spotify > streamed_on_Youtube
and streamed_on_Youtube <> 0

-- -----------------------------
-- Data Analysis - Hard Category 
-- -----------------------------

-- Q11 








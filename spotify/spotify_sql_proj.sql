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
-- 1. 
-- 2. 
-- 3. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
-- WITH cte
-- AS
-- (SELECT 
-- 	album,
-- 	MAX(energy) as highest_energy,
-- 	MIN(energy) as lowest_energery
-- FROM spotify
-- GROUP BY 1
-- )
-- SELECT 
-- 	album,
-- 	highest_energy - lowest_energery as energy_diff
-- FROM cte
-- ORDER BY 2 DESC

-- 4. 
-- 5. Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.

-- Q11 Find the top 3 most-viewed tracks for each artist using window functions. 

select * from(
select
 	artist,
	 track,
	 sum(views) as total_views,
	 dense_rank() over (partition by artist order by sum(views) desc) as rank
from spotify
group by artist, track
) as ranking_table
where rank<=3

-- Q12 Write a query to find tracks where the liveness score is above the average.


-- Approach 1


-- select track, liveness from (
-- select 
-- 	track,
-- 	liveness,
-- 	case 
-- 		when liveness > avg(liveness) over() then 1
-- 		else 0
-- 	end as comparison
-- from spotify
-- ) as answer 
-- where comparison = 1
-- order by  liveness desc


-- Approach 2


-- select track,liveness
-- from (
-- select 
-- 	track,
-- 	liveness,
-- 	avg(liveness) over () as global_avg
-- from spotify
-- ) as answer 
-- where liveness > global_avg
-- order by liveness desc



-- Approach 3

select track, liveness
from spotify
where liveness > (select avg(liveness) from spotify)
order by liveness desc


-- Q13 Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
with cte 
as (
select 
	album,
	max(energy) as max_energy,
	min(energy) as min_energy
from spotify
group by album -- for each album find max - min of track energy level
) 
select 
	album,
	max_energy - min_energy as energy_diff
from cte
order by 2 desc

-- Q14 Find tracks where the energy-to-liveness ratio is greater than 1.2.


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



-- Q15 Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.

select
	track,
	views,
	likes,
	sum(likes) over (order by views desc) as cumulative_likes
from spotify
order by views desc


-- Query Optimization

explain analyze --before :- et- 14.765ms , pt- 0.287ms
--after query optim :- et - 0.332ms pt, 0.433ms
select 
	artist,
	track,
	views
from spotify
where artist = 'Gorillaz'
	and 
	most_played_on = 'Youtube'
order by stream desc limit 25

create index artist_index on spotify(artist)








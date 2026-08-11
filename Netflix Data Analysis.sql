create database netflix;
use netflix;

select * from netflix_titles;

-- Step 1: Data Cleaning

-- Total records
select count(*)
from netflix_titles;

-- Check null values
select
sum(case when show_id is null then 1 else 0 end) as show_id_null,
sum(case when `type` is null then 1 else 0 end) as type_null,
sum(case when title is null then 1 else 0 end) as title_null,
sum(case when director is null then 1 else 0 end) as director_null,
sum(case when cast is null then 1 else 0 end) as cast_null,
sum(case when country is null then 1 else 0 end) as country_null,
sum(case when date_added is null then 1 else 0 end) as date_added_null,
sum(case when release_year is null then 1 else 0 end) as release_year,
sum(case when rating is null then 1 else 0 end) as rating_null,
sum(case when duration is null then 1 else 0 end) as duration,
sum(case when listed_in is null then 1 else 0 end) as listed_in,
sum(case when `description` is null then 1 else 0 end) as description_null
from netflix_titles;

-- Blank values
select * 
from netflix_titles
where title = ''
or director = ''
or country = '';

-- For a Netflix dataset project, usually we do not delete these rows because missing director/country information 
-- is still useful for analysis.
 -- We replace blanks with NULL and handle them during analysis.
 
 update netflix_titles
 set title = null
 where title = '';

 update netflix_titles
 set director = null
 where director = '';
 
  update netflix_titles
 set country = null
 where country = '';
 
 select * from netflix_titles;
 
 -- Duplicate check
 select *,
 count(*) as cnt
 from netflix_titles
 group by show_id, `type`, title, director, cast, country, date_added, release_year, rating, duration, listed_in, `description`
 having count(*) > 1;
 
 -- Step 2: Business Problems
 
 -- 1. Find content added in the last 5 years.
 select * 
 from netflix_titles
 where str_to_date(date_added, '%M %d,%Y') >= date_sub(curdate(), interval 5 year);

-- 2. Find directors with the highest Netflix presence
select 
director,
count(*) as total_content
from netflix_titles
where director is not null
group by director
order by total_content desc;

-- 3. Find genre-wise content distribution
select
listed_in,
count(*) as genre
from netflix_titles
group by listed_in
order by genre desc;

-- Find TV shows with more than 5 seasons
select 
title,
duration
from netflix_titles
where `type` = 'TV Show'
and cast(substring_index(duration, ' ', 1) as unsigned) > 5;

-- 5. Count number of content items in each genre
select
listed_in as genre,
count(*) as total_content
from netflix_titles
group by genre
order by total_content desc;

-- 6. Find each year and average number of content releases by India
select
release_year,
count(*) as total_india_content,
avg(count(*)) over() as average_release
from netflix_titles
where country like '%India%'
and release_year is not null
group by release_year
order by release_year;

-- 7. List all movies that are documentaries
select 
`type`,
title,
listed_in
from netflix_titles
where `type` = 'Movie'
and listed_in like '%Documentaries%';

-- 8. Find how many movies Salman Khan appeared in during the last 10 years
select 
title,
release_year,
`cast`
from netflix_titles
where `type` = 'Movie'
and `cast` like '%Salman Khan%'
and release_year >= year(curdate()) - 10;

-- 9. Top 10 actors who appeared in the highest number of movies produced in India
select
`cast`,
count(*) as movie_count
from netflix_titles
where `type` = 'Movie'
and country like '%India%'
group by `cast`
order by movie_count desc
limit 10;

-- 10. Categorize content based on "kill" and "violence" keywords
With new_table as 
(
select
title,
`description`,
case
when `description` like '%kill%'
or `description` like '%violence%'
then 'sensitive content'
else 'safe content'
end as category
from netflix_titles
)
select 
category,
count(*) as total_content
from new_table
group by 1;

-- 11. Analyze Netflix content growth over time and find year with highest additions
with yearly_content as
(
select
release_year,
count(*) as total_content
from netflix_titles
group by release_year
)
select
release_year,
total_content,
rank() over(order by total_content desc) as content_rank
from yearly_content
order by release_year;

-- 12. Countries dominating Netflix catalog and percentage contribution
select 
country,
count(*) as total_content,
round(
(count(*) * 100.0 / (select count(*) from netflix_titles)), 2
) as percentage_contribution
from netflix_titles
where country is not null
group by country
order by total_content desc
limit 10;

-- 13. Movie vs TV Show distribution
select
`type`,
count(*) as total_content
from netflix_titles
group by `type`;

-- 14. Top 10 countries by content
select
country,
count(*) total_content
from netflix_titles
where country is not null
group by country
order by total_content desc
limit 10;

-- 15. Highest-rated content category
select 
rating,
count(*) as total_content
from netflix_titles
group by rating
order by total_content desc
limit 1;

-- 16. Longest movie on Netflix
select
title,
duration
from netflix_titles
where `type` = 'Movie'
order by
cast(substring_index(duration, ' ', 1) as unsigned) desc
limit 1;

-- 17. Oldest movie available
select
title,
release_year
from netflix_titles
where `type` = 'Movie'
order by release_year asc
limit 10;

-- 18. Most common movie rating
select
rating,
count(*) as total_rating
from netflix_titles
where `type` = 'Movie'
group by rating
order by total_rating desc
limit 1;

-- 19. Average movie duration
select
avg
(
cast(substring_index(duration, ' ', 1) as unsigned)
) as average_movie_duration
from netflix_titles
where `type` = 'Movie';

-- 20. Find content without a director
select
title,
`type`
from netflix_titles
where director is null
or director = '';

-- 21. Most common genre
select 
listed_in as genre,
count(*) as total_content
from netflix_titles
group by genre
order by total_content desc
limit 1;

-- 22. Find multi-country productions
select
title,
country
from netflix_titles
where country like '%,%';
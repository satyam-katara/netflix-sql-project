select * from [dbo].[netflix_titles]

select COUNT(*) from [dbo].[netflix_titles]

select distinct type from [dbo].[netflix_titles]

--Bussiness Problems
-- 15 Business Problems & Solutions

--1. Count the number of Movies vs TV Shows

select type,count(*) from [dbo].[netflix_titles]
group by type

--2. Find the most common rating for movies and TV shows

SELECT type, rating,COUNT(*) AS total
FROM netflix_titles
GROUP BY type, rating
ORDER BY type, total DESC


--3. List all movies released in a specific year (e.g., 2020)

select title,release_year,type  from netflix_titles
where release_year = 2020 and type = 'Movie'

--4. Find the top 5 countries with the most content on Netflix

select country,count(show_id) from netflix_titles
group by country

--5. Identify the longest movie

SELECT TOP 1 *
FROM netflix_titles
WHERE type = 'Movie'
order by duration desc

--6. Find content added in the last 5 years

SELECT *
FROM netflix_titles
WHERE TRY_CONVERT(date, date_added) >= DATEADD(YEAR, -5, GETDATE());

--7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT n.*
FROM netflix_titles AS n
CROSS APPLY STRING_SPLIT(n.director, ',') AS s
WHERE LTRIM(RTRIM(s.value)) = 'Rajiv Chilaka';

-- 8. List all TV shows with more than 5 seasons

SELECT *
FROM netflix_titles
WHERE type = 'TV Show'
  AND CAST(LEFT(duration, CHARINDEX(' ', duration) - 1) AS INT) > 5;


-- 9. Count the number of content items in each genre

SELECT
    LTRIM(RTRIM(s.value)) AS genre,
    COUNT(*) AS total_content
FROM netflix_titles n
CROSS APPLY STRING_SPLIT(n.listed_in, ',') AS s
GROUP BY LTRIM(RTRIM(s.value))
ORDER BY total_content DESC;


-- 10. Find each year and the average numbers of content release by India on netflix. 
-- return top 5 year with highest avg content release !


SELECT TOP 5
    country,
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        COUNT(show_id) * 100.0 /
        (SELECT COUNT(show_id)
         FROM netflix_titles
         WHERE country = 'India'),
        2
    ) AS avg_release
FROM netflix_titles
WHERE country = 'India'
GROUP BY country, release_year
ORDER BY avg_release DESC;

-- 11. List all movies that are documentaries
SELECT * FROM netflix_titles
WHERE listed_in LIKE '%Documentaries'



-- 12. Find all content without a director
SELECT * FROM netflix_titles
WHERE director IS NULL


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT *
FROM netflix_titles
WHERE [cast] LIKE '%Salman Khan%'
  AND release_year >= YEAR(GETDATE()) - 10;


-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.



SELECT TOP 10
    LTRIM(RTRIM(s.value)) AS actor,
    COUNT(*) AS total_titles
FROM netflix_titles AS n
CROSS APPLY STRING_SPLIT(n.[cast], ',') AS s
WHERE n.country LIKE '%India%'
GROUP BY LTRIM(RTRIM(s.value))
ORDER BY total_titles DESC;

/*
Question 15:
Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
the description field. Label content containing these keywords as 'Bad' and all other 
content as 'Good'. Count how many items fall into each category.
*/


SELECT
    category,
    type,
    COUNT(*) AS content_count
FROM
(
    SELECT
        *,
        CASE
            WHEN description LIKE '%kill%'
              OR description LIKE '%violence%'
            THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix_titles
) AS categorized_content
GROUP BY category, type
ORDER BY type;



-- End of reports

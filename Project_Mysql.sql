use imdb;
select * from movie;
select * from genre;
select * from director_mapping;
select * from role_mapping;
select * from names;
select * from ratings;

# 1: count total number of records in each table
delimiter //

create procedure count_all_table_records()
begin
select 'movie' as table_name, count(*) from movie
union all select 'genre', count(*) from genre
union all select 'director_mapping', count(*) from director_mapping
union all select 'role_mapping', count(*) from role_mapping
union all select 'names', count(*) from names
union all select 'ratings', count(*) from ratings;
end //

delimiter ;
call count_all_table_records();

# 2: show nulls in each column of movie table
select * from (
    select 'title' as column_name, sum(title is null) as null_count from movie
    union all select 'year', sum(year is null) from movie
    union all select 'duration', sum(duration is null) from movie
    union all select 'country', sum(country is null) from movie
    union all select 'income', sum(worlwide_gross_income is null) from movie
    union all select 'languages', sum(languagess is null) from movie
    union all select 'production_company', sum(production_company is null) from movie
) as nulls
where null_count > 0;

# 3: total movies per year and per month
select year, month(date_published) as month, count(*) as total from movie group by year, month order by year, month;

# 4: count movies from usa or india in 2019
select count(*) from movie where year = 2019 and country in ('usa', 'india');

# 5: unique genres and single-genre movie count
select count(*) as one_genre_movies from (
select movie_id from genre group by movie_id having count(*) = 1) as single;

# 6: genre with highest total movies
select genre, count(*) as total from genre group by genre order by total desc limit 1;

# 7: average movie duration for each genre
select g.genre, avg(m.duration) from movie m join genre g on m.id = g.movie_id group by g.genre;

# 8: actors with 3+ low-rated movies
select n.name, count(*) from names n join role_mapping rm on n.id = rm.name_id
join ratings r on rm.id = r.movie_id where r.avg_rating < 5 and rm.category = 'actor' group by n.name having count(*) > 3;

# 9: min and max of ratings columns
select min(avg_rating), max(avg_rating), min(total_votes), max(total_votes), min(median_rating), max(median_rating) from ratings;

# 10: top 10 movies by average rating
select m.title, r.avg_rating from movie m join ratings r on m.id = r.movie_id order by r.avg_rating desc limit 10;

# 11: group ratings by median
select median_rating, count(*) from ratings group by median_rating order by median_rating;

# 12: mar 2017 usa movies in genre with >1000 votes
select count(distinct m.id) from movie m join ratings r on m.id = r.movie_id join genre g on m.id = g.movie_id
where m.country = 'usa' and m.year = 2017 and month(m.date_published) = 3 and r.total_votes > 1000;

# 13: movies with title starting 'the' and rating > 8
select m.title from movie m join ratings r on m.id = r.movie_id
where m.title like 'the %' and r.avg_rating > 8;

# 14: movies between dates with median 8
select count(*) from movie join ratings on movie.id=ratings.movie_id where date_published between '2018-04-01' and '2019-04-01' and median_rating=8;

# 15: compare avg votes (german vs italian)
select country, avg(r.total_votes) from movie m join ratings r on m.id = r.movie_id where country in ('germany', 'italy') group by country;

# 16: check nulls in names table
select 'name',count(*) from names where name is null
union all select 'date_of_birth',count(*) from names where date_of_birth is null
union all select 'height',count(*) from names where height is null
union all select 'known_for_movies',count(*) from names where known_for_movies is null;

# 17: top 2 actors with median rating ≥ 8
select n.name, count(*) as high_rating_movies from names n join role_mapping rm on n.id = rm.name_id join ratings r on rm.movie_id = r.movie_id 
where r.median_rating >= 8 and rm.category = 'actor' group by n.name order by high_rating_movies desc limit 2;


# 18: top 3 production companies by votes
select m.production_company, sum(r.total_votes) as total_votes from movie m
join ratings r on m.id = r.movie_id group by m.production_company order by total_votes desc limit 3;

# 19: directors who worked on >3 movies
select n.name, count(*) from names n join director_mapping d on n.id = d.name_id
group by n.name having count(*) > 3;

# 20: avg height by role
select rm.category, avg(n.height) from names n join role_mapping rm on n.id = rm.name_id
where rm.category in ('actor', 'actress') group by rm.category;

# 21: 10 oldest movies
select m.title, m.country, n.name as director from movie m join director_mapping d on m.id = d.movie_id join names n on d.name_id = n.id order by m.year asc limit 10;

# 22: top 5 movies by votes with genres
select m.title, r.total_votes, group_concat(g.genre) as genres from movie m join ratings r on m.id = r.movie_id 
join genre g on m.id = g.movie_id group by m.id order by r.total_votes desc limit 5;

# 23: longest movie with genre and company
select m.title, m.duration, g.genre, m.production_company from movie m join genre g on m.id = g.movie_id order by m.duration desc limit 1;

# 24: votes for 2018 movies
select m.title, r.total_votes from movie m join ratings r on m.id = r.movie_id where m.year = 2018;

# 25: most common movie languages
select languages, count(*) as count from movie group by languages order by count desc limit 1;


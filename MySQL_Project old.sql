# 1. count total number of records in each table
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

select * from (
    select 'title' as column_name, sum(title is null) as null_count from movie
    union all select 'year', sum(year is null) from movie
    union all select 'duration', sum(duration is null) from movie
    union all select 'country', sum(country is null) from movie
    union all select 'income', sum(income is null) from movie
    union all select 'language', sum(language is null) from movie
    union all select 'production_company', sum(production_company is null) from movie
) as nulls
where null_count > 0;

call count_all_table_records();


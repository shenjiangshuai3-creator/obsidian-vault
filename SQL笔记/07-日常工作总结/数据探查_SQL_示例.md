# 数据探查 SQL 示例

适用于检查 `data_linke_author_wide` 这类宽表字段完整性。

## 1. 看两列是否都有值
```sql
select
  count(*) as total_rows,
  sum(case when city_name is not null and trim(city_name) <> '' then 1 else 0 end) as city_name_filled,
  sum(case when resident_city_name is not null and trim(resident_city_name) <> '' then 1 else 0 end) as resident_city_name_filled,
  sum(case when city_name is null or trim(city_name) = '' then 1 else 0 end) as city_name_missing,
  sum(case when resident_city_name is null or trim(resident_city_name) = '' then 1 else 0 end) as resident_city_name_missing
from data_linke_author_wide;
```

## 2. 查哪些行缺字段
```sql
select *
from data_linke_author_wide
where city_name is null or trim(city_name) = ''
   or resident_city_name is null or trim(resident_city_name) = '';
```

## 3. 查两列是否每行都同时有值
```sql
select count(*) as both_filled_rows
from data_linke_author_wide
where city_name is not null and trim(city_name) <> ''
  and resident_city_name is not null and trim(resident_city_name) <> '';
```

"Количество персонажей в границах муниципальных образований"
EXPLAIN ANALYZE
SELECT
    m.id,
    m.name,
    COUNT(c.id) AS total_characters
FROM public.municipal_entity m
LEFT JOIN public."character" c
    ON c.latitude BETWEEN m.min_latitude AND m.max_latitude
   AND c.longitude BETWEEN m.min_longitude AND m.max_longitude
GROUP BY m.id, m.name
ORDER BY total_characters DESC;
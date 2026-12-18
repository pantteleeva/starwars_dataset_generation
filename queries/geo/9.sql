"Количество персонажей в границах муниципальных образований"
EXPLAIN ANALYZE
SELECT
    m.id,
    m.name,
    COUNT(c.id) AS total_characters
FROM public.municipal_entity m
LEFT JOIN public."character" c
    ON c.geom::geometry &&
       ST_MakeEnvelope(
           m.min_longitude,
           m.min_latitude,
           m.max_longitude,
           m.max_latitude,
           4326
       )
GROUP BY m.id, m.name
ORDER BY total_characters DESC;

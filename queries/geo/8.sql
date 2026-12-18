"Топ-10 населённых пунктов по количеству персонажей"
EXPLAIN ANALYZE
SELECT
    s.id,
    s.name,
    COUNT(c.id) AS total_characters
FROM public.settlement s
LEFT JOIN public."character" c
    ON c.id_settlement = s.id
GROUP BY s.id, s.name
ORDER BY total_characters DESC
LIMIT 10;
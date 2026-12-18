"Количество персонажей по фракциям в радиусе 10 км от Печоры"
EXPLAIN ANALYZE
SELECT f.id, f.name AS fraction,
       COUNT(c.id) AS total_characters
FROM public."character" c
JOIN public.fraction f ON f.id = c.id_fraction
WHERE ST_DWithin(
    c.geom,
    ST_SetSRID(ST_MakePoint(57.2244, 65.1472), 4326)::geography,
    10000
)
GROUP BY f.id, f.name
ORDER BY total_characters DESC;
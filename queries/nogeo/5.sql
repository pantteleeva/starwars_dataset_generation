"Количество персонажей по фракциям в радиусе 10 км от Печоры"
EXPLAIN ANALYZE
SELECT f.id, f.name AS fraction,
       COUNT(c.id) AS total_characters
FROM public."character" c
JOIN public.fraction f ON f.id = c.id_fraction
WHERE c.latitude BETWEEN 65.1472 - 10000 / 111000.0 AND 65.1472 + 10000 / 111000.0
  AND c.longitude BETWEEN 57.2244 - 10000 / (111000.0 * COS(RADIANS(65.1472))) AND 57.2244 + 10000 / (111000.0 * COS(RADIANS(65.1472)))
  AND 6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(c.latitude - 65.1472) / 2), 2) +
           COS(RADIANS(65.1472)) *
           COS(RADIANS(c.latitude)) *
           POWER(SIN(RADIANS(c.longitude - 57.2244) / 2), 2)
       )) <= 10000
GROUP BY f.id, f.name
ORDER BY total_characters DESC;

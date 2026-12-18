"10 ближайших артефактов к Воркуте"
EXPLAIN ANALYZE
SELECT a.id, a.name_rus,
       6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(a.latitude - 67.4988) / 2), 2) +
           COS(RADIANS(67.4988)) *
           COS(RADIANS(a.latitude)) *
           POWER(SIN(RADIANS(a.longitude - 64.0451) / 2), 2)
       )) AS distance_m
FROM public.artifact a
ORDER BY distance_m
LIMIT 10;
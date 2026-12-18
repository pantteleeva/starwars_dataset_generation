"Поиск звездолётов фракции в радиусе 50 км от Сыктывкара"
EXPLAIN ANALYZE
SELECT
    s.id,
    s.name_rus,
    f.name AS fraction,
    6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(s.latitude - 61.6688) / 2), 2) +
           COS(RADIANS(61.6688)) *
           COS(RADIANS(s.latitude)) *
           POWER(SIN(RADIANS(s.longitude - 50.8364) / 2), 2)
       )) AS distance_m
FROM public.starship s
JOIN public.fraction f ON f.id = s.id_fraction
WHERE s.id_fraction = 1
  AND s.latitude BETWEEN 61.6688 - 50000 / 111000.0 AND 61.6688 + 50000 / 111000.0
  AND s.longitude BETWEEN 50.8364 - 50000 / (111000.0 * COS(RADIANS(61.6688))) AND 50.8364 + 50000 / (111000.0 * COS(RADIANS(61.6688)))
  AND 6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(s.latitude - 61.6688) / 2), 2) +
           COS(RADIANS(61.6688)) *
           COS(RADIANS(s.latitude)) *
           POWER(SIN(RADIANS(s.longitude - 50.8364) / 2), 2)
       )) <= 50000
ORDER BY distance_m
LIMIT 20;

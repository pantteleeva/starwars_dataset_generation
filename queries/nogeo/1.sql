"Поиск персонажей в радиусе 5 км от Сыктывкара"
EXPLAIN ANALYZE
SELECT c.id, c.name_rus, c.latitude, c.longitude,
       6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(c.latitude - 61.6688) / 2), 2) +
           COS(RADIANS(61.6688)) *
           COS(RADIANS(c.latitude)) *
           POWER(SIN(RADIANS(c.longitude - 50.8364) / 2), 2)
       )) AS distance_m
FROM public."character" c
WHERE c.latitude BETWEEN 61.6688 - 5000 / 111000.0 AND 61.6688 + 5000 / 111000.0
  AND c.longitude BETWEEN 50.8364 - 5000 / (111000.0 * COS(RADIANS(61.6688))) AND 50.8364 + 5000 / (111000.0 * COS(RADIANS(61.6688)))
  AND 6371000 * 2 * ASIN(SQRT(
           POWER(SIN(RADIANS(c.latitude - 61.6688) / 2), 2) +
           COS(RADIANS(61.6688)) *
           COS(RADIANS(c.latitude)) *
           POWER(SIN(RADIANS(c.longitude - 50.8364) / 2), 2)
       )) <= 5000;

"Поиск персонажей в радиусе 5 км от Сыктывкара"
EXPLAIN ANALYZE
SELECT c.id, c.name_rus, c.latitude, c.longitude
FROM public."character" c
WHERE ST_DWithin(
    c.geom,
    ST_SetSRID(ST_MakePoint(50.8364, 61.6688), 4326)::geography,
    5000
);

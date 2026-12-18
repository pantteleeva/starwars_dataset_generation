"10 ближайших артефактов к Воркуте"
EXPLAIN ANALYZE
SELECT a.id, a.name_rus,
       ST_Distance(
           a.geom,
           ST_SetSRID(ST_MakePoint(64.0451, 67.4988), 4326)::geography
       ) AS distance_m
FROM public.artifact a
ORDER BY a.geom <-> 
    ST_SetSRID(ST_MakePoint(64.0451, 67.4988), 4326)::geography
LIMIT 10;
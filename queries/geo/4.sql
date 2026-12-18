"20 ближайших звездолётов определённой фракции"
EXPLAIN ANALYZE
SELECT s.id, s.name_rus, f.name AS fraction,
       ST_Distance(
           s.geom,
           ST_SetSRID(ST_MakePoint(50.8364, 61.6688), 4326)::geography
       ) AS distance_m
FROM public.starship s
JOIN public.fraction f ON f.id = s.id_fraction
WHERE s.id_fraction = 1
ORDER BY s.geom <-> 
    ST_SetSRID(ST_MakePoint(50.8364, 61.6688), 4326)::geography
LIMIT 20;
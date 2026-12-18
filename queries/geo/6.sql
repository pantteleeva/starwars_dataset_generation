"Ближайший населённый пункт для каждого звездолёта"
EXPLAIN ANALYZE
SELECT s.id, s.name_rus,
       nearest.name AS settlement,
       nearest.distance_m
FROM public.starship s
CROSS JOIN LATERAL (
    SELECT p.name,
           ST_Distance(s.geom, p.geom) AS distance_m
    FROM public.settlement p
    ORDER BY s.geom <-> p.geom
    LIMIT 1
) nearest;
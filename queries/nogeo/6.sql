"Ближайший населённый пункт для каждого звездолёта"
EXPLAIN ANALYZE
SELECT
    s.id,
    s.name_rus,
    nearest.name AS settlement,
    nearest.distance_m
FROM public.starship s
CROSS JOIN LATERAL (
    SELECT
        p.name,
        6371000 * 2 * ASIN(SQRT(
            POWER(SIN(RADIANS(p.latitude - s.latitude) / 2), 2) +
            COS(RADIANS(s.latitude)) *
            COS(RADIANS(p.latitude)) *
            POWER(SIN(RADIANS(p.longitude - s.longitude) / 2), 2)
        )) AS distance_m
    FROM public.settlement p
    ORDER BY distance_m
    LIMIT 1
) nearest;
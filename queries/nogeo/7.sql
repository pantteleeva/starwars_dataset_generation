"Плотность персонажей по географической сетке"
EXPLAIN ANALYZE
SELECT
    FLOOR(c.latitude / 0.1) AS grid_lat,
    FLOOR(c.longitude / 0.1) AS grid_lon,
    COUNT(*) AS total_records
FROM public."character" c
GROUP BY
    FLOOR(c.latitude / 0.1),
    FLOOR(c.longitude / 0.1)
ORDER BY total_records DESC;
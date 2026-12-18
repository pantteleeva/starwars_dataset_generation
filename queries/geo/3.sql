"Звездолёты в прямоугольной области вокруг Ухты"
EXPLAIN ANALYZE
SELECT s.id, s.name_rus, s.length
FROM public.starship s
WHERE s.geom::geometry &&
      ST_MakeEnvelope(53.60, 63.50, 53.80, 63.65, 4326);

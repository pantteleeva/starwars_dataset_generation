"Звездолёты в прямоугольной области вокруг Ухты"
EXPLAIN ANALYZE
SELECT s.id, s.name_rus, s.length
FROM public.starship s
WHERE s.latitude BETWEEN 63.50 AND 63.65
  AND s.longitude BETWEEN 53.60 AND 53.80;
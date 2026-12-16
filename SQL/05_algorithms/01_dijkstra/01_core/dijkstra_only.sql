-- SQL/05_algorithms/01_dijkstra/01_core/dijkstra_only.sql
--
-- Purpose: Core routing function with optional bounding box filtering

-- Input: start_node, end_node (vertex ids), profile ('flat' | 'slope'),
--        optional bbox (Polygon in routing_graph_srid())
-- - profile selects the cost columns passed to pgr_dijkstra (whitelist):
--   'flat' -> cost / reverse_cost, 'slope' -> cost_slope / reverse_cost_slope
--   aliased as cost / reverse_cost. Unknown profile raises ROUTING:UNKNOWN_PROFILE.

-- Output: ordered path edges with geometry and per-edge length (EPSG:routing_graph_srid())

-- Notes:
-- - Algorithm: pgr_dijkstra
-- - bbox parameter filters edges spatially before Dijkstra exploration
-- - bbox DEFAULT NULL: when NULL, routes on the full graph (no filtering)



DROP FUNCTION IF EXISTS dijkstra_only(BIGINT, BIGINT, TEXT, geometry);

CREATE FUNCTION dijkstra_only(
  start_node BIGINT,
  end_node   BIGINT,
  profile    TEXT,
  bbox       geometry DEFAULT NULL
)
RETURNS TABLE (
  seq      INTEGER,
  edge_id  BIGINT,
  cost     DOUBLE PRECISION,
  geom     geometry(LineString),
  length_m DOUBLE PRECISION
)
LANGUAGE plpgsql AS $$
DECLARE
  edges_query TEXT;
  cost_columns TEXT;
BEGIN
  -- define used profile
  IF profile  = 'flat' THEN
    cost_columns := 'cost, reverse_cost';
  ELSIF profile = 'slope' THEN
    cost_columns := 'cost_slope AS cost, reverse_cost_slope AS reverse_cost';
  ELSE
    RAISE EXCEPTION '[ROUTING:UNKNOWN_PROFILE] unknown profile: %', profile;
  END IF;
  -- Build edges query with optional bbox filtering
  IF bbox IS NULL THEN
    edges_query := format (
      'SELECT id, source, target, %s FROM routing_edges',
      cost_columns
    );
  ELSE
    edges_query := format (
      'SELECT id, source, target, %s FROM routing_edges WHERE geom && %L',
      cost_columns, bbox
    );
  END IF;
  -- Execute Dijkstra and return results
  RETURN QUERY
  SELECT
    d.seq,
    d.edge AS edge_id,
    d.cost,
    r.geom AS geom,
    r.length_m::DOUBLE PRECISION AS length_m
  FROM pgr_dijkstra(
    edges_query,
    start_node, end_node, true
  ) AS d
  JOIN routing_edges AS r
    ON d.edge = r.id
  WHERE d.edge <> -1
  ORDER BY d.seq;

END
$$;

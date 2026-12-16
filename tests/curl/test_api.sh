#!/bin/bash
# test_api.sh — curl test suite for small_routing_engine API
# Usage : bash test_api.sh
# Expected : all tests PASS

BASE_URL="http://localhost:5000"

PASS=0
FAIL=0

check() {
    local label="$1"
    local expected="$2"
    local actual="$3"

    if [ "$actual" = "$expected" ]; then
        echo "  PASS  $label"
        ((PASS++))
    else
        echo "  FAIL  $label"
        echo "        expected : $expected"
        echo "        got      : $actual"
        ((FAIL++))
    fi
}

# ---------------------------------------------------------------------------
# /api/test_db
# ---------------------------------------------------------------------------
echo ""
echo "=== /api/test_db ==="

# [NOMINAL] DB reachable
check "[NOMINAL] DB reachable → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/api/test_db")"


# ---------------------------------------------------------------------------
# /api/coverage
# ---------------------------------------------------------------------------
echo ""
echo "=== /api/coverage ==="

# [NOMINAL] graph coverage bbox
check "[NOMINAL] coverage bbox → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/api/coverage")"


# ---------------------------------------------------------------------------
# /api/route
# ---------------------------------------------------------------------------
echo ""
echo "=== /api/route ==="

# [NOMINAL] short urban route (~2km, one-way respected)
check "[NOMINAL] short route → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&speed_kmh=15")"

# [NOMINAL] long route (~33km)
check "[NOMINAL] long route → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.86025&lon_start=3.16577&lat_end=47.1189&lon_end=3.26215&profile=flat&speed_kmh=15")"

# [NOMINAL] valid request along route with profile=slope, length_m=15
check "[NOMINAL] forest route, profile=slope → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=47.0234141&lon_start=3.303768&lat_end=47.0175201&lon_end=3.2934372&profile=slope&speed_kmh=15")"

# [ERROR] same point as start and end — rejected by fail-fast SamePointError → 400
check "[ERROR] same point start=end → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.9868901&lon_end=3.1697954&profile=flat&speed_kmh=15")"

# [ERROR] profile missing
check "[ERROR] profile missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&speed_kmh=15")"

# [ERROR] speed_kmh missing → 400
check "[ERROR] speed_kmh missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat")"

# [ERROR] lat_start missing → 400
check "[ERROR] lat_start missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&speed_kmh=15")"

# [ERROR] all parameters missing → 400
check "[ERROR] all parameters missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route")"

# [ERROR] profile invalid ("zombie") → 400
check "[ERROR] profile=zombie invalid → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=zombie&speed_kmh=15")"

# [ERROR] speed_kmh = 9 (too low, < 10) → 400
check "[ERROR] speed_kmh=9 too low → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&speed_kmh=9")"

# [ERROR] speed_kmh = 26 (too high, > 25) → 400
check "[ERROR] speed_kmh=26 too high → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&speed_kmh=26")"

# [ERROR] coordinates out of coverage zone (Paris — Alésia / Gare de l'Est) → 422
check "[ERROR] out of coverage zone → 422" "422" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/route?lat_start=48.827867&lon_start=2.326583&lat_end=48.876789&lon_end=2.359446&profile=flat&speed_kmh=15")"


# ---------------------------------------------------------------------------
# /api/pois_search
# ---------------------------------------------------------------------------
echo ""
echo "=== /api/pois_search ==="

# [NOMINAL] valid request along short route, category=bike, radius=200m
check "[NOMINAL] pois_search → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&category=bike&radius_m=200")"

# [NOMINAL] valid request along route with profile=slope, category=catering, radius=1000m
check "[NOMINAL] pois_search, profile=slope → 200" "200" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=47.0234141&lon_start=3.303768&lat_end=47.0175201&lon_end=3.2934372&profile=slope&category=catering&radius_m=1000")"

# [ERROR] category missing → 400
check "[ERROR] category missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&radius_m=200")"

# [ERROR] radius_m missing → 400
check "[ERROR] radius_m missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&category=bike&profile=flat")"

# [ERROR] profile missing
check "[ERROR] profile missing → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&category=bike&radius_m=200")"

# [ERROR] category invalid ("zombie") → 400
check "[ERROR] category=zombie invalid → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&category=zombie&radius_m=200")"

# [ERROR] profile invalid ("zombie") → 400
check "[ERROR] profile=zombie invalid → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=zombie&category=bike&radius_m=200")"

# [ERROR] radius_m = 5 (too small, < 10) → 400
check "[ERROR] radius_m=5 too small → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&category=bike&radius_m=5")"

# [ERROR] radius_m = 2000 (too large, > 1000) → 400
check "[ERROR] radius_m=2000 too large → 400" "400" \
    "$(curl -s -o /dev/null -w "%{http_code}" \
    "$BASE_URL/api/pois_search?lat_start=46.9868901&lon_start=3.1697954&lat_end=46.98779081&lon_end=3.16548461&profile=flat&category=bike&radius_m=2000")"


# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo "========================================"
TOTAL=$((PASS + FAIL))
echo "  $PASS / $TOTAL passed"
if [ "$FAIL" -eq 0 ]; then
    echo "  All tests passed."
else
    echo "  $FAIL test(s) failed — see above."
fi
echo "========================================"
echo ""
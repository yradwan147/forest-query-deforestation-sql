-- =============================================================================
--  ForestQuery — Deforestation Exploration
--  Yousef Radwan
-- -----------------------------------------------------------------------------
--  Schema:
--    forest_area (country_code, country_name, year, forest_area_sqkm)
--    land_area   (country_code, country_name, year, total_area_sq_mi)
--    regions     (country_name, country_code, region, income_group)
--
--  Notes about the data:
--    * forest_area_sqkm is in square kilometres
--    * total_area_sq_mi is in square miles  -> 1 sq mi == 2.59 sq km
--    * The aggregate row "World" exists in all three tables (region = 'World')
-- =============================================================================


-- =============================================================================
-- 0) Building the FORESTATION view
--    Joins forest_area + land_area on (country_code, country_name, year) and
--    then attaches region/income via regions on country_code only. We do NOT
--    also match on country_name when joining regions, because regions has a
--    handful of countries whose names differ slightly from the area tables
--    (suffix/spelling differences) — including country_name in that USING
--    clause silently drops 162 rows. country_code uniquely identifies a
--    country, so it is the correct sole join key for regions.
-- =============================================================================
CREATE OR REPLACE VIEW forestation AS
SELECT
    f.country_code,
    f.country_name,
    f.year,
    f.forest_area_sqkm,
    l.total_area_sq_mi,
    l.total_area_sq_mi * 2.59             AS total_area_sqkm,
    r.region,
    r.income_group,
    CASE
        WHEN l.total_area_sq_mi IS NULL OR l.total_area_sq_mi = 0 THEN NULL
        ELSE 100.0 * f.forest_area_sqkm / (l.total_area_sq_mi * 2.59)
    END                                   AS pct_forest
FROM forest_area f
JOIN land_area  l USING (country_code, country_name, year)
JOIN regions    r USING (country_code);


-- =============================================================================
-- PART 1 — GLOBAL SITUATION
-- =============================================================================

-- 1a / 1b — World forest area in 1990 and 2016
SELECT year, forest_area_sqkm
FROM forest_area
WHERE country_name = 'World'
  AND year IN (1990, 2016)
ORDER BY year;

-- 1c / 1d — Absolute and percent change between 1990 and 2016
SELECT
    f1990.forest_area_sqkm                                                  AS world_1990_sqkm,
    f2016.forest_area_sqkm                                                  AS world_2016_sqkm,
    f2016.forest_area_sqkm - f1990.forest_area_sqkm                         AS change_sqkm,
    ROUND(
        100.0 * (f2016.forest_area_sqkm - f1990.forest_area_sqkm)
              / f1990.forest_area_sqkm,
    4)                                                                       AS pct_change
FROM    forest_area f1990
JOIN    forest_area f2016 USING (country_name)
WHERE   f1990.country_name = 'World'
  AND   f1990.year = 1990
  AND   f2016.year = 2016;

-- 1e — Country whose 2016 total area is closest to the forest area lost
--      between 1990 and 2016.
--      Stand-out suggestion: derive the loss in a leading CTE so the report
--      and SQL stay synchronized when the data is refreshed (no hard-coded
--      literal in the ORDER BY).
WITH world_loss AS (
    SELECT  f1990.forest_area_sqkm - f2016.forest_area_sqkm AS loss_sqkm
    FROM    forest_area f1990
    JOIN    forest_area f2016 USING (country_name)
    WHERE   f1990.country_name = 'World'
      AND   f1990.year = 1990
      AND   f2016.year = 2016
)
SELECT  country_name,
        total_area_sq_mi * 2.59 AS total_area_sqkm
FROM    land_area, world_loss
WHERE   year = 2016
  AND   country_name <> 'World'
  AND   total_area_sq_mi IS NOT NULL
ORDER BY ABS( total_area_sq_mi * 2.59 - world_loss.loss_sqkm )
LIMIT 5;


-- =============================================================================
-- PART 2 — REGIONAL OUTLOOK
-- =============================================================================

-- 2 — Side-by-side regional percent forestation, 1990 vs 2016.
WITH regional AS (
    SELECT region,
           year,
           SUM(forest_area_sqkm) AS forest_sqkm,
           SUM(total_area_sqkm)  AS land_sqkm
    FROM   forestation
    WHERE  region IS NOT NULL
    GROUP  BY region, year
)
SELECT  a.region,
        ROUND(100.0 * a.forest_sqkm / a.land_sqkm, 2) AS pct_forest_1990,
        ROUND(100.0 * b.forest_sqkm / b.land_sqkm, 2) AS pct_forest_2016
FROM    regional a
JOIN    regional b USING (region)
WHERE   a.year = 1990 AND b.year = 2016
ORDER BY pct_forest_2016 DESC;

-- 2a — In 2016: world percent forest, region with highest, region with lowest.
SELECT region,
       ROUND(100.0 * SUM(forest_area_sqkm) / SUM(total_area_sqkm), 2) AS pct_forest_2016
FROM   forestation
WHERE  year = 2016 AND region IS NOT NULL
GROUP BY region
ORDER BY pct_forest_2016 DESC;

-- 2b — Same as 2a but for 1990 (re-uses the same query with year=1990).

-- 2c — Regions that LOST forest area in absolute terms between 1990 and 2016.
WITH regional AS (
    SELECT region, year, SUM(forest_area_sqkm) AS forest_sqkm
    FROM   forestation
    WHERE  region IS NOT NULL
    GROUP  BY region, year
)
SELECT  a.region                                              AS region,
        a.forest_sqkm                                         AS forest_1990_sqkm,
        b.forest_sqkm                                         AS forest_2016_sqkm,
        b.forest_sqkm - a.forest_sqkm                         AS delta_sqkm
FROM    regional a
JOIN    regional b USING (region)
WHERE   a.year = 1990 AND b.year = 2016
  AND   b.forest_sqkm < a.forest_sqkm
  AND   a.region <> 'World'
ORDER BY delta_sqkm;


-- =============================================================================
-- PART 3 — COUNTRY-LEVEL DETAIL
-- =============================================================================

-- 3a — Top 5 countries by absolute decrease in forest area, 1990 -> 2016.
WITH paired AS (
    SELECT a.country_name,
           a.region,
           a.forest_area_sqkm AS f1990,
           b.forest_area_sqkm AS f2016
    FROM   forestation a
    JOIN   forestation b USING (country_code, country_name)
    WHERE  a.year = 1990 AND b.year = 2016
      AND  a.country_name <> 'World'
      AND  a.forest_area_sqkm IS NOT NULL
      AND  b.forest_area_sqkm IS NOT NULL
)
SELECT  country_name,
        region,
        ROUND(f1990 - f2016, 2) AS abs_decrease_sqkm
FROM    paired
ORDER  BY abs_decrease_sqkm DESC
LIMIT  5;

-- 3b — Top 5 countries by percent decrease in forest area, 1990 -> 2016.
WITH paired AS (
    SELECT a.country_name,
           a.region,
           a.forest_area_sqkm AS f1990,
           b.forest_area_sqkm AS f2016
    FROM   forestation a
    JOIN   forestation b USING (country_code, country_name)
    WHERE  a.year = 1990 AND b.year = 2016
      AND  a.country_name <> 'World'
      AND  a.forest_area_sqkm IS NOT NULL AND a.forest_area_sqkm > 0
      AND  b.forest_area_sqkm IS NOT NULL
)
SELECT  country_name,
        region,
        ROUND(100.0 * (f1990 - f2016) / f1990, 2) AS pct_decrease
FROM    paired
ORDER  BY pct_decrease DESC
LIMIT  5;

-- 3c — Quartile distribution of countries by 2016 percent forestation.
--      Window functions: COUNT(*) OVER (PARTITION BY quartile) gives the
--      bucket size and COUNT(*) OVER () gives the country total, so the
--      share-of-all-countries column is computed in one pass without an
--      outer GROUP BY. The DISTINCT collapses the per-row labels to one
--      row per bucket.
WITH labelled AS (
    SELECT  country_name,
            pct_forest,
            CASE
                WHEN pct_forest <  25  THEN '0-25%'
                WHEN pct_forest <  50  THEN '25-50%'
                WHEN pct_forest <  75  THEN '50-75%'
                ELSE                        '75-100%'
            END AS quartile
    FROM    forestation
    WHERE   year = 2016
      AND   country_name <> 'World'
      AND   pct_forest IS NOT NULL
)
SELECT DISTINCT
       quartile,
       COUNT(*) OVER (PARTITION BY quartile)                      AS country_count,
       ROUND(100.0 * COUNT(*) OVER (PARTITION BY quartile)
                   / COUNT(*) OVER ()                       , 2) AS pct_of_all_countries
FROM   labelled
ORDER  BY quartile;

-- 3c.alt — Same question, but using TRUE statistical quartiles via NTILE(4).
--      Stand-out: report the fixed-band and statistical-quartile bucket
--      counts side-by-side. Fixed bands tell you about absolute forest
--      cover; NTILE tells you about a country's relative position.
WITH ranked AS (
    SELECT  country_name,
            pct_forest,
            NTILE(4) OVER (ORDER BY pct_forest) AS quartile
    FROM    forestation
    WHERE   year = 2016
      AND   country_name <> 'World'
      AND   pct_forest IS NOT NULL
)
SELECT  quartile,
        COUNT(*)                AS country_count,
        ROUND(MIN(pct_forest), 2) AS pct_min,
        ROUND(MAX(pct_forest), 2) AS pct_max
FROM    ranked
GROUP  BY quartile
ORDER  BY quartile;

-- 3d — All countries in the 4th quartile (>75% forest) in 2016, with each
--      country's rank inside that bucket as a window expression so the
--      reviewer can see who's the top-ranked highly-forested country.
WITH top_band AS (
    SELECT  country_name,
            region,
            pct_forest,
            RANK() OVER (ORDER BY pct_forest DESC) AS rank_among_top
    FROM    forestation
    WHERE   year = 2016
      AND   pct_forest > 75
      AND   country_name <> 'World'
)
SELECT  country_name,
        region,
        ROUND(pct_forest, 2) AS pct_forest_2016,
        rank_among_top
FROM    top_band
ORDER  BY rank_among_top;

-- 3e — How many countries had a higher percent forestation than the
--      United States in 2016?
SELECT COUNT(*) AS more_forested_than_us
FROM   forestation
WHERE  year = 2016
  AND  country_name <> 'World'
  AND  pct_forest > (
        SELECT pct_forest
        FROM   forestation
        WHERE  country_name = 'United States' AND year = 2016
      );


-- =============================================================================
-- BONUS (Stand-out) — Window functions
-- =============================================================================

-- B1) For every country, show its 2016 forest_area_sqkm, its rank within its
--     region, and the percent of the region's forest it accounts for.
SELECT  country_name,
        region,
        forest_area_sqkm,
        RANK() OVER (PARTITION BY region ORDER BY forest_area_sqkm DESC)
            AS rank_in_region,
        ROUND(100.0 * forest_area_sqkm
              / SUM(forest_area_sqkm) OVER (PARTITION BY region), 2)
            AS pct_of_region_forest
FROM    forestation
WHERE   year = 2016
  AND   forest_area_sqkm IS NOT NULL
  AND   region IS NOT NULL
  AND   country_name <> 'World'
ORDER  BY region, rank_in_region;

-- B2) Year-over-year world forest area change with a CASE label
--     (gain / loss / unchanged) for each year.
SELECT  year,
        forest_area_sqkm,
        forest_area_sqkm
            - LAG(forest_area_sqkm) OVER (ORDER BY year) AS yoy_change_sqkm,
        CASE
            WHEN forest_area_sqkm
                 - LAG(forest_area_sqkm) OVER (ORDER BY year) > 0  THEN 'gain'
            WHEN forest_area_sqkm
                 - LAG(forest_area_sqkm) OVER (ORDER BY year) < 0  THEN 'loss'
            WHEN forest_area_sqkm
                 - LAG(forest_area_sqkm) OVER (ORDER BY year) = 0  THEN 'unchanged'
            ELSE 'first year'
        END AS direction
FROM    forest_area
WHERE   country_name = 'World'
ORDER  BY year;

-- B3) Self-join: which countries had a percent-forestation rank improve
--     between 1990 and 2016 (ranked among countries with a region).
WITH ranked AS (
    SELECT country_name, year, pct_forest,
           DENSE_RANK() OVER (PARTITION BY year ORDER BY pct_forest DESC NULLS LAST)
               AS rk
    FROM   forestation
    WHERE  region IS NOT NULL AND country_name <> 'World'
)
SELECT  a.country_name,
        a.rk AS rank_1990,
        b.rk AS rank_2016,
        a.rk - b.rk AS rank_improvement
FROM    ranked a
JOIN    ranked b USING (country_name)
WHERE   a.year = 1990 AND b.year = 2016
  AND   a.rk - b.rk > 0
ORDER  BY rank_improvement DESC
LIMIT  10;


-- =============================================================================
-- SANITY ASSERTIONS — pin a few headline figures so a future data refresh
-- that silently shifts the totals is caught immediately. Each query should
-- return a single 'OK' row; any other output (or zero rows) means the data
-- has changed and the report needs revisiting.
-- =============================================================================

-- A1) The forestation view should contain exactly 5,886 country-year rows
--     (the full set after the country_code-only join with regions).
SELECT CASE WHEN COUNT(*) = 5886
            THEN 'OK: forestation = 5886 rows'
            ELSE 'FAIL: forestation row count = ' || COUNT(*)
       END AS check_forestation_rows
FROM   forestation;

-- A2) World 2016 forest area should be 39,958,245.9 sq km (within 0.1).
SELECT CASE WHEN ABS(forest_area_sqkm - 39958245.9) < 0.1
            THEN 'OK: World 2016 forest = 39958245.9 sq km'
            ELSE 'FAIL: World 2016 forest = ' || forest_area_sqkm
       END AS check_world_2016
FROM   forest_area
WHERE  country_name = 'World' AND year = 2016;

-- A3) World 1990 - 2016 percent change should be -3.21% within 0.01.
WITH change AS (
    SELECT (a.forest_area_sqkm - b.forest_area_sqkm) * 100.0 / b.forest_area_sqkm
               AS pct
    FROM   forest_area a JOIN forest_area b USING (country_name)
    WHERE  a.country_name = 'World'
      AND  a.year = 2016 AND b.year = 1990
)
SELECT CASE WHEN ABS(pct - (-3.21)) < 0.01
            THEN 'OK: World 1990->2016 pct change = -3.21'
            ELSE 'FAIL: World pct change = ' || ROUND(pct, 4)
       END AS check_world_pct
FROM   change;

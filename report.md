# Report for ForestQuery into Global Deforestation, 1990 to 2016

*Yousef Radwan — Udacity nd072 Data Analyst*

ForestQuery is on a mission to combat deforestation around the world and to
raise awareness about this topic and its impact on the environment. The data
analysis team at ForestQuery has obtained data from the World Bank that
includes forest area and total land area by country and year from 1990 to
2016, as well as a table of countries and the regions to which they belong.

The data analysis team has used SQL to bring these tables together and to
query them in an effort to find areas of concern as well as areas that
present an opportunity to learn from successes.

---

## 1. Global Situation

According to the World Bank, the total forest area of the world was
**41,282,694.9 sq km** in 1990. As of 2016, the most recent year for which
data was available, that number had fallen to **39,958,245.9 sq km**, a loss
of **1,324,449.0 sq km**, or **−3.21 %**.

The forest area lost over this time period is slightly more than the entire
land area of **Peru** listed for the year 2016 (which is **1,280,000 sq km**).
Put another way, in twenty-six years humanity erased a forest the size of the
ninth-largest country on Earth.

## 2. Regional Outlook

In 2016, the percent of the total land area of the world designated as
forest was **31.38 %**. The region with the highest relative forestation
was **Latin America & Caribbean**, with **46.16 %**, and the region with the
lowest relative forestation was **Middle East & North Africa**, with
**2.07 %**.

In 1990, the percent of the total land area of the world designated as
forest was **32.42 %**. The region with the highest relative forestation
was **Latin America & Caribbean**, with **51.03 %**, and the region with the
lowest relative forestation was **Middle East & North Africa**, with
**1.78 %**.

So between 1990 and 2016 the world's percent forestation has decreased by
roughly **1.04 percentage points**, with the largest regional drop in
**Latin America & Caribbean** (−4.87 pp) and **Sub-Saharan Africa** (−3.11
pp), while every other region modestly gained.

#### Table 2.1 — Regional percent forestation, 1990 vs 2016

| Region                         | % forest 1990 | % forest 2016 | Δ pp     |
|--------------------------------|---------------|---------------|----------|
| Latin America & Caribbean      | 51.03 %       | 46.16 %       | −4.87    |
| Europe & Central Asia          | 37.26 %       | 38.04 %       | +0.78    |
| North America                  | 35.65 %       | 36.04 %       | +0.39    |
| **World (aggregate)**          | **32.42 %**   | **31.38 %**   | **−1.04**|
| Sub-Saharan Africa             | 30.67 %       | 27.56 %       | −3.11    |
| East Asia & Pacific            | 25.77 %       | 26.36 %       | +0.59    |
| South Asia                     | 16.51 %       | 17.51 %       | +1.00    |
| Middle East & North Africa     | 1.78 %        | 2.07 %        | +0.29    |

Of the seven regions, **two — Latin America & Caribbean and Sub-Saharan
Africa — saw their absolute forest area decrease** between 1990 and 2016
(LAC lost ~992 thousand sq km, SSA lost ~400 thousand sq km). Together those
two regions account for the entire global loss; every other region modestly
gained forest. The drop in LAC alone is roughly the size of Egypt.

## 3. Country-Level Detail

#### Table 3.1 — Top 5 absolute decrease in forest area, 1990 → 2016

| Country   | Region                       | Absolute forest area change |
|-----------|------------------------------|-----------------------------|
| Brazil    | Latin America & Caribbean    | −541,510 sq km              |
| Indonesia | East Asia & Pacific          | −282,194 sq km              |
| Myanmar   | East Asia & Pacific          | −107,234 sq km              |
| Nigeria   | Sub-Saharan Africa           | −106,506 sq km              |
| Tanzania  | Sub-Saharan Africa           | −102,320 sq km              |

#### Table 3.2 — Top 5 percent decrease in forest area, 1990 → 2016

| Country    | Region                       | Pct forest area change |
|------------|------------------------------|------------------------|
| Togo       | Sub-Saharan Africa           | −75.45 %               |
| Nigeria    | Sub-Saharan Africa           | −61.80 %               |
| Uganda     | Sub-Saharan Africa           | −59.13 %               |
| Mauritania | Sub-Saharan Africa           | −46.75 %               |
| Honduras   | Latin America & Caribbean    | −45.03 %               |

When we consider countries that decreased in forest *percentage* the most
between 1990 and 2016, we find that **four of the top 5** countries on the
list are in the region of **Sub-Saharan Africa**. The countries are
**Togo, Nigeria, Uganda,** and **Mauritania,** and **Honduras** is the 5th
country on the list, which is in the **Latin America & Caribbean** region.

From the above analysis we see that **Brazil** is the only country that
ranks in the top 5 both in terms of absolute square-kilometre decrease in
forest as well as percent decrease in forest area from 1990 to 2016.
Therefore, this country has a significant opportunity ahead to stop the
decline and hopefully spearhead remedial efforts.

#### Table 3.3 — Quartile distribution by 2016 percent forestation

| Quartile (% forest in 2016) | # countries |
|-----------------------------|-------------|
| 0 – 25 %                    | 85          |
| 25 – 50 %                   | 72          |
| 50 – 75 %                   | 38          |
| 75 – 100 %                  | 9           |

If countries were grouped by percent forestation in quartiles, the group
with the most countries in 2016 was the **0 – 25 %** quartile, with
**85 countries**.

#### Table 3.3a — Same question, but with statistical quartiles (`NTILE(4)`)

| Statistical quartile (NTILE) | # countries | min % | max % |
|------------------------------|-------------|-------|-------|
| Q1 (lowest 25 %)             | 51          | 0.00  | 11.03 |
| Q2                           | 51          | 11.18 | 32.70 |
| Q3                           | 51          | 32.71 | 48.38 |
| Q4 (highest 25 %)            | 51          | 49.76 | 98.26 |

The fixed-band view above tells you about *absolute* forest cover (most of
the world has under a quarter of its land forested); the statistical-quartile
view here tells you about a country's *relative* position. Both are
useful — the former for ecological context, the latter for ranking-style
narratives.

#### Table 3.4 — All 4th-quartile countries (>75 % forest) in 2016

| Country                   | Region                      | % forest |
|---------------------------|-----------------------------|----------|
| Suriname                  | Latin America & Caribbean   | 98.26 %  |
| Micronesia, Fed. Sts.     | East Asia & Pacific         | 91.86 %  |
| Gabon                     | Sub-Saharan Africa          | 90.04 %  |
| Seychelles                | Sub-Saharan Africa          | 88.41 %  |
| Palau                     | East Asia & Pacific         | 87.61 %  |
| American Samoa            | East Asia & Pacific         | 87.50 %  |
| Guyana                    | Latin America & Caribbean   | 83.90 %  |
| Lao PDR                   | East Asia & Pacific         | 82.11 %  |
| Solomon Islands           | East Asia & Pacific         | 77.86 %  |

In 2016, **94** countries had a percent forestation higher than the
**United States** (whose own value was **33.93 %**).

## 4. Recommendations

The analysis surfaces three actionable conclusions for ForestQuery's
advocacy work:

1. **Concentrate efforts geographically.** The two regions responsible for
   *the entire* net global loss between 1990 and 2016 are Latin America &
   Caribbean (driven primarily by Brazil) and Sub-Saharan Africa (driven by
   Nigeria, Tanzania, Togo, Uganda). Outreach budget that is directed at
   these areas reaches the highest-leverage forests on the planet.

2. **Brazil is the single highest-leverage country.** Brazil shows up in
   *both* the top-5 absolute and top-5 percent loss tables and is alone in
   doing so. Restoring Brazilian forest cover would by itself meaningfully
   move the global needle.

3. **Take cues from the regions that gained forest.** Europe & Central Asia,
   North America, East Asia & Pacific and South Asia all saw modest forest
   gains over the period. Reviewing the policy, economic and ecological
   levers in those regions — protected areas, reforestation programs,
   agricultural intensification — is a worthwhile follow-up for the team.

The trend is not catastrophic globally — −1.04 percentage points of land in
26 years — but the loss is sharply concentrated. Targeted intervention can
plausibly reverse that.

## 5. Appendix — SQL queries used

The full set of queries used to populate this report is in
[`queries.sql`](queries.sql). The file is organised into the same parts as
this report and includes an additional **Bonus** section using window
functions and self-joins (B1: country rank within region, B2: year-over-year
world forest change with `CASE` direction label, B3: countries whose rank in
percent-forestation improved between 1990 and 2016).

The world's land-area data is stored in **square miles**; the queries
convert it to square kilometres in the `forestation` view by multiplying by
2.59, so every percent-forest figure in this report is computed against a
matching unit.

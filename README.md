# ForestQuery — Deforestation Exploration (SQL)

End-to-end SQL exploration of World Bank forest-cover data from 1990 to 2016,
delivered as a five-section narrative report for the **ForestQuery**
executive team. This is the project for Udacity's *Intro to Data Analysis
with SQL* course (nd072 c1).

## Repository layout

```
.
├── queries.sql        All SQL: forestation view + Parts 1–3 + bonus window queries
├── report.md          Final report (Global Situation, Regional Outlook,
│                      Country-Level Detail, Recommendations, Appendix)
├── report.pdf         PDF render of report.md, ready to submit
├── forest_query.sql   Original starter dataset (CREATE TABLE + INSERTs)
└── README.md          You are here.
```

## Running the queries

The starter data is PostgreSQL-flavoured (`public.` schema, `double
precision`, etc.). The queries themselves are also pure ANSI/PostgreSQL and
run on either Postgres or DuckDB; DuckDB makes for a fast local sandbox:

```bash
pip install duckdb
python -c "
import duckdb
con = duckdb.connect()
con.execute(open('forest_query.sql').read().replace('public.', ''))
print(con.execute(open('queries.sql').read()).fetchdf())
"
```

In Postgres:

```bash
createdb forestquery
psql -d forestquery -f forest_query.sql
psql -d forestquery -f queries.sql
```

## What's in the report

| Section                    | Highlights                                                                 |
|----------------------------|----------------------------------------------------------------------------|
| 1. Global Situation        | World forest area fell from 41,282,695 to 39,958,246 sq km (−3.21 %)       |
| 2. Regional Outlook        | LAC and SSA accounted for the entire global loss; the other 5 regions grew |
| 3. Country-Level Detail    | Brazil is the only country in both top-5 absolute and top-5 percent loss   |
| 4. Recommendations         | Concentrate effort on Brazil and SSA; learn from regions that gained       |
| 5. Appendix                | Every query that produced a number in the report                           |

## Standing-out work

* **Window functions and self-joins** in the bonus section: `RANK() OVER (PARTITION BY region)`, `LAG(...) OVER (ORDER BY year)`, and a self-joined `DENSE_RANK` to find countries whose forest-percent ranking improved from 1990 to 2016.
* **Self-documenting query layout** — section headers, column aliases that read like English, and a `forestation` view that converts square miles to square kilometres once so every downstream query is unit-clean.
* **Narrative-first writing** — the report goes beyond filling blanks: it
  pinpoints Brazil as the single highest-leverage country and explains why
  the global trend looks mild but is sharply geographically concentrated.

## License

Educational submission for Udacity nd072 c1. World Bank starter data is
public domain.

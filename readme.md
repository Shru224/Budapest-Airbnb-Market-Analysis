# Budapest Airbnb Market Analysis (Python · SQL · Excel)

**Business question:** For someone thinking of hosting or investing in short-term rentals in Budapest: where is supply concentrated, what drives price, which segments earn the most, how do professional hosts differ, and when is demand strongest?

**Data:** [Inside Airbnb](https://insideairbnb.com) – Budapest, scraped 22–29 Sep 2026. 11,240 listings and 4.1M calendar rows. Real, public data; prices are in **Hungarian forint (HUF)**.

## Project contents
| File | What it is |
|---|---|
| `prepare_data.py` | Run once. Keeps analysis columns, **drops host names, descriptions and URLs**, and summarises the 4M-row calendar into a small daily table |
| `budapest_airbnb_analysis.ipynb` / `.py` | The full analysis. Run All in Jupyter, or `python budapest_airbnb_analysis.py` (charts pop up one by one) |
| `budapest_airbnb_analysis.html` | The same notebook as a web page, for viewing without Jupyter |
| `sql/queries.sql` + `sql/load_db.py` | 9 queries (window functions, NTILE, CTEs) on the same data |
| `outputs/budapest_airbnb_dashboard.xlsx` | Excel dashboard with live formulas and charts |
| `outputs/*.csv` | Clean listings table and a "room to raise price" shortlist |
| `ONE_PAGE_SUMMARY.md` | Findings written for a non-technical host or investor |

## How to run
```bash
pip install -r requirements.txt
# put listings.csv.gz and calendar.csv.gz (the detailed files from insideairbnb.com) in ./raw
python prepare_data.py
jupyter notebook budapest_airbnb_analysis.ipynb      # Run All
python sql/load_db.py                                 # optional: builds airbnb.db for the SQL queries
```

## Key findings
- **Supply is concentrated.** Districts VII, VIII and V hold 59.5% of listings; District VII alone has 30.9%. 90% of listings are entire homes.
- **Professionals run a big share.** Hosts with 5+ listings operate 47.6% of listings, and the 20+ listing operators run about 27% of listings and earn about 26% of estimated revenue.
- **Capacity is the main price driver.** Guests accommodated, rating and bedrooms rank highest in the price model. Median nightly price is about 34,400 HUF (≈ €86 at an assumed 400 HUF/€); entire homes ≈ 34.9k, private rooms ≈ 30.3k.
- **Best-earning segments.** Entire homes in Districts V and VII lead on estimated revenue per listing (median ≈ 5.5M and 5.1M HUF/yr, among listings with 3+ reviews), while District VII earns the most in total.
- **Individual hosts do better per listing.** Single-listing hosts have a median estimated occupancy of 114 nights and a 4.82 average rating, versus 75 nights and 4.61 for 20+ listing operators (among listings that have a revenue estimate).
- **Revenue is concentrated.** The top 10% of listings account for about 38% of estimated revenue (SQL query 7).
- **Demand is seasonal.** Calendar unavailability is lowest in Nov–Mar (about 37–44%) and highest in summer 2027 (about 67–70%). Weekends are slightly fuller than midweek.
- **Possible underpricing.** 353 listings (3.5%) are priced more than 25% below what the model predicts yet show 200+ estimated nights and a 4.7+ rating. This list is in `outputs/underpriced_shortlist.csv`.

## Limitations (read these before quoting any number)
- **Occupancy and revenue are estimates.** They come from Inside Airbnb's model, which is largely based on review counts, not real bookings or income. Findings about superhosts, ratings or professional hosts are partly built into that estimate. Treat them as correlations.
- **The calendar has no daily prices**, so seasonality here covers availability only. "Unavailable" means booked *or* blocked, and near-term dates look fuller because guests book late. The summer peak is more reliable than the exact month-to-month ranking.
- **Price outliers.** 102 listings above the 99th percentile (560,000 HUF/night) were excluded from price analysis. About 10% of listings have no price.
- **The price model is modest** (R² ≈ 0.51, typical error ≈ 20%). It is used to rank drivers and flag outliers, not to set prices.
- **One snapshot.** The data is a single scrape from Sept 2026. The EUR figure uses an assumed rate. Amenity differences are not causal, because bigger places simply have more amenities.

## Skills shown
Data cleaning (price text, outliers, missing values) · feature engineering from text · geographic and segment analysis · SQL window functions · gradient-boosting price model with permutation importance · Excel formulas and charts · communicating limits honestly
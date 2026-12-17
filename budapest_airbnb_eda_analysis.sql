USE budapest_airbnb;

-- ============================================================
-- 1. OVERALL MARKET SNAPSHOT (KPIs)
-- ============================================================
SELECT 
    COUNT(*) AS total_listings,
    SUM(CASE WHEN room_type = 'Entire home/apt' THEN 1 ELSE 0 END) AS entire_homes,
    ROUND(100.0 * SUM(CASE WHEN room_type = 'Entire home/apt' THEN 1 ELSE 0 END) / COUNT(*), 1) AS entire_home_pct,
    ROUND(AVG(price_clean_huf), 0) AS avg_nightly_price_huf,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(100.0 * SUM(CASE WHEN is_superhost = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS superhost_pct,
    ROUND(100.0 * SUM(CASE WHEN has_license = 'Licensed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS licensed_pct
FROM listings;


-- ============================================================
-- 2. TOP 10 DISTRICTS BY SUPPLY, PRICE, OCCUPANCY & RATING
-- ============================================================
SELECT 
    district,
    COUNT(*) AS total_listings,
    ROUND(AVG(price_clean_huf), 0) AS avg_price_huf,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days,
    ROUND(AVG(estimated_revenue_l365d), 0) AS avg_est_revenue_huf,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM listings
WHERE price_clean_huf IS NOT NULL
GROUP BY district
ORDER BY total_listings DESC
LIMIT 10;


-- ============================================================
-- 3. ROOM TYPE PERFORMANCE BREAKDOWN
-- ============================================================
SELECT 
    room_type,
    COUNT(*) AS listing_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS market_share_pct,
    ROUND(AVG(price_clean_huf), 0) AS avg_price_huf,
    ROUND(AVG(accommodates), 1) AS avg_guests,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM listings
GROUP BY room_type
ORDER BY listing_count DESC;


-- ============================================================
-- 4. SUPERHOST VS. NON-SUPERHOST COMPARISON
-- ============================================================
SELECT 
    is_superhost,
    COUNT(*) AS total_listings,
    ROUND(AVG(price_clean_huf), 0) AS avg_price_huf,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days,
    ROUND(AVG(estimated_revenue_l365d), 0) AS avg_est_revenue_huf,
    ROUND(AVG(number_of_reviews), 1) AS avg_reviews,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM listings
GROUP BY is_superhost;


-- ============================================================
-- 5. LICENSED VS. UNLICENSED LISTINGS (REGULATION CHECK)
-- ============================================================
SELECT 
    has_license,
    COUNT(*) AS total_listings,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS share_pct,
    ROUND(AVG(price_clean_huf), 0) AS avg_price_huf,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM listings
GROUP BY has_license;


-- ============================================================
-- 6. HOST PORTFOLIO SEGMENTS (INDIVIDUAL VS. LARGE OPERATORS)
-- ============================================================
SELECT 
    host_segment,
    COUNT(DISTINCT host_id) AS unique_hosts,
    COUNT(*) AS total_listings,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS listing_share_pct,
    ROUND(AVG(price_clean_huf), 0) AS avg_price_huf,
    ROUND(AVG(estimated_occupancy_l365d), 1) AS avg_occupancy_days
FROM listings
GROUP BY host_segment
ORDER BY total_listings DESC;


-- ============================================================
-- 7. MONTHLY SEASONALITY TRENDS (FROM calendar_daily)
-- ============================================================
SELECT 
    `year_month`,
    SUM(listing_days) AS total_listing_days,
    SUM(unavailable_days) AS total_unavailable_days,
    SUM(available_days) AS total_available_days,
    ROUND(100.0 * SUM(unavailable_days) / SUM(listing_days), 2) AS unavailability_rate_pct
FROM calendar_daily
GROUP BY `year_month`
ORDER BY `year_month`;


-- ============================================================
-- 8. PEAK DEMAND DISTRICTS BY UNAVAILABILITY RATE
-- ============================================================
SELECT 
    district,
    SUM(listing_days) AS total_listing_days,
    SUM(unavailable_days) AS total_unavailable_days,
    ROUND(100.0 * SUM(unavailable_days) / SUM(listing_days), 2) AS unavailability_rate_pct
FROM calendar_daily
GROUP BY district
HAVING SUM(listing_days) > 10000
ORDER BY unavailability_rate_pct DESC
LIMIT 10;
-- =========================================================================
-- Project: SA Municipal Tender Reputational Risk & Due Diligence Forensics
-- Case Anchor: Construction Company (Pty) Ltd v City of Cape Town [2025] ZAWCHC 552
-- Author: Nontsikelelo Zekevu (GitHub: nzekevu-arch)
-- =========================================================================

-- 1. CREATE DATABASE
CREATE DATABASE CoCT_Tender_Forensics;
GO

USE CoCT_Tender_Forensics;
GO

-- 2. CREATE RELATIONAL TABLES
CREATE TABLE bidders (
    bidder_id VARCHAR(10) PRIMARY KEY,
    company_name VARCHAR(100),
    cidb_grade VARCHAR(10),
    bbbee_level INT,
    tax_compliant VARCHAR(5),
    internal_forensic_status VARCHAR(50),
    external_dd_flag VARCHAR(60),
    blacklist_status VARCHAR(25),
    reputational_risk_tier VARCHAR(20)
);

CREATE TABLE directors (
    director_id VARCHAR(10) PRIMARY KEY,
    bidder_id VARCHAR(10) FOREIGN KEY REFERENCES bidders(bidder_id),
    full_name VARCHAR(100),
    id_number_masked VARCHAR(20),
    role VARCHAR(50),
    appointed_date DATE,
    active_flag VARCHAR(5)
);

CREATE TABLE tenders (
    tender_id VARCHAR(15) PRIMARY KEY,
    bidder_id VARCHAR(10) FOREIGN KEY REFERENCES bidders(bidder_id),
    department VARCHAR(50),
    tender_value_zar DECIMAL(18, 2),
    bid_date DATE,
    sole_responsive_bidder VARCHAR(5),
    bec_recommendation VARCHAR(40),
    bac_final_decision VARCHAR(40),
    disqualification_reason VARCHAR(100)
);

CREATE TABLE adverse_media_and_litigation (
    event_id VARCHAR(10) PRIMARY KEY,
    director_id VARCHAR(10) FOREIGN KEY REFERENCES directors(director_id),
    event_type VARCHAR(40),
    allegation_category VARCHAR(80),
    source_credibility VARCHAR(15),
    event_date DATE,
    status VARCHAR(60)
);
GO

-- =========================================================================
-- FORENSIC INVESTIGATION QUERIES
-- (Run these after importing the 4 CSV files via SSMS Import Wizard)
-- =========================================================================

-- QUERY 1: Detect Shared Directors Across Multiple Bidding Companies (Fronting / Conflict Flag)
SELECT 
    d.full_name,
    d.id_number_masked,
    COUNT(DISTINCT d.bidder_id) AS companies_linked,
    STRING_AGG(b.company_name, ' | ') AS linked_bidders
FROM directors d
INNER JOIN bidders b ON d.bidder_id = b.bidder_id
GROUP BY d.full_name, d.id_number_masked
HAVING COUNT(DISTINCT d.bidder_id) > 1;

-- QUERY 2: Cleared Internally BUT Still Carrying High External Reputational Risk
-- (Directly models the core issue in [2025] ZAWCHC 552)
SELECT 
    b.bidder_id,
    b.company_name,
    b.internal_forensic_status,
    b.external_dd_flag,
    b.blacklist_status,
    b.reputational_risk_tier
FROM bidders b
WHERE b.internal_forensic_status = 'Cleared - No Substance'
  AND b.external_dd_flag <> 'Clear';

-- QUERY 3: BEC-to-BAC Committee Override Analysis & Sole-Responsive-Bidder Exposure
SELECT 
    t.tender_id,
    b.company_name,
    t.department,
    t.tender_value_zar,
    t.sole_responsive_bidder,
    t.bec_recommendation,
    t.bac_final_decision,
    t.disqualification_reason
FROM tenders t
INNER JOIN bidders b ON t.bidder_id = b.bidder_id
WHERE t.bec_recommendation = 'Recommend Award'
  AND t.bac_final_decision = 'Cancelled - Disqualified'
ORDER BY t.tender_value_zar DESC;

-- QUERY 4: Full Reputational Risk Scoring Engine (Matches Excel Dashboard Logic)
WITH EventCounts AS (
    SELECT 
        d.bidder_id,
        COUNT(a.event_id) AS adverse_events_count
    FROM directors d
    LEFT JOIN adverse_media_and_litigation a ON d.director_id = a.director_id
    GROUP BY d.bidder_id
),
TenderTotals AS (
    SELECT 
        bidder_id,
        SUM(tender_value_zar) AS total_tender_value
    FROM tenders
    GROUP BY bidder_id
)
SELECT 
    b.bidder_id,
    b.company_name,
    ISNULL(tt.total_tender_value, 0) AS total_tender_value_zar,
    ISNULL(ec.adverse_events_count, 0) AS adverse_events_count,
    (CASE WHEN b.blacklist_status = 'Blacklisted' THEN 40 ELSE 0 END +
     CASE WHEN b.external_dd_flag LIKE 'Flagged%' THEN 25 ELSE 0 END +
     (ISNULL(ec.adverse_events_count, 0) * 15)) AS risk_score,
    CASE 
        WHEN (CASE WHEN b.blacklist_status = 'Blacklisted' THEN 40 ELSE 0 END +
              CASE WHEN b.external_dd_flag LIKE 'Flagged%' THEN 25 ELSE 0 END +
              (ISNULL(ec.adverse_events_count, 0) * 15)) >= 50 THEN 'High - Disqualify Flag'
        WHEN (CASE WHEN b.blacklist_status = 'Blacklisted' THEN 40 ELSE 0 END +
              CASE WHEN b.external_dd_flag LIKE 'Flagged%' THEN 25 ELSE 0 END +
              (ISNULL(ec.adverse_events_count, 0) * 15)) >= 25 THEN 'Medium - Enhanced DD'
        ELSE 'Low - Clear'
    END AS risk_tier
FROM bidders b
LEFT JOIN EventCounts ec ON b.bidder_id = ec.bidder_id
LEFT JOIN TenderTotals tt ON b.bidder_id = tt.bidder_id
ORDER BY risk_score DESC;
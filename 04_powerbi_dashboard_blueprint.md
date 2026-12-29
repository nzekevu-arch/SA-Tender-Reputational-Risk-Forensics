# Power BI Executive Dashboard Blueprint

## 1. Data Sources
Import the 4 synthetic CSV files into Power BI Desktop (`Home → Get Data → Text/CSV`):
* `bidders.csv`
* `directors.csv`
* `tenders.csv`
* `adverse_media_and_litigation.csv`

---

## 2. Data Model (Star Schema)
In the **Model view**, verify these one-to-many (`1:*`) relationships:
* `bidders[bidder_id]` (1) → (*) `tenders[bidder_id]`
* `bidders[bidder_id]` (1) → (*) `directors[bidder_id]`
* `directors[director_id]` (1) → (*) `adverse_media_and_litigation[director_id]`

---

## 3. Core DAX Measures
```dax
Total Tender Value = SUM(tenders[tender_value_zar])

Cancelled Sole-Bidder Exposure = 
CALCULATE(
    [Total Tender Value],
    tenders[bac_final_decision] = "Cancelled - Disqualified",
    tenders[sole_responsive_bidder] = "Yes"
)

High Risk Bidder Count = 
CALCULATE(
    COUNTROWS(bidders),
    bidders[reputational_risk_tier] = "High"
)

BAC Override Rate = 
DIVIDE(
    CALCULATE(
        COUNTROWS(tenders),
        tenders[bec_recommendation] = "Recommend Award",
        tenders[bac_final_decision] = "Cancelled - Disqualified"
    ),
    COUNTROWS(tenders),
    0
)

# SA Municipal Tender Reputational Risk & Due Diligence Forensics

> **Data Disclaimer:** This project uses **100% synthetic, simulated data** created strictly for educational and portfolio demonstration purposes. It models the analytical concepts and risk-scoring workflows derived from the publicly reported Western Cape High Court judgment in *Construction Company (Pty) Ltd v City of Cape Town and Others* *(2950/2024; 22591/2023) [2025] ZAWCHC 552*. Any resemblance to actual companies, directors, or tenders (outside of the public legal precedent) is purely coincidental. No confidential, client, or real personal information (POPIA-compliant) is included.

---

## Project Overview
This end-to-end forensic analytics project simulates a municipal procurement due diligence review inspired by *[2025] ZAWCHC 552*, where a sole responsive bidder was disqualified on "reputational risk" grounds triggered by criminal proceedings against directors and adverse media—despite an internal forensic clearance.

Using **Excel**, **SQL Server**, **Python**, and **Power BI**, this portfolio demonstrates how forensic investigators can quantify reputational risk, flag shared-director conflicts, and track Bid Evaluation Committee (BEC) to Bid Adjudication Committee (BAC) overrides across R477.95M in municipal tenders.

---

## Repository Structure

| Folder / File | Tool | Purpose |
| :--- | :--- | :--- |
| `bidders.csv`, `directors.csv`, `tenders.csv`, `adverse_media_and_litigation.csv` | Raw Data | 4 relational synthetic datasets (POPIA-compliant, masked IDs) |
| `01_due_diligence_model.xlsx` | Excel | Live risk-scoring engine (0–100 scale), conditional formatting, and `Summary_Pivot` isolating sole-responsive-bidder cancellations |
| `02_reputational_risk_queries.sql` | SQL Server | Relational schema, shared-director conflict detection, internal clearance vs. external DD gaps, and CTE-based risk scoring |
| `03_risk_scoring_and_viz.ipynb` | Python (Colab) | Automated pandas scoring pipeline, red-flag checks, and matplotlib/seaborn executive charts |
| `tender_exposure_by_bac_decision.png` | Output Visual | ZAR Millions exposure grouped by BAC final decision |
| `bidder_reputational_risk_scores.png` | Output Visual | Composite reputational risk scores vs. Enhanced DD (25) and Disqualification (50) thresholds |
| `04_powerbi_dashboard_blueprint.md` | Power BI | Star-schema model, DAX measures, and 1-page executive dashboard layout |

---

## Key Forensic Findings (Simulated Dataset)
* **Total Tender Value Analyzed:** **R477,950,000.00**
* **Cancelled Sole-Responsive-Bidder Exposure:** **R108,300,000.00** (`Cancelled - Disqualified`)
* **High-Risk Disqualification Flags (Score ≥ 50):**
  * **West Coast Water Solutions (`BID-012`):** Score **95** (Blacklisted + 2 adverse events)
  * **Winelands Structural Contractors (`BID-005`):** Score **95** (Blacklisted + 2 adverse events)
  * **The Construction Company (Pty) Ltd (`BID-001`):** Score **85** (4 adverse events + `Yes - BAC Override` on **R80.5M** in tenders)
* **Medium-Risk / Enhanced DD Tier (Score 25–49):** **Cape Flats Engineering Services (`BID-007`)** (Score **40**, `Yes - BAC Override`), **Helderberg Infrastructure Group (`BID-003`)**, and **Atlantic Ridge Construction (`BID-009`)**
* **Internal vs. External Due Diligence Gap:** SQL and Python checks isolate bidders cleared internally (`Cleared - No Substance`) that still carry active external due diligence red flags.

---

## Visualizations

### 1. Tender Exposure by BAC Final Decision
![Tender Exposure by BAC Final Decision](tender_exposure_by_bac_decision.png)

### 2. Bidder Reputational Risk Scores
![Bidder Reputational Risk Scores](bidder_reputational_risk_scores.png)

---

## Author
**Nontsikelelo Zekevu**  
Forensic Investigator | Commercial Due Diligence & Risk Analytics  
Associate Member, Institute of Commercial Forensic Practitioners (ICFP)  
GitHub: [`nzekevu-arch`](https://github.com/nzekevu-arch)

# PesaPap Growth Analytics & Experiment

## Project Summary
This repository contains a growth analytics deep-dive for "PesaPap", a Kenyan digital-payments start-up. The project builds a database from synthetic user and transaction data, calculates key growth KPIs (including RFM segmentation and Cohort Retention), and analyzes an A/B test on a new onboarding flow to provide a data-driven recommendation to the Head of Growth.

## Database Tables & Schema

### 1. `users` Table
Stores demographic and acquisition data.
*   **Primary Key:** `user_id`
*   `signup_date`: Date the user created an account.
*   `county`: The user's location.
*   `acquisition_channel`: How the user found PesaPap (Referral, Social, Agent, Search).

### 2. `transactions` Table
Stores all financial activities.
*   **Primary Key:** `txn_id`
*   **Foreign Key:** `user_id` (Links back to the `users` table).
*   `txn_date`: Date of the transaction.
*   `product`: What was purchased (Airtime, Bill Pay, Send Money, Merchant Pay).
*   `amount`: Transaction value in KES.

### 3. `experiment` Table
Stores the A/B test results.
*   **Primary Key:** `user_id` (Links back to the `users` table).
*   `group`: Either "A" (control) or "B" (new onboarding).
*   `converted`: 1 if they completed onboarding, 0 if they didn't.

## How to Run
1. Run `python generate_data.py` to generate the raw CSVs.
2. Open `pesapap_analysis.ipynb` in Google Colab (or Jupyter) and run all cells to build the database, calculate KPIs, and perform the statistical tests.
3. The SQL queries used for validation and business questions are saved in `sql/queries.sql`.

## Headline Recommendation
Based on the A/B test analysis, the new simplified onboarding screen (Group B) achieved a **14% conversion rate compared to 11%** for the old screen (Group A). This is a statistically significant lift. **We recommend rolling out the new onboarding screen to all users immediately** to increase overall activation rates.

# French Motor Insurance Claims Analysis (SQL)
 
> **Status: work in progress.** Data loading, data-quality checks and the one-row-per-policy table are in place. The segment analysis, charts and final recommendations are still being built.
 
## Question
 
Which policyholder segments (driver age, vehicle age, area, fuel type, bonus-malus) claim most often, cost the most per claim, and cost the most per year of cover?
 
## Data
 
- **Dataset:** freMTPL2, French motor third-party liability insurance, distributed in the [CASdatasets](https://dutangc.github.io/CASdatasets/reference/freMTPL.html) R package.
- **Loaded from:** the Hugging Face mirror `mabilton/fremtpl2` (listed under GPL-2.0). No data files are stored in this repository.
- **Tables:**
  - `fremtpl2_freq`: one row per policy (risk features, `Exposure`, `ClaimNb`)
  - `fremtpl2_sev`: one row per claim (`IDpol`, `ClaimAmount`)
  - Linked by `IDpol`.
```sql
CREATE TABLE fremtpl2_freq AS
SELECT * FROM 'hf://datasets/mabilton/fremtpl2/freMTPL2freq.csv';
 
CREATE TABLE fremtpl2_sev AS
SELECT * FROM 'hf://datasets/mabilton/fremtpl2/freMTPL2sev.csv';
```
 
## Portfolio overview
 
| Measure | Value |
|---|---|
| Policies | 678,013 |
| Total exposure | 358,499.45 policy-years (about 0.53 per policy) |
| Claim rows in claims table | 26,639 (on 24,950 distinct policies) |
| Total claim amount | 60,697,930.68 |
| Average claim amount | 2,278.54 |
| Claims recorded on policies (`SUM(ClaimNb)`) | 36,102 |
| Overall claim frequency (`ClaimNb` / exposure) | about 0.10 per policy-year |
 
## Data-quality findings so far
 
| Check | Result | Decision |
|---|---|---|
| Policies with exposure above 1 | 1,224 | Under review. The data is described as observed over just over a year, so values slightly above 1 may be genuine. A sensitivity check is planned. |
| Naive join (policies LEFT JOIN claims) | 679,513 rows, 1,500 more than policies | Policies with several claims were duplicated. Claims are now summed per policy **before** joining, giving one row per policy. |
| Claims with no matching policy ("orphans") | 195 rows, amount 788,714.18 | Cannot be assigned to any segment, so excluded from the segment analysis. |
| Claims that matched a policy | 26,444 | Reconciles: 26,639 - 195 = 26,444. |
| `ClaimNb` vs claim rows | 36,102 vs 26,444 | Open. See below. |
 
## Open question: `ClaimNb` vs claim rows
 
The policy table records 36,102 claims, but the claims table has rows for only 26,444 of them. Published work on this dataset reports that claim counts for some policies do not have matching claim records. Next step: find where the mismatches are concentrated, then choose one source of truth so that frequency, severity and cost per policy-year all describe the same claims.
 
## Method
 
1. Load both tables and check their sizes.
2. Check data quality and reconcile the two tables.
3. Sum claim amounts per policy in a CTE, then `LEFT JOIN` onto the policy table to build `fremtpl2_joined` (one row per policy; policies without claims get 0).
4. Per segment, calculate:
   - **Frequency:** claims / total exposure
   - **Severity:** total claim amount / number of claims
   - **Pure premium:** total claim amount / total exposure
Claims are divided by exposure, not by the number of policies, because policies are active for different lengths of time.
 
## Roadmap
 
- [x] Load data and check sizes
- [x] Exposure, join-duplication and orphan-claim checks
- [x] One-row-per-policy joined table
- [ ] Resolve the `ClaimNb` vs claim rows mismatch
- [ ] Frequency, severity and pure premium by driver age, vehicle age, area, fuel type and bonus-malus band
- [ ] Rank segments and compare each with the portfolio average
- [ ] Exposure sensitivity check
- [ ] Charts, key findings and business recommendation
## Limitations
 
- French data from a single observation period, so results may not transfer to other markets.
- Segment results show associations only, not causes.
- The data contains known inconsistencies between its two tables (see above).
## How to reproduce
 
Run the SQL scripts in the order of the roadmap above. The data loads straight from Hugging Face, so an internet connection is required.
 
## Licence
 
Code: MIT (see `LICENSE`). The dataset is not included in this repository and remains under its own licence.
 


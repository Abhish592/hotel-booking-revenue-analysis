# Product analysis lens

This is a **hypothesis register**, not a product analytics study. The dataset is a booking-level historical file with no booking-funnel events, cancellation reasons, commission, cost per booking, occupancy, capacity, competitor rates, ancillary spend, or customer ID. It can show **where** revenue and cancellation risk are concentrated and which booking profiles are high-value. It cannot show **why** a guest canceled or whether a product change caused a better outcome.

The product lens for this case study is the **booking experience**: rate-plan design, deposit and cancellation terms, direct-booking experience, market-specific communication, length-of-stay offers, and pre-arrival touchpoints. The purpose of this page is to keep those ideas testable and clearly separated from the observed findings.

## What the data can and cannot support

| Question | Supported? | Why |
|---|---|---|
| Where is realized room revenue concentrated by market, channel, and guest type? | **Yes — observed** | Completed stays, `adr`, nights, market, channel, and customer type are recorded |
| Which lead times cancel most? | **Yes — observed association** | `lead_time` and `is_canceled` are recorded; 90+ day bookings cancel at 50.65% |
| Is the direct-booking ADR premium universal? | **No** | Comparable pairs range from −€0.16 to +€28.14; the premium depends on hotel type and stay length |
| Did flexible cancellation terms cause cancellations? | **No** | No cancellation reason, terms history, or experiment assignment |
| Would a deposit or non-refundable tier increase net revenue? | **Not from this data** | Needs a controlled pilot with demand response and discount cost |
| What commission does the hotel actually pay? | **No** | No commission field; 15% is an illustrative assumption |
| What is the occupancy or RevPAR impact of a rate fence? | **No** | No room inventory, occupancy, or capacity data |
| Do repeat guests have higher lifetime value? | **No** | No customer ID; only a limited `is_repeated_guest` flag |

## Hypothesis register

| ID | Opportunity | What the data shows | Hypothesis | Smallest useful test | Primary metric | Guardrail |
|---|---|---|---|---|---|---|
| P01 | Long lead-time uncertainty | 90+ day bookings are 42.83% of all bookings and cancel at 50.65%, versus 9.63% for 0–7 days | Free cancellation on long-lead bookings attracts low-intent reservations; a partial deposit or active re-confirmation may reduce cancellations without losing net revenue | Offer a partial-deposit or re-confirmation path to 90+ day bookings in selected markets versus current terms | Net room revenue; cancellation rate; booking conversion | Measure demand response and discount cost; do not assume all long-lead cancellations are avoidable |
| P02 | PRT cancellation concentration | PRT: 56.64% cancellation, €8,586,002.05 gross canceled value, 40.70% of all bookings | PRT-specific booking behaviour or terms may respond to a deposit/guarantee, especially in long-lead windows | Run a PRT-only deposit/guarantee pilot, segmented by lead time and market segment | Net room revenue; cancellation rate; conversion | Country is a market label, not a cause; avoid blanket terms without a test |
| P03 | Resort long-stay direct booking | Resort / Transient / Direct / Long stay earns ADR €147.86 vs €119.72 for the comparable Online TA profile (+€28.14); Online TA carries 52.76% of realized revenue | Direct-only benefits (flexibility, upgrade, breakfast) can shift high-value long-stay Resort guests from OTA to direct | Test a direct-booking benefits package for Resort long-stay shoppers against the current OTA path | Direct share; net revenue after incentives; ADR | The direct premium is profile-specific; City short-stay direct is −€0.16, so do not generalise |
| P04 | City Hotel direct funnel | City Hotel Online TA share 50.01% and Direct 10.94% (Q3 scope) vs Resort 38.17% / 19.90% | The City Hotel direct journey is weaker than Resort's; improving it can reduce OTA dependence | Test a City Hotel direct-booking landing page and metasearch presence against current mix | Direct share; cost per direct booking; net revenue | No CAC or commission field; compare net revenue after incentives |
| P05 | Contract and corporate programme | Contract earns €527.69 per completed booking but is 5.71% of revenue, cancels at 30.96%, and is 98.87% TA/TO by distribution channel; Corporate market segment realized revenue is €577,912.19 | A genuine negotiated corporate programme may improve committed demand, separate from the mostly TA/TO Contract segment | Pilot a corporate/negotiated rate programme with a small set of accounts | Net revenue; cancellation rate; share of committed bookings | Contract is not “direct” or “commission-free”; commission is not in the data |
| P06 | Peak-season rate fences | August 2016 revenue is 6.84× January 2016; 90+ day bookings carry 42.83% of bookings | Peak demand can support stricter terms or minimum-stay fences without losing net revenue | Test a peak-season minimum-stay or deposit fence in one market or hotel | Net room revenue; ADR; occupancy or RevPAR once available | Occupancy, capacity, and competitor rates are missing; do not assume demand holds |
| P07 | Long-stay direct value profile | Top profile: 1,052 bookings, ADR €147.86, €1,169.41 per booking, 4.73% of realized revenue; top 20 profiles = 63.55% of revenue | Long-stay direct guests respond to loyalty or upgrade benefits and are worth a dedicated pre-arrival journey | Test a pre-arrival upgrade/loyalty offer for long-stay direct guests versus standard communication | ADR; length of stay; net revenue; repeat rate once a guest ID exists | Selection bias; the profile is observed, not proven responsive |
| P08 | Zero-rate and zero-night capture | 1,959 rows have `adr = 0`; 680 completed stays have 0 nights | Some zero values may be genuine complimentary stays, but others may be capture or booking-flow issues | Audit a sample of zero-rate and zero-night bookings with the front office and finance | Completeness rate; count of corrected records | Do not drop zero-rate rows from denominators without a documented rule |

## What each hypothesis would need

| Hypothesis | Data we have | Data we would need | Decision it could unlock |
|---|---|---|---|
| P01 long-lead uncertainty | Lead time, cancellation flag, ADR, nights | Cancellation reason, terms, deposit take-up, re-confirmation response | Whether to change long-lead terms |
| P02 PRT | Country, lead time, segment, cancellation, gross value | Cancellation reason, local booking behaviour, deposit response | Whether to pilot PRT-specific terms |
| P03 Resort direct | Hotel, customer type, segment, deposit, stay length, ADR, bookings | Actual commission, incentive cost, direct-funnel conversion, clickstream | Whether to scale direct benefits |
| P04 City direct | Hotel, channel mix, revenue, bookings | Direct-funnel events, campaign cost, cost per direct booking | Whether to invest in City direct acquisition |
| P05 Contract/corporate | Customer type, distribution channel, revenue, cancellation | Account-level volume, negotiated rates, commission, payment terms | Whether a corporate programme is worth building |
| P06 peak season | Month, revenue, ADR, lead time | Occupancy, capacity, competitor rates, price elasticity | Whether peak rate fences protect net revenue |
| P07 long-stay direct | Profile, ADR, nights, revenue per booking | Guest ID, repeat behaviour, loyalty response, ancillary spend | Whether to build a long-stay loyalty journey |
| P08 zero-rate capture | ADR, nights, status, hotel | Booking source, rate code, complimentary reason | Whether to fix data capture or exclude rows |

## Instrumentation backlog

| Priority | Event or field | Why it matters | Owner |
|---|---|---|---|
| 1 | Booking-funnel events (search, rate view, room selection, checkout, confirmation) | Shows where demand drops before booking; the current file is outcome-only | Digital / Data |
| 2 | Commission and net rate by channel and booking | Turns the 15% assumption into an observed cost and enables net-revenue decisions | Finance / Sales |
| 3 | Cancellation reason and terms at booking | Separates avoidable from unavoidable cancellations; tests the deposit hypothesis | Reservations / Data |
| 4 | Occupancy, room inventory, and capacity | Enables RevPAR, displacement, and rate-fence analysis | Revenue Management / Operations |
| 5 | Repeat-guest identifier and loyalty status | Enables lifetime-value and repeat-behaviour analysis | Guest Experience / CRM |
| 6 | Ancillary spend (F&B, spa, parking) | Room revenue understates total guest value | Finance / Operations |
| 7 | Campaign and direct-booking cost per acquisition | Enables direct-shift payback and channel comparisons | Marketing / Finance |
| 8 | Experiment assignment and exposure | Makes causal claims possible and prevents post-hoc storytelling | Data / BI |

## Suggested experiment sequence

1. **Fix measurement and reporting first.** Rebuild the Q6 seasonality export, replace unweighted row-mean cards with ratio-of-sums measures, and add cancellation reasons and commission fields.
2. **Run the long-lead/PRT deposit pilot (P01/P02).** It targets the largest cancellation concentration and has a clear net-revenue guardrail.
3. **Test Resort long-stay direct benefits (P03).** It targets a profile with an observed direct ADR premium, not the whole portfolio.
4. **Test the City Hotel direct funnel (P04).** It addresses the higher OTA dependence in the City Hotel.
5. **Pilot a corporate/negotiated programme (P05).** Separate it from the mostly TA/TO Contract segment and measure net revenue.
6. **Test peak-season rate fences (P06).** Only after occupancy, capacity, and competitor data are available.
7. **Build the long-stay value journey (P07).** Only after a guest identifier exists to measure repeat behaviour.

## Product guardrails

- **Do not confuse a profile with a cause.** Country, hotel type, channel, and stay length are observed profiles, not proven reasons for cancellation or high value.
- **Do not call gross canceled value lost profit.** The data has no cost, margin, or recovery fields.
- **Do not quote the 15% commission as observed.** It is an illustrative assumption; actual commission rates are missing.
- **Do not generalise the direct premium.** Comparable direct-vs-OTA pairs range from −€0.16 to +€28.14.
- **Do not compare 2017 with a full year.** 2017 covers January–August only.
- **Do not claim occupancy or RevPAR impact.** Inventory, occupancy, and capacity are not in the dataset.
- **Do not use the misaligned Q6 export.** Rebuild it from SQL or use the verified monthly table.
- **Do not skip the control group.** Observational profiles can generate hypotheses, but only a controlled test can support a product decision.

## Related files

- [KPI reference](../kpi/README.md) — definitions, scope, and verified values
- [Stakeholder map](../stakeholders/README.md) — who owns each decision
- [Metric audit](../docs/metric_audit.md) — full reconciliation and caveats
- [Methodology and caveats](../docs/methodology_and_caveats.md) — analytical flow and limitations
- [Reports QA notice](../reports/README.md) — provenance of the original PDFs

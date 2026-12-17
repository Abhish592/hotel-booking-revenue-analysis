# Stakeholder map and decision rights

This map makes the analysis answerable to the roles that would own each decision in a two-property hotel business. The roles are **target personas**, not named people or an actual client organisation. KPI IDs refer to the [KPI reference](../kpi/README.md); every figure is tied to the [metric audit](../docs/metric_audit.md).

## How to read this

- **Accountable** means the role owns the decision and the outcome.
- **Consulted** means the role must review the evidence or assumptions before the decision.
- **Informed** means the role receives the result and the refresh.
- **Observed** means a count, sum, or ratio from the booking data. **Modelled** means an assumption-driven scenario, not a forecast.
- **Gross canceled value** means the room value attached to canceled bookings, not confirmed lost profit.

## Accountability map

| Stakeholder | Decisions owned | KPIs to see first | Cadence | What they need from the analysis | Guardrail |
|---|---|---|---|---|---|
| **General Manager / Commercial Director** | Portfolio revenue target, market and channel strategy, capex priorities, trade-offs between volume and value | H01–H10, H12, H14, H15 | Monthly and quarterly | Portfolio revenue, market concentration, channel mix, seasonality, scenario range | Do not treat gross canceled value as lost profit; do not compare 2017 with a full year |
| **Revenue Manager** | Rate and inventory strategy, length-of-stay offers, booking-window fences, discount approval | H04, H06, H07, H09, H10, H13, H18 | Weekly and monthly | Weighted ADR, seasonality, lead-time behaviour, booking-profile value, net-revenue guardrails | No occupancy, capacity, competitor-rate, or price-elasticity data; price tests need a control |
| **Director of Sales & Marketing** | Market and channel mix, OTA relationships, direct-booking plan, campaign priorities | H08, H09, H11, H12, H14–H17 | Monthly | Market value vs volume, channel mix, direct-booking premium, commission sensitivity | No commission or CAC field; commission figures are assumptions, not observed costs |
| **Reservations / Front Office Manager** | Cancellation and no-show handling, deposit policy, overbooking, pre-arrival confirmation | H03, H05, H13, H18 | Daily and weekly | Lead-time risk, PRT cancellation concentration, no-show share, deposit-policy scenarios | No cancellation-reason field; do not assume a single cause for PRT cancellations |
| **Finance / FP&A** | Revenue recognition, gross vs net reporting, commission assumptions, scenario sign-off | H04, H05, H12, H16–H18 | Monthly and quarterly | Realized vs gross canceled value, scenario math, discount and demand-response caveats | Scenarios are arithmetic sizing, not forecasts or booked savings |
| **Data / BI & Analytics** | Metric definitions, QA, refresh, dashboard versioning, audit trail | All H01–H18 | Every release | Metric audit, scope map, Q6 label fix, ratio-of-sums measures | Fix the PBIX cards and seasonality table before using them for decisions |
| **Guest Experience / Operations** | Stay-length and guest-type propositions, service design, pre-arrival communication | H10, H11, H14 | Monthly | Guest mix, value profiles, seasonality, service touchpoints | No customer ID or repeat-guest lifetime history; no causal claims from profiles |

## Decision rights

| Decision | Accountable | Consulted | Informed | Evidence required |
|---|---|---|---|---|
| Set the portfolio revenue target | General Manager / Commercial Director | Finance, Revenue Manager | Sales & Marketing, Data / BI | H01–H10, H12, H14, H15; full-dataset scope |
| Set rate and inventory strategy | Revenue Manager | General Manager, Finance | Sales & Marketing, Front Office | H04, H06, H07, H10, H13; occupancy and capacity data or an explicit gap |
| Approve the OTA and direct-channel plan | Director of Sales & Marketing | Revenue Manager, Finance | General Manager, Front Office | H08, H09, H11, H12, H14–H17; actual commission rates |
| Approve deposit and cancellation policy | General Manager | Reservations, Revenue Manager, Finance | Sales & Marketing | H03, H05, H13, H18; pilot design and discount cost |
| Approve a discount or rate fence | Revenue Manager | General Manager, Finance | Sales & Marketing | H10, H13, H18; net-revenue and demand-response guardrails |
| Certify a KPI definition | Data / BI & Analytics | Business owner, Finance | All users | Metric audit, SQL source, scope note, reconciliation |
| Approve scenario assumptions | Finance / FP&A | Revenue Manager, Sales & Marketing | General Manager, Data / BI | H16–H18; observed inputs separated from assumptions |
| Publish a dashboard refresh | Data / BI & Analytics | Metric owner | All users | Refreshed source, QA check, version note |

## Stakeholder briefs

### General Manager / Commercial Director

**Owns:** the portfolio revenue target, the market and channel strategy, and the trade-off between volume and value.

**Start with:** H04 (€25,996,260.41 realized room revenue), H03 (37.04% cancellation), H08 (PRT concentration), H09 (channel mix), H10 (6.84× seasonality), H14 (Transient = 74.37% of revenue).

**Questions to ask:**
- How concentrated is the portfolio by market, channel, and guest type?
- Is growth coming from more bookings, higher rate, or longer stays?
- Where is the cancellation exposure concentrated, and how much is gross value rather than lost profit?
- Which scenario is a sizing exercise, and which is an observed result?

**Decision rule:** set the target from full-dataset realized revenue, not from a top-N dashboard card. Approve a pilot only with a net-revenue guardrail and a stop rule.

### Revenue Manager

**Owns:** rate and inventory strategy, length-of-stay offers, booking-window fences, and discount approval.

**Start with:** H04, H06, H07, H09, H10, H13, H18.

**Questions to ask:**
- Are we comparing weighted ADR or simple ADR? The two tell different stories in PRT.
- Which months and lead-time windows carry the most revenue and the most cancellation risk?
- Does a longer stay or a direct channel explain the rate difference, or is it a market effect?
- What would a rate fence do to net revenue after discount and demand response?

**Decision rule:** use revenue-weighted ADR for price comparisons. Do not claim a market is “underpriced” without occupancy, capacity, competitor rates, and elasticity data.

### Director of Sales & Marketing

**Owns:** market and channel mix, OTA relationships, the direct-booking plan, and campaign priorities.

**Start with:** H08, H09, H11, H12, H14–H17.

**Questions to ask:**
- Which markets bring volume but low revenue per booking?
- How dependent is each hotel type on Online TA, and where is the direct funnel weakest?
- Is the direct-booking ADR premium universal, or limited to specific profiles?
- What commission rate are we actually paying, and what is the cost of a direct incentive?

**Decision rule:** do not quote the 15% commission sensitivity as an observed cost. Obtain actual commission and incentive costs before approving a direct-shift target.

### Reservations / Front Office Manager

**Owns:** cancellation and no-show handling, deposit policy, overbooking, and pre-arrival confirmation.

**Start with:** H03, H05, H13, H18.

**Questions to ask:**
- Which lead-time windows and markets carry the highest cancellation rates?
- How many canceled bookings are no-shows, and how are they followed up?
- What share of gross canceled value is concentrated in PRT?
- Would a deposit or re-confirmation step reduce cancellations without losing bookings?

**Decision rule:** treat the PRT non-refundable scenario as a pilot sizing, not a recovery target. Measure net revenue after discount and any demand drop.

### Finance / FP&A

**Owns:** revenue recognition, gross vs net reporting, commission assumptions, and scenario sign-off.

**Start with:** H04, H05, H12, H16–H18.

**Questions to ask:**
- Are we reporting realized room revenue or gross value of canceled bookings?
- Which scenario inputs are observed, and which are assumptions?
- What is the cost of a 5–8% discount or a direct-booking incentive?
- What is the downside case if demand responds to stricter terms?

**Decision rule:** certify the scenario assumptions and keep gross canceled value separate from lost profit in every finance review.

### Data / BI & Analytics

**Owns:** metric definitions, QA, refresh, dashboard versioning, and the audit trail.

**Start with:** all H01–H18, the [metric audit](../docs/metric_audit.md), and the [data notes](../data/README.md).

**Questions to ask:**
- Is this card a full-dataset total, a top-N extract, or an unweighted mean of row percentages?
- Does the measure use a ratio of sums or an average of averages?
- Is the Q6 seasonality table rebuilt with correct month labels?
- Has the PBIX been refreshed from the latest SQL export?

**Decision rule:** publish the definition, scope, and source with the number. Replace unweighted row-mean cards with ratio-of-sums measures or rename them explicitly.

### Guest Experience / Operations

**Owns:** stay-length and guest-type propositions, service design, and pre-arrival communication.

**Start with:** H10, H11, H14.

**Questions to ask:**
- Which guest types and stay lengths create the most revenue per booking?
- Where does the pre-arrival experience have the most room to influence cancellation or upsell?
- Are direct long-stay guests a distinct service proposition or just a rate effect?
- What guest feedback or cancellation-reason data is missing?

**Decision rule:** use the value profiles to design a test, not to assume that a service change will cause the revenue difference.

## Handoff rules

1. **Full dataset first.** Quote full-dataset figures unless the handoff explicitly names a dashboard extract and its scope.
2. **Gross is not net.** Say “gross canceled booking value” or “gross room value attached to cancellations”; never “lost profit”.
3. **Weighted ADR for price.** Use revenue-weighted ADR (€101.93 full) for price comparisons; simple `AVG(adr)` is a different measure and is distorted by zero-rate rows.
4. **Do not use the Q6 export as-is.** The PBIX seasonality page has misaligned month labels; use the verified monthly table or rebuild the export from SQL.
5. **Label every scenario.** H16–H18 are modelled; include the formula, assumptions, and what is excluded (discount, demand response, incentives).
6. **State the missing data.** No commission, cost, occupancy, capacity, competitor rate, cancellation reason, customer ID, or ancillary spend.
7. **Escalate definition conflicts to Data / BI.** Business owners propose; Data / BI certifies; Finance signs off on money metrics.

## What this map does not claim

- It does not describe a real hotel's org chart or decision rights.
- It does not prove that any stakeholder acted on these recommendations.
- It does not turn the scenario arithmetic into a forecast.
- It does not make the dashboard cards full-dataset totals.

# Original reports — preserved unmodified

This folder keeps the two original PDF deliverables from the first submission, byte-for-byte, for provenance:

| File | Pages | Size | SHA-256 |
|---|---:|---:|---|
| [`Business Report.pdf`](Business%20Report.pdf) | 13 | 37,725 bytes | `16bcc0b075d9e1f676e8346cfa34e93131b9764e11e3ca9caafb3383e75639bc` |
| [`SQL.pdf`](SQL.pdf) | 20 | 256,182 bytes | `4c2a8b784f1cbe088f03443fa408e5c4dc55a9b768b231a41608f396c33e4d84` |

## Read this before quoting the PDFs

The PDFs are the author's original submission and are **not** corrected. Several narrative claims in `Business Report.pdf` do not reconcile with the data, and the Power BI v8 build still contains some of the same draft narrative. The authoritative, verified figures are in the [root README](../README.md) and the [metric audit](../docs/metric_audit.md).

Main issues documented in the audit:

- The report's "€8.2M+ revenue at risk" does not reconcile with the data; the gross value of all canceled bookings is **€16,727,237.12** (€15,444,613.94 for the top-20-country extract).
- The report says "178 countries"; there are **177** distinct non-null country codes, plus 488 rows with a missing country.
- The "Contract books mostly direct / cancels rarely" claim is not supported: Contract is overwhelmingly TA/TO and has a 30.96% cancellation rate; Group has the lowest rate (10.23%).
- The top profile has **1,052** bookings under the published SQL filters, not 1,058 (1,058 includes six zero-ADR long stays).
- The "€800K+ PRT non-refundable recovery" and "10%/20% shift saves €307K/€615K" figures are not reproducible as labelled; transparent, assumption-labelled recalculations are in the README and audit.
- Several dashboard KPI cards are unweighted row means rather than weighted totals, and the Seasonality page's Q6 CSV export has month labels misaligned with the values. See the [scope map and KPI reconciliation](../docs/metric_audit.md#2-scope-map-dashboard-extracts-vs-full-dataset) and [methodology](../docs/methodology_and_caveats.md#6-known-data-quality-issues-in-the-report-and-pbix).

## Privacy and path notes

- **`SQL.pdf`** shows the original BigQuery/GCP project identifier in the table path on its query pages (ten occurrences). It is a project path, not a password or API key. The runnable files in [`sql/`](../sql/) replace it with a placeholder (`your_project.your_dataset.hotel_bookings`).
- **`Business Report.pdf`** contains the author's email address and LinkedIn URL as contact details on the report pages. These are personal contact details the author chose to publish with the report.
- No raw booking records, credentials, or local machine paths are included in either PDF or in the Power BI files. The PBIX and PBIT were scanned before publication.

If you are reviewing this project for a role, read the root README first; it states the verified figures, the dashboard-scope caveats, and what was corrected from this original submission.

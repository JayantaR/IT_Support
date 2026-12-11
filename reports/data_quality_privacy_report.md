# Week 1 Data Quality and Privacy Report

**Source:** user-supplied `IT_Support_Tickets.csv` (read locally; not copied into this repository). The candidate confirmed on 2026-12-11 that this is the assigned sample and no refined replacement will be provided. The guide describes the source as a synthetic `humans_only` subset. The scan processed the complete supplied file.

## Dataset profile

- Rows: 1,500,000; columns: 38; source size: 758,333,107 bytes.
- Category labels: 11; largest/smallest category ratio: 1.18. Priority labels: 4; largest/smallest priority ratio: 2.77. Team labels: 5; largest/smallest team ratio: 4.73.
- Languages: 6 labels. The data is multilingual; confirm language support expectations with the mentor.
- Issue description length: median 99 characters and 18 words; 95th percentile 134 characters and 25 words; maximum 182 characters.

### Label counts

| Label field | Full-data counts |
|---|---|
| `category` | Account Management: 144,841, Authentication & Access: 136,987, Billing: 143,000, Bugs & Errors: 129,380, Data Sync: 143,332, Integrations & API: 132,859, Onboarding & How-To: 143,063, Performance: 128,921, Refunds: 122,390, Security: 132,216, Subscription: 143,011 |
| `priority` | High: 396,683, Low: 420,377, Medium: 501,607, Urgent: 181,333 |
| `assigned_team` | Billing: 237,730, Engineering: 378,148, Security: 115,053, Tier 1 Support: 544,030, Tier 2 Support: 225,039 |

## Quality findings

### Missing and blank fields

Counts treat null and whitespace-only cells as missing.
- `escalation_reason`: 1,089,215 (72.61%).
- `escalated`: 152,745 (10.18%).
- `resolution_time_hours`: 152,745 (10.18%).
- `resolution_wallclock_hours`: 152,745 (10.18%).
- `first_resolved_at`: 152,745 (10.18%).
- `resolved_at`: 152,745 (10.18%).
- `closed_at`: 102,744 (6.85%).
- `resolved_by`: 152,745 (10.18%).
- `resolution_notes`: 96,402 (6.43%).
- `sla_breach_margin`: 152,745 (10.18%).
- `customer_satisfaction_score`: 153,944 (10.26%).

### Duplicates and labels

- No duplicate `ticket_id` values were found among 1,500,000 rows.
- No exact duplicate whole rows were found.
- Exact `issue_description` duplicates: 156,587 distinct text groups cover 1,379,214 rows (1,222,627 rows beyond one representative per group; 91.95% of all rows).
- Normalized-description duplicates (lowercase, remove digits/punctuation, collapse whitespace) had the same group/row counts as exact descriptions in this scan. This strongly repeated text makes split contamination and retrieval self-matches a major risk.
- `issue_type_id` to `category` mapping conflicts: 0. This does not establish that every other label relationship is valid.
- Near-duplicate similarity was not computed across the full corpus. The notebook contains a fixed-sample TF-IDF candidate check at cosine similarity > 0.90; treat it as provisional. Before Week 2, run a full-corpus scalable cluster audit, choose and record a threshold, manually review a redacted sample, and keep each confirmed cluster in one split.

### Timestamp and duration issues

- `resolved_at` is blank in 152,745 rows (10.18%).
- `resolved_at` precedes `created_at` in 1,802 rows; `first_resolved_at` precedes creation in 4,349; `closed_at` precedes creation in 4,496.
- `resolution_time_hours` is negative in 1,797 rows and ranges from -192.0 to 7160.78 hours. `resolution_wallclock_hours` has no negative values but reaches 10,025.09 hours. Validate each field's definition and compare with timestamp-derived duration; exclude invalid/reversed cases from descriptive resolution-time summaries.
- `sla_breach_margin` has a positive value while `sla_breached` is `No` in 1,207,663 rows, and a negative value while `sla_breached` is `Yes` in 137,833 rows. The sign convention may be the reverse of an intuitive margin definition; confirm how it is calculated rather than silently changing labels.

## Privacy findings and handling plan

- The dataset has dedicated `customer_name` and `customer_email` columns populated in all 1,500,000 rows; both are direct identifiers and must be removed or masked in any analysis output or permitted sample.
- Full-data scans found zero email, IPv4, or credential-like pattern matches in `issue_description` and `resolution_notes`. This is a pattern-based lower bound only; it does not establish that free text is safe. Names and other sensitive details can evade regular expressions.
- Keep the source file local and access-controlled. Do not commit raw tickets, generated SQLite databases, notebook outputs containing raw text, or unredacted examples. The repository `.gitignore` excludes raw data and local databases.
- Before any mentor-approved external text processing, replace names, emails, phone numbers, IP addresses, credentials, and other identifiers with typed placeholders such as `<NAME>`, `<EMAIL>`, `<IPV4>`, and `<SECRET>`. Prefer local detection; manually review a redacted sample and document detector limitations.
- Never send raw tickets containing PII to an external LLM. Suggested replies remain human-reviewed drafts and must never be sent automatically.

## Leakage decisions

See `leakage_log.md` and `data_dictionary.csv` for field-by-field decisions. In particular, exclude resolution notes, resolved/closed timestamps, SLA outcomes, reopen counts, final assignees, and post-creation status from predictors. Treat `issue_type_id`, customer attributes, `issue_complexity_score`, and `sla_target_hours` as unresolved until the mentor confirms timing and meaning.

## Limitations and mentor checks

- The source is described as synthetic in the guide. These statistics describe this supplied file and should not be generalized to real-world operations.
- Confirm field definitions and availability, allowed storage, approved LLM options, duplicate handling, and submission requirements with the assigned mentor. The supplied dataset is treated as the assigned sample; no refined replacement is expected.
- Full-corpus near-duplicate similarity clusters and human review are still required before train/test splitting or retrieval evaluation.

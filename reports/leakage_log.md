# Leakage and feature-availability log

Initial decisions based on the Week 1 guide and supplied CSV schema. Review each field's availability with the mentor before modeling. Date recorded: 2026-12-10.

| Field(s) | Known at ticket creation? | Risk / role | Decision |
|---|---|---|---|
| `issue_description` | Yes | Ticket text; may contain PII or duplicate wording. | Allowed after privacy handling; main text input. |
| `created_at` | Yes | Creation-time calendar features are valid. | Allowed after timestamp audit. |
| `category` | Label/target | Target for category prediction. | Never a feature when predicting category. |
| `priority` | Label/target | Target for priority prediction; guide permits it as a resolution-time feature. | Never a feature when predicting priority; confirm cross-target use with mentor. |
| `assigned_team` | Label/target | Team destination / department proxy. | Never a feature when predicting team; confirm cross-target use with mentor. |
| `issue_type_id` | Check | May encode the category label directly. | Treat as target-derived; exclude from predictors unless mentor confirms it is truly available at intake. |
| `product`, `channel`, `region`, `language`, customer segment/subscription/tenure/history fields | Check | Could be supplied at intake, but semantics and collection time are not confirmed. Some may be sensitive or proxy attributes. | Hold out pending field-availability and fairness review with mentor. |
| `status` | Check | Changes during ticket lifecycle. | Exclude unless a creation-time snapshot is proven. |
| `assigned_to` | No (final assignee) | Post-routing outcome. | Exclude from predictors. |
| `escalated`, `escalation_reason` | No / check | Escalation may occur after triage. | Exclude unless a creation-time value is confirmed; do not use as a predictor by default. |
| `reopen_count` | No | Post-resolution outcome. | Exclude from predictors. |
| `first_response_time_hours`, `first_resolved_at` | No | Measured after creation. | Exclude from predictors; audit only. |
| `resolution_time_hours`, `resolution_wallclock_hours`, `resolved_at` | No | Resolution outcomes/targets. | Use only to define targets or audit, never as predictors. |
| `paused_hours`, `closed_at`, `resolved_by`, `resolution_notes` | No | Post-creation/post-resolution information. | Exclude from predictors. Resolution notes may be retrieval knowledge from past resolved tickets only, with access controls and split-safe retrieval. |
| `sla_target_hours` | Check | May be assigned at creation or derived from priority. | Confirm source and timing with mentor; exclude until confirmed. |
| `sla_breached`, `sla_breach_margin`, `customer_satisfaction_score` | No | Outcome information. | Exclude from predictors; use only for clearly defined retrospective analysis. |
| `ticket_id`, `customer_name`, `customer_email`, `customer_age`, `customer_gender` | ID/PII | Identifier or personal information; possible memorization/proxy risks. | Keep ID only for local joins/audits, never as a feature. Mask or drop direct identifiers; exclude age/gender unless a mentor-approved fairness analysis specifically needs them. |

## Leakage controls for later weeks

- Freeze the feature list before fitting models; document the approved cutoff time as ticket creation.
- Keep exact and near-duplicate clusters wholly within a single data split.
- For retrieval, search only an approved training/reference corpus, exclude the query ticket and its duplicate cluster, and cite retrieved ticket IDs in the internal evaluation output.
- Do not send raw ticket text to an external LLM. Any later external use requires mentor-approved access and prior masking.

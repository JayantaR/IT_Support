# IT Support Ticket Resolution: Problem and Metrics

## Business problem

Can ticket text and information available at intake support more consistent triage, resolution-time estimates, retrieval of relevant past fixes, and human-reviewed response drafts? The supplied data is synthetic, so results are educational and should not be generalized to a live support operation.

## Targets and evaluation

| Component | Target | Metric and meaning |
|---|---|---|
| Category | One category per new ticket, with confidence | Macro-F1, per-class precision/recall, confusion matrix; checks rare issue types as well as common ones. |
| Priority | One priority per new ticket, with confidence | Macro-F1 and per-class precision/recall; shows whether urgent tickets are missed. |
| Department/team | One destination team per new ticket | Macro-F1 and per-class precision/recall; measures routing quality across teams. |
| Resolution time | Hours from creation to resolution, using intake-time inputs only | MAE and median absolute error; average and typical prediction error in hours. |
| Similar tickets | Ranked relevant resolved tickets with scores | Recall@k, MRR, nDCG on a labelled set; checks whether useful precedents rank near the top. |
| Suggested response | Draft grounded in retrieved tickets and cited sources | Human rubric for correctness, groundedness, completeness, and tone; agent review remains required. |

## Baselines and constraints

Compare classification with majority-class and TF-IDF plus Logistic Regression baselines; compare resolution estimates with the training-set median; start retrieval with a lexical baseline. Report macro-F1 and per-class results, not accuracy alone. Agree on splits and baselines with the mentor before Week 2; do not invent target scores.

The guide describes the supplied `humans_only` dataset as synthetic; the candidate confirmed this supplied sample is the assigned dataset and no refined replacement is expected. Confirm field definitions, storage/access rules, LLM options, and submission instructions with the mentor. Detect exact and near duplicates before splitting; keep duplicate clusters on one side and prevent self-retrieval. Use only intake-time fields as predictors. Resolution notes, resolved/closed timestamps, SLA outcomes, reopen counts, final assignees, and changing status are excluded. Customer names and emails require masking or removal. Never commit raw tickets or send tickets containing PII to an external LLM. Suggested replies are human-reviewed drafts and must never be sent automatically.

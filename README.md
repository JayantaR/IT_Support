# Week 1: IT Support Ticket Resolution

This folder contains the Week 1 submission assets: problem framing and metrics, a data dictionary, SQL analysis, a reproducible EDA notebook, an audit report, a leakage log, and a repository skeleton for later weeks.

## Data handling

The supplied CSV is not copied into this repository. Place the approved input at `data/raw/IT_Support_Tickets.csv` only on your local machine, or edit the notebook's `DATA_PATH`. The `.gitignore` excludes raw and derived ticket data, SQLite databases, credentials, and model artifacts. Do not push raw tickets to GitHub or send them to an external LLM. The guide describes the source as synthetic, but it still contains PII-like fields and values.

## Week 1 tasks

1. Use the supplied CSV as the assigned dataset; the candidate confirmed on 2026-12-11 that no refined replacement sample will be provided. Confirm field definitions, allowed storage, approved LLM options, and submission requirements with your mentor.
2. Install the packages in `requirements.txt` in a virtual environment.
3. Run `notebooks/week1_eda.ipynb` from top to bottom. It streams full-data summaries and draws a reproducible 100,000-row sample for text analysis.
4. Load the local CSV into SQLite with `python src/load_csv_to_sqlite.py <path-to-approved-csv>`, then run the aggregate queries with `python src/run_sql_analysis.py`.
5. Review the generated findings, update the data dictionary and audit report with actual output, and record decisions in `reports/leakage_log.md`.
6. Commit only code and approved, redacted reports. Never commit the source CSV, `tickets.db`, `.env`, or model/index artifacts.

## Folder map

- `data/`: permitted redacted samples only; raw and derived data are ignored.
- `notebooks/`: Week 1 EDA notebook.
- `sql/`: documented SQLite queries.
- `src/`: shared configuration and later-week code scaffold.
- `prompts/`: later-week prompt templates.
- `api/`: later-week API scaffold.
- `tests/`: later-week test scaffold.
- `reports/`: Week 1 deliverables and decision logs.
- `models/`: ignored model and index outputs.

## Reproducibility

Use `SEED = 42` for all sampling and later model runs. Record the supplied file name, sample size, and any exclusions. The local CSV is about 758 MB, so the notebook reads it in chunks rather than loading the full file into memory.

## Project safety

This is an educational decision-support project. Suggested replies are drafts for a human agent and must never be sent automatically to customers. All recommendations require human review.

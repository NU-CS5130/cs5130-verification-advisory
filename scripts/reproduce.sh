#!/usr/bin/env bash
# Rebuild every reported number from the saved study results. No model calls, no API keys.
#
#   bash scripts/reproduce.sh
#
# 1. Fetches the saved runs from the results-only `study-results` branch into results/ and extension/
#    (both gitignored on main; files already there are overwritten with the saved copies).
# 2. Checks the data is complete, re-applies the S06 scoring fix (#63) and confirms the regraded
#    file matches the saved one.
# 3. Writes the report tables and figures:
#      results/report_regraded/   main result (corrected grading)
#      results/report_original/   sensitivity check (original grading)
#      results/report_follow_up/  follow-up on 14 new tasks (exploratory)
# 4. Builds the web dashboard's data (dashboard/data/). View it with
#      python -m http.server 8000 -d dashboard     # http://127.0.0.1:8000
set -euo pipefail

cd "$(dirname "$0")/.."
PY="${PYTHON:-python}"
BRANCH="study-results"

step() { printf '\n==> %s\n' "$*"; }

step "Fetching saved results from the $BRANCH branch"
git fetch --quiet origin "$BRANCH:refs/remotes/origin/$BRANCH"
git archive "origin/$BRANCH" results extension | tar -x

step "Checking the data is complete"
"$PY" scripts/check_study_data.py

step "Re-applying the S06 scoring fix (#63)"
"$PY" scripts/regrade_results.py --results results/results.jsonl --out results/results_regraded.jsonl
if git show "origin/$BRANCH:results/results_regraded.jsonl" | cmp -s - results/results_regraded.jsonl; then
    echo "results_regraded.jsonl matches the saved copy"
else
    echo "error: results_regraded.jsonl differs from the saved copy on $BRANCH" >&2
    exit 1
fi

step "Main result (corrected grading) -> results/report_regraded/"
"$PY" scripts/analyze.py --results results/results_regraded.jsonl --out results/report_regraded

step "Sensitivity check (original grading) -> results/report_original/"
"$PY" scripts/analyze.py --results results/results.jsonl --out results/report_original

step "Follow-up on new tasks (exploratory) -> results/report_follow_up/"
"$PY" scripts/analyze.py --results extension/results/results.jsonl --out results/report_follow_up

step "Dashboard data -> dashboard/data/"
"$PY" dashboard/build_data.py --results-file results/results_regraded.jsonl \
    --follow-up extension/results/results.jsonl

step "Done"
echo "Headline table: results/report_regraded/summary.md and comparisons.md"
echo "Dashboard:      python -m http.server 8000 -d dashboard   # open http://127.0.0.1:8000"

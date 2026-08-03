#!/usr/bin/env bash
# Summarize completed runs by builder.
# Usage: fh-stats.sh [log-file]
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

[ $# -le 1 ] || fh_die "usage: fh-stats.sh [log-file]"
LOG_FILE=${1:-"$FH_ROOT/runs/log.jsonl"}

if [ ! -s "$LOG_FILE" ]; then
  echo "no runs logged"
  exit 0
fi

jq -Rnr '
  def fixed1:
    (. * 10 | round) as $tenths
    | "\(($tenths / 10 | floor)).\($tenths % 10)";

  def summary($builder; $rows):
    ($rows | length) as $count
    | ($rows | map(select(.outcome == "passed")) | length) as $passed
    | [
        $builder,
        $count,
        $passed,
        (($passed * 100 / $count | fixed1) + "%"),
        ($rows | map(.attempts) | add / $count | fixed1),
        ($rows | map(.duration_secs) | add / $count | fixed1)
      ]
    | @tsv;

  [inputs | fromjson? | select(type == "object")] as $runs
  | if ($runs | length) == 0 then
      "no runs logged"
    else
      "builder\truns\tpassed\tpass_rate\tavg_attempts\tavg_duration_secs",
      ($runs | group_by(.builder)[] | summary(.[0].builder; .)),
      summary("TOTAL"; $runs)
    end
' "$LOG_FILE"

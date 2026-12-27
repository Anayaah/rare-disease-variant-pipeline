#!/bin/bash
# Usage: summarise_sensitivity.sh output.tsv sim_file1.tsv sim_file2.tsv ...
# For each true level and depth: fraction of replicates where observed >= threshold.
set -euo pipefail
out="$1"
shift
{
  printf "true_af\tdepth\treplicates\tdetect_at_2pct\tdetect_at_5pct\tdetect_at_10pct\tdetect_at_15pct\n"
  awk 'BEGIN { FS = OFS = "\t" }
  FNR == 1 { next }
  {
    k = $1 FS $2
    n[k]++
    if ($4 >= 0.02) z[k]++
    if ($4 >= 0.05) a[k]++
    if ($4 >= 0.10) b[k]++
    if ($4 >= 0.15) c[k]++
  }
  END {
    for (k in n) printf "%s\t%d\t%.2f\t%.2f\t%.2f\t%.2f\n", k, n[k], z[k]/n[k], a[k]/n[k], b[k]/n[k], c[k]/n[k]
  }' "$@" | sort -t$'\t' -k1,1n -k2,2n
} > "$out"

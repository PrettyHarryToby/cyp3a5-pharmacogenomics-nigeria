#!/usr/bin/env bash
# 02_make_population_lists.sh
# Builds per-population sample lists from the 1000 Genomes panel.
# Populations are kept separate rather than pooled into super-populations,
# because AFR combines West African, East African and admixed diaspora groups.
# Requires: 01_download_data.sh to have run first.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
PANEL="$PROJECT_DIR/data/raw/integrated_call_samples_v3.20130502.ALL.panel"
OUT_DIR="$PROJECT_DIR/data/processed"

POPULATIONS=(YRI ESN CEU GBR)

mkdir -p "$OUT_DIR"

for POP in "${POPULATIONS[@]}"; do
  awk -F'\t' -v pop="$POP" '$2==pop {print $1}' "$PANEL" > "$OUT_DIR/${POP}.samples"
  echo "${POP}: $(wc -l < "$OUT_DIR/${POP}.samples") samples"
done

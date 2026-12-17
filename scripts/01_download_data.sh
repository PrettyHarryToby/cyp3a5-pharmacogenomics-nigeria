#!/usr/bin/env bash
# 01_download_data.sh
# Downloads 1000 Genomes Phase 3 panel + extracts the CYP3A5 region.
# Assembly: GRCh37. Source: 1000 Genomes release 20130502 (EBI FTP).
# Accessed: 2026-12-17. Requires: bcftools, wget (conda env "popgen").

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
RAW_DIR="$PROJECT_DIR/data/raw"
BASE_URL="https://ftp.1000genomes.ebi.ac.uk/vol1/ftp/release/20130502"

mkdir -p "$RAW_DIR"
cd "$RAW_DIR"

# Panel maps sample IDs to populations.
wget -N "${BASE_URL}/integrated_call_samples_v3.20130502.ALL.panel"

# CYP3A5 region, padded ~5 kb each side.
bcftools view -r 7:99240000-99283000 -Oz -o CYP3A5_region.vcf.gz \
  "${BASE_URL}/ALL.chr7.phase3_shapeit2_mvncall_integrated_v5b.20130502.genotypes.vcf.gz"

bcftools index -t -f CYP3A5_region.vcf.gz

echo "Done. Files in $RAW_DIR:"
ls -lh "$RAW_DIR"

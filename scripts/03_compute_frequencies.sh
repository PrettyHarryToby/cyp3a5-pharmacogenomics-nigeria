#!/usr/bin/env bash
# 03_compute_frequencies.sh
# Per-population allele frequency at rs776746, the CYP3A5*3 defining variant.
# chr7:99,270,539 (GRCh37). REF=C, ALT=T.
#
# ALT (T) corresponds to CYP3A5*1, the FUNCTIONAL allele: CYP3A5 is on the
# reverse strand, the literature names the variant 6986A>G, and A/T are
# complements. Reported frequencies are therefore *1, not *3.
#
# INFO fields are recomputed with +fill-tags. Subsetting samples does not
# update AC/AN/AF, so reading them directly would return the pooled
# 2,504-sample values with no warning.
#
# Requires: 01 and 02 to have run first.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
VCF="$PROJECT_DIR/data/raw/CYP3A5_region.vcf.gz"
SAMPLE_DIR="$PROJECT_DIR/data/processed"
OUT_DIR="$PROJECT_DIR/results/tables"
OUT="$OUT_DIR/cyp3a5_rs776746_frequencies.tsv"

VARIANT="7:99270539"
POPULATIONS=(YRI ESN CEU GBR)

mkdir -p "$OUT_DIR"

printf "population\tpos\tref\talt\tac_alt\tan\taf_alt\n" > "$OUT"

for POP in "${POPULATIONS[@]}"; do
  bcftools view -S "$SAMPLE_DIR/${POP}.samples" -r "$VARIANT" "$VCF" \
    | bcftools +fill-tags -- -t AN,AC,AF \
    | bcftools query -f "${POP}\t%POS\t%REF\t%ALT\t%AC\t%AN\t%AF\n" >> "$OUT"
done

echo "Written: $OUT"
column -t "$OUT"

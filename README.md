# CYP3A5 pharmacogenomic variation in Nigerian and European populations

Population-specific allele frequencies at the CYP3A5*3 defining variant (rs776746),
computed from 1000 Genomes Phase 3, testing how well European-derived
pharmacogenomic dosing guidance transfers to West African populations.

## Background

Functional CYP3A5*1 is carried by 83–89% of Nigerian chromosomes and 4–5% of
European chromosomes, a difference of about 79 percentage points. Because the
majority of European chromosomes carry non-functional *3, most Europeans are
CYP3A5 non-expressers. Dosing guidelines derived from European cohorts therefore
assume non-expresser pharmacokinetics as the implicit default. Applied to Nigerian
patients, that default describes the minority case: expressers clear tacrolimus
faster, so a starting dose calibrated on slow clearers risks under-dosing.

Pharmacogenomic evidence is drawn largely from populations of European ancestry.
A 2026 review of mycophenolic acid pharmacogenetics in patients of African descent
states that evidence is largely derived from non-African populations and that the
underrepresentation of African populations may hinder identification of variants
influencing drug disposition (Mouton et al. 2026). The clinical consequence is
measurable: CYP3A5*6 carriers showed 17% lower dose-normalised tacrolimus exposure
than CYP3A5*3 carriers (Levens et al. 2026).

CYP3A5 was analysed first as a validation case. Its allele frequencies are well
established, so reproducing them confirms the pipeline is correct before it is
applied to variants that have not been independently verified.

## Data

| Item | Value |
| --- | --- |
| Dataset | 1000 Genomes Phase 3, release 20130502 |
| Assembly | GRCh37 |
| Source | https://ftp.1000genomes.ebi.ac.uk/vol1/ftp/release/20130502 |
| Accessed | 2026-12-17 |
| Variant | rs776746, chr7:99,270,539, REF=C ALT=T |
| Consequence | Splice acceptor variant |
| Gene | CYP3A5, chr7:99,245,817–99,277,621, reverse strand |
| Region extracted | chr7:99,240,000–99,283,000 (1,095 variants) |

| Population | Description | Samples | Chromosomes |
| --- | --- | --- | --- |
| YRI | Yoruba, Ibadan, Nigeria | 108 | 216 |
| ESN | Esan, Nigeria | 99 | 198 |
| CEU | Northern/western European ancestry, Utah | 99 | 198 |
| GBR | British, England and Scotland | 91 | 182 |

Raw data is not included in this repository. Run `scripts/01_download_data.sh`
to retrieve it.

## Methods

Three decisions matter to the result:

**Population-level, not pooled.** Super-population AFR frequencies were rejected
because AFR combines Nigerian, Gambian, Sierra Leonean and Kenyan populations with
two admixed diaspora populations (ASW, ACB). Pooled AFR frequency at rs776746 is
0.8200; the Yoruba-specific figure is 0.8333 and the Esan figure 0.8939.

**Strand orientation.** CYP3A5 lies on the reverse strand while the VCF reports
alleles on the forward strand. The literature names this variant 6986A>G in the
gene's orientation; A and T are complements. ALT (T) therefore corresponds to
functional *1, and REF (C) to non-functional *3. All frequencies reported here
are *1.

**INFO recomputation.** Subsetting samples with `bcftools view -S` does not update
AC, AN or AF. Reading those fields after subsetting would silently return the
pooled 2,504-sample values. `bcftools +fill-tags` recomputes them from the
genotypes present; AN of 216 for YRI confirms this took effect.

Software: bcftools 1.25 (htslib 1.25), R 4.2.3, Ubuntu 22.04.

## Results

Allele frequency of functional CYP3A5*1:

| Population | AC | AN | *1 frequency | *3 frequency |
| --- | --- | --- | --- | --- |
| YRI | 180 | 216 | 0.8333 | 0.1667 |
| ESN | 177 | 198 | 0.8939 | 0.1061 |
| CEU | 8 | 198 | 0.0404 | 0.9596 |
| GBR | 10 | 182 | 0.0549 | 0.9451 |

Two-sample proportion tests, continuity correction applied:

| Comparison | Difference (pp) | 95% CI (pp) | p |
| --- | --- | --- | --- |
| YRI vs CEU | 79.29 | 73.13 to 85.45 | 3.10e-58 |
| YRI vs ESN | -6.06 | -13.11 to 0.99 | 0.100 |
| CEU vs GBR | -1.45 | -6.28 to 3.37 | 0.671 |

Expected non-expresser (*3/*3) proportions under Hardy-Weinberg: YRI 2.8%,
ESN 1.1%, CEU 92.1%, GBR 89.3%.

## Interpretation

The Nigerian versus European difference is at least 73 percentage points on the
lower bound of its confidence interval. This reproduces established published
frequencies and confirms the pipeline is working.

The YRI versus ESN difference does not reach significance (p = 0.100). Its
confidence interval runs from 13.11 percentage points higher in Esan to 0.99
points higher in Yoruba, so the data are compatible both with no difference and
with a substantial one.

The two within-continent comparisons cannot be distinguished. The CEU–GBR interval
spans 9.7 percentage points and the YRI–ESN interval 14.1, overlapping across most
of their range. It cannot be claimed from this analysis that within-Africa
differentiation at this locus exceeds within-Europe differentiation, although the
point estimates run that way.

## Limitations

- **Sample size.** 216 Yoruba and 198 Esan chromosomes set a resolution floor near
  0.5%. Differences of a few percentage points cannot be resolved.
- **Within-Nigeria variation unconfirmed.** YRI and ESN differed by 6 percentage
  points, but this did not reach significance; larger samples would be needed.
- **Differentiated variants not independent.** 47 variants in the region show an
  African-common, European-rare pattern, but they take only 25 distinct frequency
  values, and their functional significance is unknown. Linkage disequilibrium has
  not been measured.
- **Single variant.** Conclusions rest on one variant in one gene, chosen because
  it is well characterised.
- **Reference data only.** 1000 Genomes is a reference panel, not a clinical
  cohort. No drug exposure or outcome data is linked to these genotypes, so no
  pharmacokinetic claim follows from this analysis alone.
- **Hardy-Weinberg not tested.** Genotype proportions are expectations derived from
  allele frequencies, not observed counts.

## Reproducing this analysis

Requires conda. Creates an environment with the necessary tools:

```
conda config --add channels bioconda
conda config --add channels conda-forge
conda config --set channel_priority strict
conda create -n popgen -y plink2 plink bcftools samtools r-base
conda activate popgen
```


Then run the scripts in order from the project root:

```
./scripts/01_download_data.sh
./scripts/02_make_population_lists.sh
./scripts/03_compute_frequencies.sh
Rscript scripts/04_proportion_tests.R
```


Outputs are written to `results/tables/`.

## Next steps

1. Compute observed genotype counts and test Hardy-Weinberg equilibrium.
2. Compute pairwise r-squared to establish haplotype structure in the region.
3. Intersect differentiated positions with the CPIC actionable variant list.
4. Extend to the remaining CPIC pharmacogenes.
5. Add GWD, MSL and LWK to separate West African from pan-African patterns.
6. Cross-check frequencies against gnomAD.

## References

Mouton M, Davidson B, Taylor J, Blockman M, Jones E, Freercks R, Mnika K,
Dandara C. Pharmacogenetics of Mycophenolic Acid in Patients of African Descent:
Underrepresentation of African Data. *Clinical and Translational Science*, 2026.
https://doi.org/10.1111/cts.70599

Levens AD, Moes DJAR, Boer Y, de Vries APJ, de Vries DK, van der Helm D,
Meziyerh S, Roelen DL, Böhringer S, Van Gelder T, Swen JJ. Lower Dose-Normalized
Tacrolimus Exposure in CYP3A5*6 vs. *3 Loss-of-Function Allele Carriers.
*Clinical Pharmacology and Therapeutics*, 2026.
https://doi.org/10.1002/cpt.70162

The 1000 Genomes Project Consortium. A global reference for human genetic
variation. *Nature* 526, 68–74 (2015).

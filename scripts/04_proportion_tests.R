#!/usr/bin/env Rscript
# 04_proportion_tests.R
# Two-sample proportion tests comparing CYP3A5*1 frequency between populations.
#
# Continuity correction is applied (prop.test's default) and stated explicitly,
# because the uncorrected test gives p = 0.074 for YRI vs ESN where the
# corrected test gives p = 0.100, from identical data.
#
# Run from the project root: Rscript scripts/04_proportion_tests.R
# Requires: 03_compute_frequencies.sh to have run first.

freq_file <- "results/tables/cyp3a5_rs776746_frequencies.tsv"

if (!file.exists(freq_file)) {
  stop("Cannot find ", freq_file,
       "\nRun this from the project root: Rscript scripts/04_proportion_tests.R")
}

freq <- read.delim(freq_file, stringsAsFactors = FALSE)

# Run one pairwise comparison and return a single-row data frame.
compare <- function(pop1, pop2) {
  a <- freq[freq$population == pop1, ]
  b <- freq[freq$population == pop2, ]
  test <- prop.test(c(a$ac_alt, b$ac_alt), c(a$an, b$an), correct = TRUE)
  data.frame(
    comparison = paste(pop1, "vs", pop2),
    freq1      = round(a$ac_alt / a$an, 4),
    freq2      = round(b$ac_alt / b$an, 4),
    diff_pp    = round((a$ac_alt / a$an - b$ac_alt / b$an) * 100, 2),
    ci_low_pp  = round(test$conf.int[1] * 100, 2),
    ci_high_pp = round(test$conf.int[2] * 100, 2),
    p_value    = signif(test$p.value, 3)
  )
}

results <- rbind(
  compare("YRI", "CEU"),
  compare("YRI", "ESN"),
  compare("CEU", "GBR")
)

print(results, row.names = FALSE)

write.csv(results, "results/tables/cyp3a5_proportion_tests.csv", row.names = FALSE)
cat("\nWritten: results/tables/cyp3a5_proportion_tests.csv\n")

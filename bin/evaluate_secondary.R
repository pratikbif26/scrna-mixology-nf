#!/usr/bin/env Rscript
# Evaluate a finished run's clusters and measures against a second set of labels. Writes to the working directory.
a <- commandArgs(trailingOnly = TRUE)  # cells.csv labels.csv
cl <- read.csv(a[1])
write.csv(cl[c("barcode", "cluster")], "clusters.csv", row.names = FALSE)
write.csv(cl[c("barcode", "score")], "scores.csv", row.names = FALSE)
write.csv(cl[c("barcode", "silhouette", "genes", "umis", "element_consistency")], "baselines.csv", row.names = FALSE)
status <- system2("evaluate.R", c("--clusters", "clusters.csv", "--labels", shQuote(a[2]),
                                  "--scores", "scores.csv", "--baselines", "baselines.csv", "--seed", "1"))
quit(status = status)

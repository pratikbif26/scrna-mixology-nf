#!/usr/bin/env Rscript
# Input is the cluster of every cell in every run. No labels.
source(Sys.which("lib.R"))
a <- args()
runs <- read.csv(a$clusters, check.names = FALSE)
score <- consistency_score(runs[names(runs) != "barcode"])
write.csv(data.frame(barcode = runs$barcode, score = score), "scores.csv", row.names = FALSE)

#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
a <- args()
cl <- read.csv(a$clusters)
lab <- read.csv(a$labels, colClasses = "character")
cl$label <- lab$label[match(cl$barcode, lab$barcode)]
cl$wrong <- wrong_cells(cl$cluster, cl$label)
for (f in c(a$scores, a$baselines)) {
  t <- read.csv(f)
  cl <- cbind(cl, t[match(cl$barcode, t$barcode), names(t) != "barcode", drop = FALSE])
}
write.csv(cl, "cells.csv", row.names = FALSE)

# AUROC of the score and each baseline, with bootstrap intervals on the same resamples
measures <- c("score", "silhouette", "genes", "umis", "element_consistency")
all_auroc <- function(i) vapply(measures, function(m) auroc(cl[[m]][i], cl$wrong[i]), 0)
point <- all_auroc(seq_len(nrow(cl)))
set.seed(as.integer(a$seed))
boot <- replicate(2000, all_auroc(sample(nrow(cl), replace = TRUE)))
interval <- function(x) quantile(x, c(0.025, 0.975), na.rm = TRUE, names = FALSE)
ci <- apply(boot, 1, interval)
gap <- apply(boot, 1, function(x) interval(boot["score", ] - x))
write.csv(data.frame(
  measure = measures, auroc = point, low = ci[1, ], high = ci[2, ],
  score_minus_this = point[["score"]] - point, difference_low = gap[1, ], difference_high = gap[2, ]
), "auroc.csv", row.names = FALSE)

jsonlite::write_json(c(
  list(n_cells = nrow(cl), n_clusters = length(unique(cl$cluster)),
       ari = ari(cl$cluster, cl$label), n_wrong = sum(cl$wrong),
       score_mean = mean(cl$score), score_median = median(cl$score), score_min = min(cl$score)),
  setNames(as.list(point), paste0("auroc_", measures))
), "metrics.json", auto_unbox = TRUE, pretty = TRUE, digits = 6, na = "null")

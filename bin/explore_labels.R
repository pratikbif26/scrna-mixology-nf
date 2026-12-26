#!/usr/bin/env Rscript
# Exploratory, written after the blood test: how the two label columns differ on the reference clusters.
source(Sys.which("lib.R"))
a <- commandArgs(trailingOnly = TRUE)  # cells.csv (subpop run) celltype_labels.csv
d <- read.csv(a[1])
fine <- read.csv(a[2], colClasses = "character")
d$fine <- fine$label[match(d$barcode, fine$barcode)]
d$wrong_fine <- wrong_cells(d$cluster, d$fine)
by_type <- do.call(rbind, lapply(split(d, d$fine), function(x) data.frame(
  subpop = x$label[1], celltype = x$fine[1], cells = nrow(x), wrong_subpop = sum(x$wrong),
  wrong_celltype = sum(x$wrong_fine), median_score = round(median(x$score), 3))))
print(by_type[order(by_type$subpop, by_type$celltype), ], row.names = FALSE)
cat("\nreference clusters (rows) by subpop\n"); print(table(d$cluster, d$label))
cat("\nmedian score and size by cluster\n"); print(aggregate(score ~ cluster, d, function(s) round(c(median = median(s), n = length(s)), 3)))
group <- ifelse(d$wrong, "wrong under subpop", ifelse(d$wrong_fine, "wrong under celltype only", "right under both"))
cat("\nmedian score by group\n"); print(tapply(d$score, group, median)); print(table(group))
cat("\nwrong subpop cells by cluster\n"); print(table(d$cluster[d$wrong], d$label[d$wrong]))
cat("\nAUROC of the score for celltype-only errors against cells right under both:", with(d[!d$wrong, ], auroc(score, wrong_fine)), "\n")

#!/usr/bin/env Rscript
# pbmc_facs (fastglmpca) -> SingleCellExperiment with both label columns, and celltype labels as csv.
suppressPackageStartupMessages(library(SingleCellExperiment))
a <- commandArgs(trailingOnly = TRUE)  # pbmc_facs.RData output.rds celltype_labels.csv
load(a[1])
s <- pbmc_facs$samples
counts <- pbmc_facs$counts
# column names are the barcode plus a suffix, in sample order; barcodes alone repeat
stopifnot(ncol(counts) == nrow(s), startsWith(colnames(counts), paste0(s$barcode, "-")), !anyDuplicated(colnames(counts)))
saveRDS(SingleCellExperiment(list(counts = counts), colData = data.frame(
  subpop = as.character(s$subpop), celltype = as.character(s$celltype), row.names = colnames(counts))), a[2])
write.csv(data.frame(barcode = colnames(counts), label = as.character(s$celltype)), a[3], row.names = FALSE)
cat(nrow(counts), "genes,", ncol(counts), "cells\n")

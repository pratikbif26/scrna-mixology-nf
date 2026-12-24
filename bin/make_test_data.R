#!/usr/bin/env Rscript
# Seeded subset of the 3-line data with thinned UMIs, so that some cells are hard to group.
suppressPackageStartupMessages(library(SingleCellExperiment))
a <- commandArgs(trailingOnly = TRUE)  # input.RData output.rds n_cells fraction
e <- new.env()
load(a[1], envir = e)
x <- e$sce_sc_10x_qc
set.seed(1)
x <- x[, sort(sample(ncol(x), as.integer(a[3])))]
m <- DropletUtils::downsampleMatrix(Matrix::Matrix(counts(x), sparse = TRUE), as.numeric(a[4]))
dimnames(m) <- dimnames(counts(x))
saveRDS(SingleCellExperiment(list(counts = m), colData = colData(x)[, "cell_line", drop = FALSE]), a[2])

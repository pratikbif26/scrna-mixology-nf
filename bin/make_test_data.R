#!/usr/bin/env Rscript
# Seeded subset of one object (default: the 3-line data) with thinned UMIs, so that some cells are hard to group.
suppressPackageStartupMessages(library(SingleCellExperiment))
a <- commandArgs(trailingOnly = TRUE)  # input.RData output.rds n_cells|all fraction [object]
e <- new.env()
load(a[1], envir = e)
x <- get(if (length(a) > 4) a[5] else "sce_sc_10x_qc", envir = e, inherits = FALSE)
set.seed(1)
x <- x[, sort(sample(ncol(x), if (a[3] == "all") ncol(x) else as.integer(a[3])))]
m <- DropletUtils::downsampleMatrix(Matrix::Matrix(counts(x), sparse = TRUE), as.numeric(a[4]))
dimnames(m) <- dimnames(counts(x))
saveRDS(SingleCellExperiment(list(counts = m), colData = colData(x)[, "cell_line", drop = FALSE]), a[2])

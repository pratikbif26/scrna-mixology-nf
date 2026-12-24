#!/usr/bin/env Rscript
# Drop outlier cells: few counts, few genes, or a high mitochondrial share.
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(scuttle)})
a <- args()
sce <- readRDS("in.rds")
n <- as.numeric(a$mads)

mito <- mito_genes(rownames(sce))
qc <- perCellQCMetrics(sce, subsets = list(mito = mito))
drop <- isOutlier(qc$sum, nmads = n, type = "lower", log = TRUE) |
  isOutlier(qc$detected, nmads = n, type = "lower", log = TRUE)
if (length(mito)) drop <- drop | isOutlier(qc$subsets_mito_percent, nmads = n, type = "higher")
message("Mitochondrial genes matched: ", length(mito))
if (length(mito)) message("Median mitochondrial percentage: ", round(median(qc$subsets_mito_percent), 3))
message("Removed ", sum(drop), " of ", ncol(sce), " cells; ", sum(!drop), " kept")
sce$detected <- qc$detected
saveRDS(sce[, !drop], "filtered.rds")

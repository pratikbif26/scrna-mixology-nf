#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(scran); library(scuttle)})
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
if (a$method == "scran") {
  sce <- computeSumFactors(sce, clusters = quickCluster(sce, min.size = min(100, ncol(sce) %/% 2)))
} else if (a$method == "libsize") {
  sce <- computeLibraryFactors(sce)
} else {
  stop("Unknown normalisation: ", a$method)
}
saveRDS(logNormCounts(sce), "normalised.rds")

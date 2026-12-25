#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(scran); library(scuttle)})
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
if (a$method == "sctransform") {
  # Pearson residuals stand in for log counts; genes are ranked by residual variance.
  # vst needs a dgCMatrix; thinned counts arrive in another sparse format
  fit <- sctransform::vst(as(counts(sce), "CsparseMatrix"), verbosity = 0)
  sce <- sce[rownames(fit$y), ]
  assay(sce, "logcounts") <- fit$y
  metadata(sce)$hvg_ranked <- rownames(fit$y)[order(fit$gene_attr$residual_variance, decreasing = TRUE)]
  saveRDS(sce, "normalised.rds")
  quit(save = "no")
}
if (a$method == "scran") {
  sce <- computeSumFactors(sce, clusters = quickCluster(sce, min.size = min(100, ncol(sce) %/% 2)))
} else if (a$method == "libsize") {
  sce <- computeLibraryFactors(sce)
} else {
  stop("Unknown normalisation: ", a$method)
}
saveRDS(logNormCounts(sce), "normalised.rds")

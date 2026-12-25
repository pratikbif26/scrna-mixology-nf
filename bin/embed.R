#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(scran); library(scater)})
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
n <- as.integer(a$n_hvg)
ranked <- metadata(sce)$hvg_ranked
hvg <- if (is.null(ranked)) getTopHVGs(modelGeneVar(sce), n = n) else head(ranked, n)
message("Genes used: ", length(hvg), " of ", n, " asked")
metadata(sce)$genes_used <- length(hvg)
sce <- runPCA(sce, subset_row = hvg, ncomponents = as.integer(a$n_pcs),
              BSPARAM = BiocSingular::IrlbaParam())
saveRDS(sce, "embedded.rds")

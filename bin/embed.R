#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(scran); library(scater)})
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
hvg <- getTopHVGs(modelGeneVar(sce), n = as.integer(a$n_hvg))
sce <- runPCA(sce, subset_row = hvg, ncomponents = as.integer(a$n_pcs),
              BSPARAM = BiocSingular::IrlbaParam())
saveRDS(sce, "embedded.rds")

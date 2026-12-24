#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages(library(SingleCellExperiment))
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
keep <- scDblFinder::scDblFinder(sce)$scDblFinder.class == "singlet"
message("Removed ", sum(!keep), " predicted doublets of ", ncol(sce), " cells")
saveRDS(sce[, keep], "doublets.rds")

#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
suppressPackageStartupMessages({library(SingleCellExperiment); library(bluster)})
a <- args()
sce <- readRDS("in.rds")
set.seed(as.integer(a$seed))
cl <- clusterRows(reducedDim(sce, "PCA"), NNGraphParam(
  k = 10, cluster.fun = "leiden",
  cluster.args = list(objective_function = "modularity", resolution = as.numeric(a$resolution))))
write.csv(data.frame(barcode = colnames(sce), cluster = as.integer(cl), detected = sce$detected,
                     genes_used = metadata(sce)$genes_used),
          a$out, row.names = FALSE)

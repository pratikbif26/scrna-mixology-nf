#!/usr/bin/env Rscript
# Simpler per-cell measures, all on the reference setting. No labels.
source(Sys.which("lib.R"))
suppressPackageStartupMessages(library(SingleCellExperiment))
sce <- readRDS("reference.rds")
ref <- read.csv("reference.csv")
stopifnot(identical(ref$barcode, colnames(sce)))
sil <- cluster::silhouette(ref$cluster, dist(reducedDim(sce, "PCA")))
if (!inherits(sil, "silhouette")) stop("Silhouette needs at least two reference clusters")
seeds <- lapply(sort(list.files("seeds", full.names = TRUE)), function(f) {
  t <- read.csv(f)
  stopifnot(setequal(t$barcode, ref$barcode))
  t$cluster[match(ref$barcode, t$barcode)]
})
message("Seed reruns: ", length(seeds), "; distinct clusterings: ", length(unique(seeds)))
write.csv(data.frame(
  barcode = ref$barcode,
  silhouette = sil[, "sil_width"],
  genes = Matrix::colSums(counts(sce) > 0),
  umis = Matrix::colSums(counts(sce)),
  element_consistency = ClustAssess::element_consistency(seeds)
), "baselines.csv", row.names = FALSE)

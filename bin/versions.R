#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
a <- args()
pk <- c("SingleCellExperiment", "scran", "scater", "scuttle", "scDblFinder", "bluster", "igraph",
        "aricode", "DropletUtils", "decontX", "SingleR", "celldex", "sctransform", "ClustAssess")
writeLines(c(
  paste0("seed: ", a$seed), paste0("commit: ", a$commit), paste0("nextflow: ", a$nextflow),
  paste0("R: ", getRversion()), "packages:",
  vapply(pk, function(p) paste0("  ", p, ": ", packageVersion(p)), "")
), "versions.yml")

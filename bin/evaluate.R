#!/usr/bin/env Rscript
source(Sys.which("lib.R"))
a <- args()
cl <- read.csv(a$clusters)
lab <- read.csv(a$labels, colClasses = "character")
cl$label <- lab$label[match(cl$barcode, lab$barcode)]
cl$wrong <- wrong_cells(cl$cluster, cl$label)
write.csv(cl, "cells.csv", row.names = FALSE)
jsonlite::write_json(list(
  n_cells = nrow(cl), n_clusters = length(unique(cl$cluster)),
  ari = ari(cl$cluster, cl$label), n_wrong = sum(cl$wrong)
), "metrics.json", auto_unbox = TRUE, pretty = TRUE, digits = 6)

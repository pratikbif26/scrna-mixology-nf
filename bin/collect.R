#!/usr/bin/env Rscript
# One table: a row per cell, a column per run, NA where a run filtered the cell out.
source(Sys.which("lib.R"))
files <- sort(list.files(pattern = "^clusters_.*\\.csv$"))
runs <- lapply(files, read.csv)
names(runs) <- sub("^clusters_(.*)\\.csv$", "\\1", files)
write.csv(merge_runs(runs), "clusters.csv", row.names = FALSE)
# fewer genes than asked are used when a method keeps fewer, so record the real number
write.csv(data.frame(run = names(runs), genes_used = vapply(runs, function(r) r$genes_used[1], 1L)),
          "runs.csv", row.names = FALSE)
message(length(files), " runs collected")

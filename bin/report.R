#!/usr/bin/env Rscript
# One HTML page: the method comparison (if labels exist) and the lowest-scoring cells. Reads results only.
source(Sys.which("lib.R"))
a <- args()  # --scores --clusters [--cells --auroc] --versions
flagged <- merge(read.csv(a$scores), read.csv(a$clusters), by = "barcode")
if (!is.null(a$cells)) {
  cells <- read.csv(a$cells)
  flagged <- merge(flagged, cells[c("barcode", "label", "wrong")], by = "barcode")
}
n <- nrow(flagged)
flagged <- head(flagged[order(flagged$score, flagged$barcode, method = "radix"), ], 50)

comparison <- if (is.null(a$auroc)) "<p>No labels were given, so nothing was evaluated.</p>" else {
  c(sprintf("<p>%d of %d cells differ from the majority label of their reference cluster.", sum(cells$wrong), nrow(cells)),
    "AUROC is the chance that a wrong cell has a lower value than a right one: 0.5 is guessing.</p>",
    html_table(read.csv(a$auroc)))
}
writeLines(c(
  "<!DOCTYPE html>", '<html lang="en"><head><meta charset="utf-8"><title>scrna-mixology-nf report</title>',
  "<style>body{font-family:sans-serif;margin:2em;max-width:70em}table{border-collapse:collapse}td,th{border:1px solid #ccc;padding:4px 8px;text-align:left}</style>",
  "</head><body><h1>scrna-mixology-nf report</h1>",
  "<p><strong>A low score is not proof that a cell is wrong.</strong> On the blood data this score did not beat the baselines; see the README.</p>",
  "<h2>Method comparison</h2>", comparison,
  "<h2>Lowest-scoring cells</h2>",
  sprintf("<p>The %d lowest of %d cells. No cut-off for flagging a cell has been set. Every cell's score is in the results folder.</p>", nrow(flagged), n),
  html_table(flagged),
  "<h2>Versions</h2><pre>", html_escape(readLines(a$versions)), "</pre></body></html>"), "report.html")

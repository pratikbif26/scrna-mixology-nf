# Rscript tests/compare_expected.R results/evaluation/metrics.json tests/expected/metrics.json
a <- commandArgs(trailingOnly = TRUE)
got <- jsonlite::read_json(a[1])
want <- jsonlite::read_json(a[2])
# counts must match exactly; the rest within the stated tolerance
tolerance <- function(key) {
  if (startsWith(key, "n_")) 0 else if (startsWith(key, "score_")) 1e-4 else 0.02
}
bad <- Filter(function(key) {
  !is.numeric(got[[key]]) || abs(got[[key]] - want[[key]]) > tolerance(key)
}, names(want))
for (key in names(want)) cat(sprintf("%-26s got %s saved %s\n", key, format(got[[key]]), format(want[[key]])))
if (length(bad)) stop("Differs from saved values: ", paste(bad, collapse = ", "))
cat("ok\n")

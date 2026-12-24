# Rscript tests/compare_expected.R results/evaluation/metrics.json tests/expected/metrics.json
a <- commandArgs(trailingOnly = TRUE)
got <- jsonlite::read_json(a[1])
want <- jsonlite::read_json(a[2])
tolerance <- 0.02
stopifnot(got$n_cells == want$n_cells)
if (abs(got$ari - want$ari) > tolerance) stop("ARI ", got$ari, " differs from saved ", want$ari)
cat("ok: ARI", got$ari, "saved", want$ari, "\n")

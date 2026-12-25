# Run from the repo root: Rscript tests/test_score.R
source("bin/lib.R")

# cluster 1 is mostly "a", cluster 2 mostly "b"
stopifnot(identical(
  wrong_cells(c(1, 1, 1, 2, 2, 2), c("a", "a", "b", "b", "b", "a")),
  c(FALSE, FALSE, TRUE, FALSE, FALSE, TRUE)))
# two clusters may share one majority label (over-clustering is not an error)
stopifnot(!any(wrong_cells(c(1, 2), c("a", "a"))))
# factor labels behave like strings
stopifnot(!any(wrong_cells(c(1, 1), factor(c("b", "b"), levels = c("a", "b")))))
# integer clusters against text labels
stopifnot(isTRUE(all.equal(ari(c(1L, 1L, 2L), c("a", "a", "b")), 1)))
# mitochondrial genes by Ensembl ID or symbol; no match on Ensembl data is an error
stopifnot(identical(mito_genes(c("ENSG00000141510", "ENSG00000198888.2")), 2L))
stopifnot(identical(mito_genes(c("TP53", "MT-ND1")), 2L))
stopifnot(inherits(try(mito_genes("ENSG00000141510"), silent = TRUE), "try-error"))
# runs that kept different cells are lined up by barcode, with NA for a missing cell
merged <- merge_runs(list(x = data.frame(barcode = c("b", "a"), cluster = c(2L, 1L)),
                          y = data.frame(barcode = "b", cluster = 7L)))
stopifnot(identical(merged, data.frame(barcode = c("a", "b"), x = c(1L, 2L), y = c(NA, 7L))))
cat("ok\n")

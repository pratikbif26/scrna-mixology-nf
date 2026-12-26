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
stopifnot(identical(mito_genes(c("ENSG00000141510", "MT-ND1", "ENSG00000198888")), 2:3))
stopifnot(inherits(try(mito_genes("ENSG00000141510"), silent = TRUE), "try-error"))
# runs that kept different cells are lined up by barcode, with NA for a missing cell
merged <- merge_runs(list(x = data.frame(barcode = c("b", "a"), cluster = c(2L, 1L)),
                          y = data.frame(barcode = "b", cluster = 7L)))
stopifnot(identical(merged, data.frame(barcode = c("a", "b"), x = c(1L, 2L), y = c(NA, 7L))))
# consistency score, worked by hand. 4 cells, 3 runs; cell 1 is filtered out of run c.
runs <- data.frame(a = c(1, 1, 2, 2), b = c(1, 1, 1, 2), c = c(NA, 1, 2, 2))
# pair a-b (all cells):     1/2, 1/2, 0, 0
# pair a-c (cells 2, 3, 4): -,   1,   1, 1   (cell 2 is alone both times)
# pair b-c (cells 2, 3, 4): -,   0,   0, 0
stopifnot(isTRUE(all.equal(consistency_score(runs), c(1/2, 1/2, 1/3, 1/3))))
# cluster numbers carry no meaning
relabelled <- transform(runs, b = c(9, 9, 9, 4))
stopifnot(identical(consistency_score(relabelled), consistency_score(runs)))
# a cell present in only one run has no score
stopifnot(is.na(consistency_score(data.frame(a = c(1, 1), b = c(NA, 1)))[1]))

# AUROC, low value = wrong. Pairs: 0.1<0.5, 0.1<0.9, 0.5=0.5 (half), 0.5<0.9 -> 3.5 of 4
stopifnot(all.equal(auroc(c(0.1, 0.5, 0.5, 0.9), c(TRUE, TRUE, FALSE, FALSE)), 0.875))
stopifnot(auroc(c(1, 2), c(FALSE, TRUE)) == 0)
stopifnot(is.na(auroc(c(1, 2), c(FALSE, FALSE))))
# no score at all is undefined; a score missing for some cells is still an error
stopifnot(is.na(auroc(c(NA_real_, NA_real_), c(TRUE, FALSE))))
stopifnot(inherits(try(auroc(c(1, NA), c(TRUE, FALSE)), silent = TRUE), "try-error"))

# text from the input cannot inject HTML
stopifnot(identical(html_table(data.frame(label = "<b>&", score = 1/3))[3], "<tr><td>&lt;b&gt;&amp;</td><td>0.333</td></tr>"))

cat("ok\n")

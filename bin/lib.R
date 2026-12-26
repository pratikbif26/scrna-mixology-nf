# Shared helpers, sourced by the other scripts.
args <- function(defaults = list()) {
  a <- commandArgs(trailingOnly = TRUE)
  stopifnot(length(a) %% 2 == 0)
  keys <- gsub("-", "_", sub("^--", "", a[c(TRUE, FALSE)]))
  modifyList(defaults, as.list(setNames(a[c(FALSE, TRUE)], keys)))
}

# Protein-coding mitochondrial genes (Ensembl IDs); org.Hs.eg.db has no Ensembl mapping for them.
mito_ensembl <- paste0("ENSG00000", c(
  "198888", "198763", "198804", "198712", "228253", "198899", "198938",
  "198840", "212907", "198886", "198786", "198695", "198727"))

# Positions of mitochondrial genes: Ensembl IDs (version suffix allowed) or MT- symbols, which can be mixed.
mito_genes <- function(ids) {
  found <- which(grepl("^MT-", ids) | sub("\\..*", "", ids) %in% mito_ensembl)
  if (!length(found) && any(grepl("^ENSG", ids))) stop("Ensembl gene IDs, but no mitochondrial gene matched")
  found
}

# Both arguments as factors: aricode turns text labels into NA otherwise.
ari <- function(cluster, label) aricode::ARI(factor(cluster), factor(label))

# runs: named list of data frames (barcode, cluster). Returns barcode plus one column per run.
merge_runs <- function(runs) {
  cells <- sort(unique(unlist(lapply(runs, function(r) r$barcode))), method = "radix")
  columns <- lapply(runs, function(r) r$cluster[match(cells, r$barcode)])
  data.frame(barcode = cells, columns, check.names = FALSE)
}

# How consistently each cell keeps its cluster-mates across runs (definition: see README).
# runs: one row per cell, one column per run, NA where the run filtered the cell out.
consistency_score <- function(runs) {
  runs <- lapply(runs, function(r) match(r, unique(r[!is.na(r)])))
  total <- pairs <- numeric(length(runs[[1]]))
  for (i in seq_len(length(runs) - 1)) for (j in (i + 1):length(runs)) {
    both <- which(!is.na(runs[[i]]) & !is.na(runs[[j]]))
    a <- runs[[i]][both]
    b <- runs[[j]][both]
    joint <- a + max(a, 0L) * (b - 1L)
    shared <- tabulate(joint)[joint]
    either <- tabulate(a)[a] + tabulate(b)[b] - shared - 1  # other cells in either cluster
    value <- ifelse(either == 0, 1, (shared - 1) / either)
    total[both] <- total[both] + value
    pairs[both] <- pairs[both] + 1
  }
  ifelse(pairs == 0, NA_real_, total / pairs)
}

# Chance that a wrong cell has a lower value than a right one; ties count half.
auroc <- function(value, wrong) {
  if (all(is.na(value))) return(NA_real_)  # a single run has no pairs, so no score
  stopifnot(length(value) == length(wrong), !anyNA(value), !anyNA(wrong))
  n_wrong <- sum(wrong)
  n_right <- sum(!wrong)
  if (n_wrong == 0 || n_right == 0) return(NA_real_)
  (sum(rank(value)[!wrong]) - n_right * (n_right + 1) / 2) / (as.numeric(n_wrong) * n_right)
}

# A cell is wrong when its label differs from the majority label of its cluster.
wrong_cells <- function(cluster, label) {
  stopifnot(length(cluster) == length(label), !anyNA(cluster), !anyNA(label))
  majority <- tapply(as.character(label), cluster, function(x) names(which.max(table(x))))
  as.vector(as.character(label) != majority[as.character(cluster)])
}

# Labels and barcodes come from the input file, so they are escaped before going into HTML.
html_escape <- function(x) {
  x <- gsub("&", "&amp;", as.character(x), fixed = TRUE)
  gsub(">", "&gt;", gsub("<", "&lt;", x, fixed = TRUE), fixed = TRUE)
}

html_table <- function(d) {
  cell <- function(x, tag) paste0("<", tag, ">", html_escape(x), "</", tag, ">", collapse = "")
  d[] <- lapply(d, function(x) if (is.double(x)) round(x, 3) else x)
  rows <- vapply(seq_len(nrow(d)), function(i) cell(vapply(d[i, ], as.character, ""), "td"), "")
  c("<table>", paste0("<tr>", c(cell(names(d), "th"), rows), "</tr>"), "</table>")
}

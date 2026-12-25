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

# Positions of mitochondrial genes, for Ensembl IDs (version suffix allowed) or MT- symbols.
mito_genes <- function(ids) {
  if (!any(grepl("^ENSG", ids))) return(which(grepl("^MT-", ids)))
  found <- which(sub("\\..*", "", ids) %in% mito_ensembl)
  if (!length(found)) stop("Ensembl gene IDs, but no mitochondrial gene matched")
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

# A cell is wrong when its label differs from the majority label of its cluster.
wrong_cells <- function(cluster, label) {
  stopifnot(length(cluster) == length(label), !anyNA(cluster), !anyNA(label))
  majority <- tapply(as.character(label), cluster, function(x) names(which.max(table(x))))
  as.vector(as.character(label) != majority[as.character(cluster)])
}

#!/usr/bin/env Rscript
# Any count input -> SingleCellExperiment with raw counts, plus labels.csv if labels exist.
source(Sys.which("lib.R"))
suppressPackageStartupMessages(library(SingleCellExperiment))
a <- args()

read_input <- function(path, object) {
  if (dir.exists(path) || grepl("\\.h5$", path)) return(DropletUtils::read10xCounts(path, col.names = TRUE))
  if (grepl("\\.rds$", path, ignore.case = TRUE)) return(readRDS(path))
  if (grepl("\\.(rdata|rda)$", path, ignore.case = TRUE)) {
    env <- new.env()
    found <- load(path, envir = env)
    if (is.null(object)) {
      if (length(found) != 1) stop("Pick one with --sce_object: ", paste(found, collapse = ", "))
      object <- found
    }
    return(get(object, envir = env, inherits = FALSE))
  }
  # csv/tsv: genes in rows, cells in columns, gene names first
  m <- as.matrix(read.delim(path, sep = if (grepl("\\.tsv", path)) "\t" else ",",
                            row.names = 1, check.names = FALSE))
  SingleCellExperiment(list(counts = Matrix::Matrix(m, sparse = TRUE)))
}

x <- read_input(a$input, a$object)
sce <- SingleCellExperiment(list(counts = counts(x)), colData = colData(x))
if (is.null(colnames(sce))) stop("Input has no cell barcodes as column names")
stopifnot(!anyDuplicated(colnames(sce)))
sce <- sce[Matrix::rowSums(counts(sce)) > 0, Matrix::colSums(counts(sce)) > 0]

labels <- NULL
if (!is.null(a$labels)) {
  t <- read.csv(a$labels, colClasses = "character")
  stopifnot(c("barcode", "label") %in% names(t))
  labels <- t$label[match(colnames(sce), t$barcode)]
} else if (a$label_col %in% names(colData(sce))) {
  labels <- as.character(sce[[a$label_col]])
}
if (!is.null(labels)) {
  if (anyNA(labels)) stop(sum(is.na(labels)), " cells have no label")
  write.csv(data.frame(barcode = colnames(sce), label = labels), "labels.csv", row.names = FALSE)
}
colData(sce) <- colData(sce)[, 0]  # labels must not reach the analysis steps
saveRDS(sce, "sce.rds")

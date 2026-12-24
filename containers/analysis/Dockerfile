# R 4.6.2 on Ubuntu 26.04, Bioconductor 3.24, all packages from one dated snapshot
FROM rocker/r-ver@sha256:110cf95959f349835d9885b80772332a2bae4512c19afce99828d4a194ebe84c

RUN apt-get update && apt-get install -y --no-install-recommends \
        libcurl4-openssl-dev libssl-dev libxml2-dev zlib1g-dev libbz2-dev liblzma-dev \
        libglpk-dev libfontconfig1-dev libfreetype-dev libpng-dev libtiff-dev libjpeg-dev \
        libharfbuzz-dev libfribidi-dev libuv1-dev cmake procps \
    && rm -rf /var/lib/apt/lists/*

RUN cat >> "$(R RHOME)/etc/Rprofile.site" <<'R'
options(repos = c(CRAN = "https://p3m.dev/cran/__linux__/resolute/2026-12-01"),
        BioC_mirror = "https://p3m.dev/bioconductor/2026-12-01",
        Ncpus = parallel::detectCores())
R

# install.packages only warns on failure, so check every package at the end
RUN Rscript -e 'install.packages("BiocManager")' \
    && Rscript -e 'p <- c("SingleCellExperiment", "scran", "scater", "scuttle", "scDblFinder", "DropletUtils", "decontX", "SingleR", "celldex", "sctransform", "bluster", "BiocSingular", "AnnotationDbi", "org.Hs.eg.db", "ClustAssess", "aricode", "jsonlite", "igraph"); BiocManager::install(p, version = "3.24", ask = FALSE, update = FALSE); for (i in p) loadNamespace(i); stopifnot(packageVersion("ClustAssess") == "1.2.0")'

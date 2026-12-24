#!/usr/bin/env bash
# Download every file in conf/checksums.tsv, verify it, and build the test subset.
# Usage: bin/download_data.sh [analysis_image]
set -euo pipefail
cd "$(dirname "$0")/.."
image=${1:-ghcr.io/pratikbif26/scrna-mixology-nf/analysis:0.1.0}
mkdir -p data test_data
while IFS=$'\t' read -r url sum file; do
    [ -f "data/$file" ] || curl -sSfL --retry 3 -o "data/$file" "$url"
    echo "$sum  data/$file" | sha256sum -c -
done < conf/checksums.tsv
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w "$image" \
    Rscript bin/make_test_data.R data/sincell_with_class.RData test_data/cells3_subset.rds 300 0.01

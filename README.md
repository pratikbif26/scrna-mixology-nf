# scrna-mixology-nf

A Nextflow pipeline that aims to flag single cells likely to be grouped wrongly, and to test that flag against known labels.

**Question:** when a cell changes group across analysis settings, is it more likely to be in the wrong group?

## Status

Early. The grid of settings, the consistency score and the baselines run. The score has been evaluated only on tuning data (3-line, 0.1% of UMIs).
The 5-line check, the blood-data test, FASTQ input and the HTML report are not done yet.
The small test is reproduced on a fresh machine by GitHub Actions; the full analysis is not yet.

## The score

The score uses only the cluster of every cell in every run. True labels are never read.

- Take every unordered pair of the 243 runs.
- For a cell present in both runs, its cluster-mates in a run are the other cells in its cluster, counting only cells present in both runs.
- The pair value is the Jaccard overlap of the two sets of cluster-mates, |A and B| / |A or B|. If both sets are empty, it is 1.
- A pair in which the cell is missing from either run is skipped.
- The score is the mean over the remaining pairs. A cell with no such pair has no score.
- Degenerate runs (one cluster, or many) are included.

The grid: filter at 5, 3 or 2 median absolute deviations; library-size, scran or sctransform normalisation; 1000, 2000 or 5000 genes; 10, 20 or 50 principal components; Leiden resolution 0.5, 1.0 or 1.5.
The reference setting is 3 deviations, scran, 2000 genes, 20 components, resolution 1.0.

**Evaluation.** Cells kept by the reference run are evaluated. A cell is wrong if its label differs from the majority label of its reference cluster.
AUROC is the chance that a wrong cell has a lower value than a right one, ties counting half: 0.5 is guessing and 1 is perfect. Low means suspect for every measure, and no direction is flipped afterwards.

**Baselines,** all on the reference setting: silhouette width (on its principal components and clusters), genes detected per cell, UMIs per cell (added before any AUROC was computed), and ClustAssess element consistency over 30 reruns of normalisation, PCA and clustering with seeds 1 to 30.

Intervals are 95% percentile bootstraps over cells (2000 resamples, seed 1). Differences use the same resamples.

**Success rule, fixed before testing:** the score has a higher AUROC than the best baseline on the blood data.

## Results so far

All results below are from local runs. GitHub Actions checks only the small test.

### Score and baselines: 3-line data at 0.1% of UMIs

**This is tuning data, at one thinning level, with one thinning seed.** It is not a test of the success rule. 854 cells, 155 wrong.

| Measure | AUROC | 95% interval | Score minus this | 95% interval of the difference |
| --- | --- | --- | --- | --- |
| Consistency score | 0.730 | 0.692 to 0.766 | | |
| Silhouette width | 0.716 | 0.673 to 0.760 | 0.013 | -0.030 to 0.058 |
| UMIs per cell | 0.603 | 0.556 to 0.653 | 0.127 | 0.067 to 0.186 |
| Genes detected | 0.599 | 0.549 to 0.648 | 0.131 | 0.070 to 0.192 |
| ClustAssess element consistency | 0.575 | 0.529 to 0.621 | 0.155 | 0.100 to 0.208 |

- **The score cannot be told apart from silhouette width:** the interval of the difference includes zero.
- **The score costs far more.** It needs all 243 runs (about 30 minutes on 12 CPUs for this input), while silhouette width needs only the reference run (about a minute).
- The score separates wrong from right cells only moderately (median 0.235 against 0.305).
- One variant of the score has been run. The intervals do not cover variation between thinnings or datasets.

### All 243 runs

Range across runs, median in brackets. All 243 runs finished on both inputs.

| Input | Normalisation | Clusters | ARI | Wrong cells |
| --- | --- | --- | --- | --- |
| 100% | library size | 4 to 12 (9) | 0.321 to 0.869 (0.466) | 0 in every run |
| 100% | scran | 4 to 12 (8) | 0.322 to 0.869 (0.497) | 0 in every run |
| 100% | sctransform | 4 to 11 (7) | 0.353 to 0.868 (0.550) | 0 in every run |
| 0.1% | library size | 1 to 14 (4) | 0.000 to 0.519 (0.334) | 164 to 558 (220) |
| 0.1% | scran | 1 to 12 (4) | 0.000 to 0.553 (0.324) | 147 to 550 (225) |
| 0.1% | sctransform | 1 to 78 (4) | 0.000 to 0.714 (0.326) | 82 to 558 (244) |

At 0.1%, 23 runs put every cell in one cluster and 45 found only two. Wrong-cell counts are not directly comparable between runs, as many small clusters tend to lower them.
Some runs asked for 5000 genes used fewer at 0.1%: library size 4825, scran 4732 to 4795, sctransform 2881 to 3034.

### Reference setting on the full data


3-line data, 859 cells: ARI 0.50, 8 clusters, each from a single cell line, 0 wrong cells.

A cell counts as wrong only if its cell line differs from the majority line of its cluster, so splitting one line into several clusters is not counted. ARI does penalise that splitting.

## Thinning levels

To make cells harder to group, the experiment on the cell-line data thins UMIs to 100, 50, 25, 10, 3, 1, 0.3 and 0.1%, and reports every level. The blood data is not thinned. The levels are run one input at a time; all 243 runs have been done at 100% and 0.1% only.

3% and 1% were added before settings were frozen and before any run on the blood labels. Thinning to 10% may leave too few wrong cells to measure anything: a 300-cell subset had 0 wrong cells at 10%, 0 at 3% and 1 at 1%.

0.3% and 0.1% were added later, also before the freeze: on the full 3-line data (reference setting), every level from 100% to 1% gave 0 wrong cells. The levels were chosen by counting wrong cells only, before any score existed. Wrong cells below are for the reference setting.

| UMIs kept | Median UMIs per cell | Wrong cells |
| --- | --- | --- |
| 100% to 1% | | 0 |
| 0.3% | 330 | 9 |
| 0.1% | 110 | 155 |

A level with fewer than 20 wrong cells is too few to tune on. Cells at 0.1% are far thinner than in the original data. These runs were local, one thinning seed each.

## Test

`-profile test` runs 300 cells of the 3-line data, thinned to 1% of UMIs, and compares the result with `tests/expected/metrics.json`.
The test only checks that the code gives the same result. It does not show that the score works: the subset has a single wrong cell. It uses 12 runs and 3 seed reruns instead of 243 and 30.

## Run

Needs Nextflow 25.10+ and Docker.

```bash
docker build -t ghcr.io/pratikbif26/scrna-mixology-nf/analysis:0.1.0 containers/analysis
bin/download_data.sh                      # downloads, verifies checksums, builds the test subset
nextflow run . -profile test,docker       # small test
nextflow run . -profile docker --input data/sincell_with_class.RData --sce_object sce_sc_10x_qc

# the 0.1% level used for the results above
mkdir -p data/thinned
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w ghcr.io/pratikbif26/scrna-mixology-nf/analysis:0.1.0 \
    Rscript bin/make_test_data.R data/sincell_with_class.RData data/thinned/cells3_0.001.rds 902 0.001
nextflow run . -profile docker --input data/thinned/cells3_0.001.rds
```

`--input` takes a SingleCellExperiment (rds or RData), a 10x mtx folder, a 10x h5 file, or a csv/tsv matrix (genes in rows).
Labels come from the `cell_line` column, or from `--labels file.csv` with columns `barcode,label`. Without labels, evaluation is skipped.
By default every combination of the `grid_*` values in `nextflow.config` is run (243), and `results/grid/clusters.csv` holds the cluster of each cell in each run.
`results/grid/runs.csv` holds the number of genes each run really used, which can be lower than asked.
Scores are written to `results/score/`, and AUROC to `results/evaluation/auroc.csv`.
All parameters are in `nextflow.config`.

## Data

| Dataset | Use | Source |
| --- | --- | --- |
| 3 and 5 lung cancer cell lines, 10x | build, then check | [sc_mixology](https://github.com/LuyiTian/sc_mixology), "Benchmarking single cell RNA-sequencing analysis pipelines using mixture control experiments", doi:10.1038/s41592-019-0425-8 |
| Sorted blood immune cells (3,774) | final test, no tuning | `pbmc_facs` in [fastglmpca](https://github.com/stephenslab/fastglmpca), from doi:10.1038/ncomms14049 |

Limit of the blood data: the cell types were purified separately and combined later, so differences between runs can mix with differences between cell types.

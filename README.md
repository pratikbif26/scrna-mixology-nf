# scrna-mixology-nf

A Nextflow pipeline that aims to flag single cells likely to be grouped wrongly, and to test that flag against known labels.

**Question:** when a cell changes group across analysis settings, is it more likely to be in the wrong group?

## Status

Early. Counts go to clusters across a grid of settings, and the reference setting is scored against the true labels.
The confidence score, the baselines, the blood-data test, FASTQ input and the HTML report are not built yet.
The small test is reproduced on a fresh machine by GitHub Actions; the full analysis is not yet.

## Results so far

3-line data, reference setting, 859 cells: ARI 0.50, 8 clusters, each from a single cell line, 0 wrong cells. This was run locally and is not checked by GitHub Actions.

A cell counts as wrong only if its cell line differs from the majority line of its cluster, so splitting one line into several clusters is not counted. ARI does penalise that splitting.

## Thinning levels

To make cells harder to group, the experiment on the cell-line data thins UMIs to 100, 50, 25, 10, 3, 1, 0.3 and 0.1%, and reports every level. The blood data is not thinned. The sweep is not built yet.

3% and 1% were added before settings were frozen and before any run on the blood labels. Thinning to 10% may leave too few wrong cells to measure anything: a 300-cell subset had 0 wrong cells at 10%, 0 at 3% and 1 at 1%.

0.3% and 0.1% were added later, also before the freeze: on the full 3-line data (reference setting), every level from 100% to 1% gave 0 wrong cells. The levels were chosen by counting wrong cells only, before any score existed.

| UMIs kept | Median UMIs per cell | Wrong cells |
| --- | --- | --- |
| 100% to 1% | | 0 |
| 0.3% | 330 | 9 |
| 0.1% | 110 | 155 |

A level with fewer than 20 wrong cells is too few to tune on. Cells at 0.1% are far thinner than in the original data. These runs were local, one thinning seed each.

## Test

`-profile test` runs 300 cells of the 3-line data, thinned to 1% of UMIs, and compares the result with `tests/expected/metrics.json`.
The test only checks that the code gives the same result. It does not show that the score works: the score is not built yet, and the subset has a single wrong cell.

## Run

Needs Nextflow 25.10+ and Docker.

```bash
docker build -t ghcr.io/pratikbif26/scrna-mixology-nf/analysis:0.1.0 containers/analysis
bin/download_data.sh                      # downloads, verifies checksums, builds the test subset
nextflow run . -profile test,docker       # small test
nextflow run . -profile docker --input data/sincell_with_class.RData --sce_object sce_sc_10x_qc
```

`--input` takes a SingleCellExperiment (rds or RData), a 10x mtx folder, a 10x h5 file, or a csv/tsv matrix (genes in rows).
Labels come from the `cell_line` column, or from `--labels file.csv` with columns `barcode,label`. Without labels, evaluation is skipped.
By default every combination of the `grid_*` values in `nextflow.config` is run (243), and `results/grid/clusters.csv` holds the cluster of each cell in each run.
`results/grid/runs.csv` holds the number of genes each run really used, which can be lower than asked.
All parameters are in `nextflow.config`.

## Data

| Dataset | Use | Source |
| --- | --- | --- |
| 3 and 5 lung cancer cell lines, 10x | build, then check | [sc_mixology](https://github.com/LuyiTian/sc_mixology), "Benchmarking single cell RNA-sequencing analysis pipelines using mixture control experiments", doi:10.1038/s41592-019-0425-8 |
| Sorted blood immune cells (3,774) | final test, no tuning | `pbmc_facs` in [fastglmpca](https://github.com/stephenslab/fastglmpca), from doi:10.1038/ncomms14049 |

Limit of the blood data: the cell types were purified separately and combined later, so differences between runs can mix with differences between cell types.

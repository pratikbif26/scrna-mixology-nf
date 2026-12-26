<p align="center"><img src="docs/img/banner.svg" alt="Wrong Crowd: which single cells ended up in the wrong group?" width="100%"></p>

<h1 align="center">🧬 Wrong Crowd</h1>
<p align="center"><b>A Nextflow pipeline that flags single cells likely to be grouped wrongly, and tests that flag against known labels.</b></p>

<p align="center">
  <a href="https://github.com/pratikbif26/wrong-crowd/actions/workflows/ci.yml"><img alt="ci" src="https://github.com/pratikbif26/wrong-crowd/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Nextflow 25.10+" src="https://img.shields.io/badge/Nextflow-25.10%2B-23aa62?logo=nextflow&logoColor=white">
  <img alt="R" src="https://img.shields.io/badge/analysis-R-276DC3?logo=r&logoColor=white">
  <img alt="Docker" src="https://img.shields.io/badge/run%20with-Docker-2496ED?logo=docker&logoColor=white">
  <img alt="scRNA-seq" src="https://img.shields.io/badge/data-scRNA--seq-blueviolet">
  <img alt="Success rule: not met" src="https://img.shields.io/badge/success%20rule-not%20met-orange">
</p>

---

## 📌 Summary

> [!IMPORTANT]
> **The success rule was not met.**

The idea was that a cell which changes group across analysis settings is more likely to be in the wrong group.
On the blood data, the test fixed in advance, it did worse than all four simpler measures at finding wrong cells.
It did better than them on some thinned cell-line data, which does not count towards the rule.

**Question:** when a cell changes group across analysis settings, is it more likely to be in the wrong group?

## 🔀 How it works

```mermaid
flowchart LR
    A[Counts] --> B[Remove doublets]
    B --> C[243 settings:<br/>filter, normalise,<br/>genes, PCs, resolution]
    C --> D[Consistency score<br/>per cell]
    C --> E[Baselines on the<br/>reference setting]
    D --> F[Evaluate against<br/>known labels]
    E --> F
    F --> G[HTML report]
```

## 🚦 Status

The grid of settings, the consistency score, the baselines, the 5-line check, the blood test and the HTML report are done.
**Not done:** FASTQ input. The pipeline starts from counts.
The small test is reproduced on a fresh machine by GitHub Actions; the full analysis is not.

## 🎯 The score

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

## 📈 Results so far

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

### 5-line check

Run after the freeze on all 5-line cells, thinned with seed 1. **This does not enter the success rule.** Counts are from the reference run of each level; a level needs at least 20 wrong and 20 right cells.

| UMIs kept | Cells | Clusters | ARI | Wrong cells | Qualifies |
| --- | --- | --- | --- | --- | --- |
| 100% | 3628 | 12 | 0.591 | 8 | no |
| 50% | 3654 | 12 | 0.587 | 11 | no |
| 25% | 3668 | 10 | 0.687 | 17 | no |
| 10% | 3669 | 8 | 0.823 | 11 | no |
| 3% | 3615 | 5 | 0.984 | 26 | yes |
| 1% | 3556 | 5 | 0.843 | 244 | yes |
| 0.3% | 3553 | 6 | 0.144 | 1877 | yes |
| 0.1% | | | | | run failed |

**0.1% failed** in the reference run: scran normalisation stopped with `size factors should be positive`. The method was not changed, so this level has no counts.

For the three qualifying levels all 243 runs and 30 seed reruns finished with no failed task.

| UMIs kept | Measure | AUROC | 95% interval | Score minus this | 95% interval of the difference |
| --- | --- | --- | --- | --- | --- |
| 3% | Consistency score | 0.692 | 0.549 to 0.826 | | |
| 3% | Silhouette width | 0.799 | 0.703 to 0.877 | -0.107 | -0.220 to -0.001 |
| 3% | Genes detected | 0.727 | 0.611 to 0.832 | -0.035 | -0.151 to 0.073 |
| 3% | UMIs per cell | 0.717 | 0.599 to 0.828 | -0.025 | -0.142 to 0.081 |
| 3% | ClustAssess element consistency | 0.500 | 0.500 to 0.500 | 0.192 | 0.049 to 0.326 |
| 1% | Consistency score | 0.922 | 0.898 to 0.944 | | |
| 1% | Silhouette width | 0.833 | 0.811 to 0.854 | 0.089 | 0.066 to 0.112 |
| 1% | UMIs per cell | 0.782 | 0.751 to 0.813 | 0.139 | 0.110 to 0.169 |
| 1% | Genes detected | 0.780 | 0.748 to 0.812 | 0.142 | 0.112 to 0.172 |
| 1% | ClustAssess element consistency | 0.526 | 0.493 to 0.561 | 0.396 | 0.356 to 0.434 |
| 0.3% | Consistency score | 0.686 | 0.668 to 0.703 | | |
| 0.3% | Silhouette width | 0.574 | 0.555 to 0.592 | 0.113 | 0.090 to 0.137 |
| 0.3% | UMIs per cell | 0.549 | 0.530 to 0.568 | 0.137 | 0.112 to 0.162 |
| 0.3% | Genes detected | 0.545 | 0.526 to 0.565 | 0.141 | 0.116 to 0.166 |
| 0.3% | ClustAssess element consistency | 0.540 | 0.521 to 0.557 | 0.147 | 0.126 to 0.167 |

- The score is above every baseline at 1% and 0.3%. **At 3% silhouette width is above the score,** and genes detected and UMIs cannot be told apart from it.
- The 3% level has only 26 wrong cells, so its intervals are wide.
- At 0.3% more than half the cells count as wrong, and the reference clustering barely follows the labels (ARI 0.14).
- These are one dataset and one thinning seed per level.

### Blood data: the test of the success rule

**Result: not met.** With `subpop` labels the score's AUROC is 0.267. The best baseline, ClustAssess element consistency, has 0.414. The difference is -0.147 (95% interval -0.208 to -0.085).

3512 cells, 9 clusters. All 243 runs and 30 seed reruns finished with no failed task.

| Labels | Measure | AUROC | 95% interval | Score minus this | 95% interval of the difference |
| --- | --- | --- | --- | --- | --- |
| `subpop`, decides (64 wrong, ARI 0.58) | Consistency score | 0.267 | 0.196 to 0.339 | | |
| | ClustAssess element consistency | 0.414 | 0.391 to 0.444 | -0.147 | -0.208 to -0.085 |
| | Silhouette width | 0.388 | 0.328 to 0.448 | -0.122 | -0.166 to -0.077 |
| | Genes detected | 0.365 | 0.314 to 0.418 | -0.099 | -0.178 to -0.024 |
| | UMIs per cell | 0.351 | 0.301 to 0.408 | -0.084 | -0.172 to -0.002 |
| `celltype`, secondary (706 wrong, ARI 0.76) | Consistency score | 0.830 | 0.813 to 0.847 | | |
| | Silhouette width | 0.828 | 0.814 to 0.844 | 0.002 | -0.009 to 0.013 |
| | ClustAssess element consistency | 0.751 | 0.733 to 0.770 | 0.079 | 0.061 to 0.098 |
| | Genes detected | 0.592 | 0.573 to 0.611 | 0.238 | 0.216 to 0.260 |
| | UMIs per cell | 0.588 | 0.568 to 0.610 | 0.242 | 0.218 to 0.265 |

- With `subpop`, every measure is below 0.5: the wrong cells looked *less* suspect than the right ones. No direction is flipped.
- With `celltype`, the score cannot be told apart from silhouette width. This result does not count towards the rule.
- Why the two label columns differ so much has not been examined.

### After the test: why `subpop` and `celltype` differ

**Exploratory.** Done after the result was known, on the blood reference clusters. It changes no score, rule or saved value, and the result stands.

| `subpop` | `celltype` | Cells | Wrong under `subpop` | Wrong under `celltype` | Median score |
| --- | --- | --- | --- | --- | --- |
| B cell | CD19+ B | 709 | 0 | 0 | 0.788 |
| CD14+ | CD14+ Monocyte | 158 | 0 | 0 | 0.991 |
| CD34+ | CD34+ | 626 | 57 | 57 | 0.953 |
| NK cell | CD56+ NK | 630 | 3 | 3 | 0.848 |
| T cell | CD4+ T Helper2 | 234 | 1 | 234 | 0.533 |
| T cell | CD4+/CD25 T Reg | 193 | 0 | 193 | 0.538 |
| T cell | CD4+/CD45RA+/CD25- Naive T | 186 | 0 | 26 | 0.517 |
| T cell | CD4+/CD45RO+ Memory | 220 | 1 | 57 | 0.549 |
| T cell | CD8+ Cytotoxic T | 329 | 1 | 122 | 0.705 |
| T cell | CD8+/CD45RA+ Naive Cytotoxic | 227 | 1 | 14 | 0.606 |

| Cells | Number | Median score |
| --- | --- | --- |
| Wrong under `subpop` | 64 | 0.991 |
| Wrong under `celltype` only | 642 | 0.541 |
| Right under both | 2806 | 0.794 |

- **`subpop` errors are stable.** 57 of the 64 are CD34+ cells; 34 of them sit in the monocyte cluster and 21 in the B cell cluster. They score high, so the score ranks them as trustworthy.
- **T cells are unstable.** Four of the reference clusters are almost entirely T cells, and T cells score low. Under `subpop` they are right whichever T cell cluster they are in; under `celltype` many are wrong.
- So the score picks up the T cell subtype errors (AUROC 0.88 against cells right under both, leaving out `subpop` errors) and misses the stably misplaced CD34+ cells.
- Why those CD34+ cells group with other types was not examined. This is one dataset, and these numbers were chosen after seeing the result.

To repeat: `Rscript bin/explore_labels.R results/blood/full/evaluation/cells.csv data/blood/celltype.csv`, inside the analysis image with `bin/` on `PATH`.

## 🔒 Held-out data: what will run

Written before the settings were frozen. The 5-line and blood data had then been downloaded and checksummed but not analysed; only the blood label names and cell counts had been looked at.

**Order.** Freeze tag, then 5-line, then blood. Nothing seen on either changes the grid, the reference setting, the score, the baselines or this protocol.

**Which run defines a wrong cell.** The reference run of that same input: filter at 3 deviations, scran, 2000 genes, 20 components, resolution 1.0, seed 1. A cell is wrong if its label differs from the majority label of its reference cluster. Only cells the reference run keeps are evaluated.

**Depth.**
- 5-line: 100, 50, 25, 10, 3, 1, 0.3 and 0.1% of UMIs, one thinning each (seed 1), of the whole dataset with no cell subsetting.
- Blood: 100% only. No thinning.

**Labels.**
- 5-line: the `cell_line` column.
- Blood: the `subpop` column of `pbmc_facs$samples` (5 broad groups) decides the success rule. The finer `celltype` column (10 groups) is always reported as a secondary result, whatever either shows, and does not count. Each column is evaluated against its own wrong cells.

This choice was made after seeing the label names and cell counts of both columns, but before any expression value was looked at or anything was clustered. The earlier draft had `celltype` deciding, on the wrong assumption that it was the broader column. (The data documentation calls the broader column `facs_subpop`; in the file it is `subpop`.)

**Minimum.** AUROC is reported only if the reference run has at least 20 wrong cells and at least 20 right cells. Each input is first run at the reference setting alone to count them; the full 243 runs and 30 seed reruns follow only where the minimum is met. For blood they follow if either label column meets it, and a column below the minimum gets its counts reported without AUROC.

**If there are fewer.**
- A 5-line level: report its cell, cluster and wrong counts, and no AUROC. No new levels are added. If no level meets the minimum, that is the 5-line result.
- Blood: the success rule is reported as **not testable**. No thinning, other labels, other setting or other dataset is substituted.

**Success rule.** On blood at 100% with `subpop` labels: **met** if the score's AUROC is strictly higher than the highest AUROC among silhouette, genes detected, UMIs and element consistency; otherwise **not met**. The bootstrap interval of the difference from that best baseline is reported beside it. If met but the interval includes zero, it is reported as "met as written, but not distinguishable from" that baseline. No direction is flipped. The 5-line results do not enter the rule.

**Runs that fail.** A failed run is reported and no setting is dropped. After the tag, code may change only to load the data or to fix a crash, without changing what is computed; every such change is listed with its commit. A converter from `pbmc_facs` to the pipeline's input format still has to be written and counts as such a change.

### Changes after the freeze

| Commit | Change | Reason |
| --- | --- | --- |
| `50ad0b3` | Mitochondrial genes are matched by `MT-` symbol and by Ensembl ID together | The 5-line run crashed in filtering: its IDs are mostly symbols, with 14 `ENSG` IDs that sent every gene down the Ensembl path. |
| `01f70f1` | The thinning script can read a named object and keep all cells | Loading only: it could read only the 3-line object. The 3-line test subset it builds is identical. |
| `7151c0e` | Converter for `pbmc_facs`, and a script that evaluates the same clusters against `celltype` | Loading, plus the secondary evaluation the protocol asks for. The second script reproduces the small test's metrics exactly when given the same labels. |
| `6563c5a` | An HTML report as a last step, and the exploratory label comparison | Added after the test. Both only read results; the small test's saved values are unchanged. |
| the rename commit | Project renamed to Wrong Crowd, including the container image name | Names only; no computation changed. |

With this change the 5-line filter uses 23 `MT-` genes, including tRNA and rRNA genes. The Ensembl list used for Ensembl IDs has 13 protein-coding genes.

## 💧 Thinning levels

To make cells harder to group, the experiment on the cell-line data thins UMIs to 100, 50, 25, 10, 3, 1, 0.3 and 0.1%, and reports every level. The blood data is not thinned. The levels are run one input at a time; on the 3-line data all 243 runs have been done at 100% and 0.1% only.

3% and 1% were added before settings were frozen and before any run on the blood labels. Thinning to 10% may leave too few wrong cells to measure anything: a 300-cell subset had 0 wrong cells at 10%, 0 at 3% and 1 at 1%.

0.3% and 0.1% were added later, also before the freeze: on the full 3-line data (reference setting), every level from 100% to 1% gave 0 wrong cells. The levels were chosen by counting wrong cells only, before any score existed. Wrong cells below are for the reference setting.

| UMIs kept | Median UMIs per cell | Wrong cells |
| --- | --- | --- |
| 100% to 1% | | 0 |
| 0.3% | 330 | 9 |
| 0.1% | 110 | 155 |

A level with fewer than 20 wrong cells is too few to tune on. Cells at 0.1% are far thinner than in the original data. These runs were local, one thinning seed each.

## ✅ Test

`-profile test` runs 300 cells of the 3-line data, thinned to 1% of UMIs, and compares the result with `tests/expected/metrics.json`.
The saved values are the cell, cluster and wrong-cell counts, ARI, the score's mean, median and minimum, and the AUROC of the score and each baseline.
The test only checks that the code gives the same result. It does not show that the score works: the subset has a single wrong cell. It uses 12 runs and 3 seed reruns instead of 243 and 30.

## 🚀 Run

Needs Nextflow 25.10+ and Docker.

```bash
docker build -t ghcr.io/pratikbif26/wrong-crowd/analysis:0.1.0 containers/analysis
bin/download_data.sh                      # downloads, verifies checksums, builds the test subset
nextflow run . -profile test,docker       # small test
nextflow run . -profile docker --input data/sincell_with_class.RData --sce_object sce_sc_10x_qc

# the 0.1% level used for the results above
mkdir -p data/thinned
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w ghcr.io/pratikbif26/wrong-crowd/analysis:0.1.0 \
    Rscript bin/make_test_data.R data/sincell_with_class.RData data/thinned/cells3_0.001.rds 902 0.001
nextflow run . -profile docker --input data/thinned/cells3_0.001.rds
```

To repeat the blood test:

```bash
mkdir -p data/blood
R="docker run --rm -u $(id -u):$(id -g) -v $PWD:/w -e PATH=/w/bin:/usr/local/bin:/usr/bin:/bin"
IMAGE=ghcr.io/pratikbif26/wrong-crowd/analysis:0.1.0
$R -w /w $IMAGE Rscript bin/convert_pbmc_facs.R data/pbmc_facs.RData data/blood/pbmc.rds data/blood/celltype.csv
nextflow run . -profile docker --input data/blood/pbmc.rds --label_col subpop --outdir results/blood/full
mkdir -p results/blood/full/celltype
$R -w /w/results/blood/full/celltype $IMAGE Rscript /w/bin/evaluate_secondary.R ../evaluation/cells.csv /w/data/blood/celltype.csv
```

`--input` takes a SingleCellExperiment (rds or RData), a 10x mtx folder, a 10x h5 file, or a csv/tsv matrix (genes in rows).
Labels come from the `cell_line` column, or from `--labels file.csv` with columns `barcode,label`. Without labels, evaluation is skipped.
By default every combination of the `grid_*` values in `nextflow.config` is run (243), and `results/grid/clusters.csv` holds the cluster of each cell in each run.
`results/grid/runs.csv` holds the number of genes each run really used, which can be lower than asked.
Scores are written to `results/score/`, and AUROC to `results/evaluation/auroc.csv`.
`results/report/report.html` shows the method comparison and the 50 lowest-scoring cells. No cut-off for flagging a cell has been set.
All parameters are in `nextflow.config`.

## 🗃️ Data

| Dataset | Use | Source |
| --- | --- | --- |
| 3 and 5 lung cancer cell lines, 10x | build, then check | [sc_mixology](https://github.com/LuyiTian/sc_mixology), "Benchmarking single cell RNA-sequencing analysis pipelines using mixture control experiments", doi:10.1038/s41592-019-0425-8 |
| Sorted blood immune cells (3,774) | final test, no tuning | `pbmc_facs` in [fastglmpca](https://github.com/stephenslab/fastglmpca), from doi:10.1038/ncomms14049 |

Limit of the blood data: the cell types were purified separately and combined later, so differences between runs can mix with differences between cell types.

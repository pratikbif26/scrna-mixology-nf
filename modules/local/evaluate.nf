process EVALUATE {
    publishDir "${params.outdir}/evaluation", mode: 'copy'

    input:
    path clusters
    path labels
    path scores
    path baselines

    output:
    path 'metrics.json'
    path 'cells.csv'
    path 'auroc.csv'

    script:
    """
    evaluate.R --clusters ${clusters} --labels ${labels} --scores ${scores} --baselines ${baselines} --seed ${params.seed}
    """
}

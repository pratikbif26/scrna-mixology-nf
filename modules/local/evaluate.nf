process EVALUATE {
    publishDir "${params.outdir}/evaluation", mode: 'copy'

    input:
    path clusters
    path labels

    output:
    path 'metrics.json'
    path 'cells.csv'

    script:
    """
    evaluate.R --clusters ${clusters} --labels ${labels}
    """
}

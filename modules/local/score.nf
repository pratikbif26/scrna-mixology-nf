process SCORE {
    publishDir "${params.outdir}/score", mode: 'copy'

    input:
    path clusters

    output:
    path 'scores.csv'

    script:
    """
    score.R --clusters ${clusters}
    """
}

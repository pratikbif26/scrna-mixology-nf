process COLLECT {
    publishDir "${params.outdir}/grid", mode: 'copy'

    input:
    path clusters

    output:
    path 'clusters.csv'
    path 'runs.csv'

    script:
    """
    collect.R
    """
}

process BASELINES {
    publishDir "${params.outdir}/score", mode: 'copy'

    input:
    path 'reference.rds'
    path 'reference.csv'
    path seeds, stageAs: 'seeds/*'

    output:
    path 'baselines.csv'

    script:
    """
    baselines.R
    """
}

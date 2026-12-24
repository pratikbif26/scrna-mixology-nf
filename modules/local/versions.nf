process VERSIONS {
    publishDir "${params.outdir}/pipeline_info", mode: 'copy'
    cache false

    input:
    val commit

    output:
    path 'versions.yml'

    script:
    """
    versions.R --seed ${params.seed} --commit ${commit} --nextflow ${workflow.nextflow.version}
    """
}

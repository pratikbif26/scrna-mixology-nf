process CLUSTER {
    input:
    path 'in.rds'

    output:
    path 'clusters.csv'

    script:
    """
    cluster.R --resolution ${params.resolution} --seed ${params.seed}
    """
}

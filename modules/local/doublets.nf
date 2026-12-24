process DOUBLETS {
    input:
    path 'in.rds'

    output:
    path 'doublets.rds'

    script:
    """
    doublets.R --seed ${params.seed}
    """
}

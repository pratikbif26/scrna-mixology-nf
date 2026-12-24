process NORMALISE {
    input:
    path 'in.rds'

    output:
    path 'normalised.rds'

    script:
    """
    normalise.R --method ${params.norm} --seed ${params.seed}
    """
}

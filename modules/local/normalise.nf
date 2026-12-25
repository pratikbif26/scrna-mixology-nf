process NORMALISE {
    tag "mads ${meta.mads}, ${meta.norm}"

    input:
    tuple val(meta), path('in.rds')

    output:
    tuple val(meta), path('normalised.rds')

    script:
    """
    normalise.R --method ${meta.norm} --seed ${meta.seed ?: params.seed}
    """
}

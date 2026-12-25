process EMBED {
    tag "mads ${meta.mads}, ${meta.norm}, ${meta.hvg} genes, ${meta.pcs} PCs"

    input:
    tuple val(meta), path('in.rds')

    output:
    tuple val(meta), path('embedded.rds')

    script:
    """
    embed.R --n-hvg ${meta.hvg} --n-pcs ${meta.pcs} --seed ${meta.seed ?: params.seed}
    """
}

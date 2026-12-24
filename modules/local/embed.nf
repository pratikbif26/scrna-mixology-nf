process EMBED {
    input:
    path 'in.rds'

    output:
    path 'embedded.rds'

    script:
    """
    embed.R --n-hvg ${params.n_hvg} --n-pcs ${params.n_pcs} --seed ${params.seed}
    """
}

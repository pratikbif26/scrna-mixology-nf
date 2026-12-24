process FILTER {
    input:
    path 'in.rds'

    output:
    path 'filtered.rds'

    script:
    """
    filter.R --mads ${params.mads}
    """
}

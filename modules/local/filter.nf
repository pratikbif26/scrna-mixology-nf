process FILTER {
    tag "mads ${meta.mads}"

    input:
    tuple val(meta), path('in.rds')

    output:
    tuple val(meta), path('filtered.rds')

    script:
    """
    filter.R --mads ${meta.mads}
    """
}

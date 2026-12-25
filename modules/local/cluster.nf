process CLUSTER {
    tag "mads ${meta.mads}, ${meta.norm}, ${meta.hvg} genes, ${meta.pcs} PCs, res ${meta.resolution}"

    input:
    tuple val(meta), path('in.rds')

    output:
    tuple val(meta), path("clusters_*.csv")

    script:
    """
    cluster.R --resolution ${meta.resolution} --seed ${meta.seed ?: params.seed} --out clusters_m${meta.mads}_${meta.norm}_g${meta.hvg}_p${meta.pcs}_r${meta.resolution}${meta.seed ? "_s" + meta.seed : ""}.csv
    """
}

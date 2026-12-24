process LOAD {
    input:
    path input
    path labels

    output:
    path 'sce.rds', emit: sce
    path 'labels.csv', emit: labels, optional: true

    script:
    def extra = [
        labels ? "--labels ${labels}" : '',
        params.sce_object ? "--object ${params.sce_object}" : ''
    ].join(' ')
    """
    load.R --input ${input} --label-col ${params.label_col} ${extra}
    """
}

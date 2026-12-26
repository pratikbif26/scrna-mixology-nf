process REPORT {
    publishDir "${params.outdir}/report", mode: 'copy'

    input:
    path scores
    path clusters
    path cells
    path auroc
    path versions

    output:
    path 'report.html'

    script:
    def evaluated = cells ? "--cells ${cells} --auroc ${auroc}" : ''
    """
    report.R --scores ${scores} --clusters ${clusters} --versions ${versions} ${evaluated}
    """
}

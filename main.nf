include { LOAD      } from './modules/local/load'
include { DOUBLETS  } from './modules/local/doublets'
include { FILTER    } from './modules/local/filter'
include { NORMALISE } from './modules/local/normalise'
include { EMBED     } from './modules/local/embed'
include { CLUSTER   } from './modules/local/cluster'
include { EVALUATE  } from './modules/local/evaluate'
include { VERSIONS  } from './modules/local/versions'

workflow {
    if (!params.input) error "Give --input (see README.md)"

    LOAD(
        file(params.input, checkIfExists: true),
        params.labels ? file(params.labels, checkIfExists: true) : []
    )
    DOUBLETS(LOAD.out.sce)
    FILTER(DOUBLETS.out)
    NORMALISE(FILTER.out)
    EMBED(NORMALISE.out)
    CLUSTER(EMBED.out)
    // no labels, no evaluation
    EVALUATE(CLUSTER.out, LOAD.out.labels)

    VERSIONS(workflow.commitId ?: System.getenv('GITHUB_SHA') ?: 'local')
}

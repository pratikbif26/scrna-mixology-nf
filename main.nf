include { LOAD      } from './modules/local/load'
include { DOUBLETS  } from './modules/local/doublets'
include { FILTER    } from './modules/local/filter'
include { NORMALISE } from './modules/local/normalise'
include { EMBED     } from './modules/local/embed'
include { CLUSTER   } from './modules/local/cluster'
include { EVALUATE  } from './modules/local/evaluate'
include { COLLECT   } from './modules/local/collect'
include { VERSIONS  } from './modules/local/versions'

// a list from the config, or "a,b,c" from the command line
def values(x) { x instanceof List ? x : x.toString().tokenize(',') }

def isReference(m) {
    m.norm == params.norm &&
        ['mads', 'hvg', 'pcs', 'resolution'].every { k ->
            def ref = [mads: params.mads, hvg: params.n_hvg, pcs: params.n_pcs, resolution: params.resolution][k]
            (m[k] as BigDecimal) == (ref as BigDecimal)
        }
}

workflow {
    if (!params.input) error "Give --input (see README.md)"
    def mads = values(params.grid_mads)
    def norm = values(params.grid_norm)
    def hvg  = values(params.grid_hvg)
    def pcs  = values(params.grid_pcs)
    def res  = values(params.grid_resolution)
    def hasReference = [mads, norm, hvg, pcs, res].combinations().any { a, b, c, d, e ->
        isReference([mads: a, norm: b, hvg: c, pcs: d, resolution: e])
    }
    if (!hasReference) error "The grid_* values must include the reference setting"

    LOAD(
        file(params.input, checkIfExists: true),
        params.labels ? file(params.labels, checkIfExists: true) : []
    )
    DOUBLETS(LOAD.out.sce)
    // each stage fans out from the one before, so shared steps run once
    FILTER(channel.fromList(mads).combine(DOUBLETS.out).map { m, f -> tuple([mads: m], f) })
    NORMALISE(FILTER.out.combine(channel.fromList(norm)).map { m, f, n -> tuple(m + [norm: n], f) })
    EMBED(NORMALISE.out.combine(channel.fromList(hvg)).combine(channel.fromList(pcs))
        .map { m, f, g, p -> tuple(m + [hvg: g, pcs: p], f) })
    CLUSTER(EMBED.out.combine(channel.fromList(res)).map { m, f, r -> tuple(m + [resolution: r], f) })

    COLLECT(CLUSTER.out.map { m, f -> f }.collect())
    // no labels, no evaluation
    EVALUATE(CLUSTER.out.filter { m, f -> isReference(m) }.map { m, f -> f }, LOAD.out.labels)

    VERSIONS(workflow.commitId ?: System.getenv('GITHUB_SHA') ?: 'local')
}

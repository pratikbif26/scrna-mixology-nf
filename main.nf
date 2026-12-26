include { LOAD      } from './modules/local/load'
include { DOUBLETS  } from './modules/local/doublets'
include { FILTER    } from './modules/local/filter'
include { NORMALISE } from './modules/local/normalise'
include { EMBED     } from './modules/local/embed'
include { CLUSTER   } from './modules/local/cluster'
include { EVALUATE  } from './modules/local/evaluate'
include { COLLECT   } from './modules/local/collect'
include { SCORE     } from './modules/local/score'
include { BASELINES } from './modules/local/baselines'
include { VERSIONS  } from './modules/local/versions'
include { REPORT    } from './modules/local/report'
// the reference setting repeated with other seeds, for the ClustAssess baseline
include { NORMALISE as SEED_NORMALISE } from './modules/local/normalise'
include { EMBED     as SEED_EMBED     } from './modules/local/embed'
include { CLUSTER   as SEED_CLUSTER   } from './modules/local/cluster'

// a list from the config, or "a,b,c" from the command line
def values(x) { x instanceof List ? x : x.toString().tokenize(',') }

// compares only the settings that m has reached so far
def isReference(m) {
    def ref = [mads: params.mads, hvg: params.n_hvg, pcs: params.n_pcs, resolution: params.resolution]
    (!m.norm || m.norm == params.norm) &&
        ref.every { k, v -> m[k] == null || (m[k] as BigDecimal) == (v as BigDecimal) }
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
    SCORE(COLLECT.out[0])  // sees clusters only, never labels

    def reference = CLUSTER.out.filter { m, f -> isReference(m) }.map { m, f -> f }
    SEED_NORMALISE(FILTER.out.filter { m, f -> isReference(m) }
        .combine(channel.fromList((1..(params.n_seeds as int)).toList()))
        .map { m, f, s -> tuple(m + [norm: params.norm, seed: s], f) })
    SEED_EMBED(SEED_NORMALISE.out.map { m, f -> tuple(m + [hvg: params.n_hvg, pcs: params.n_pcs], f) })
    SEED_CLUSTER(SEED_EMBED.out.map { m, f -> tuple(m + [resolution: params.resolution], f) })
    BASELINES(
        EMBED.out.filter { m, f -> isReference(m) }.map { m, f -> f },
        reference,
        SEED_CLUSTER.out.map { m, f -> f }.collect()
    )
    // no labels, no evaluation
    EVALUATE(reference, LOAD.out.labels, SCORE.out, BASELINES.out)

    VERSIONS(workflow.commitId ?: System.getenv('GITHUB_SHA') ?: 'local')
    // the evaluation files are absent without labels
    REPORT(SCORE.out, reference, EVALUATE.out[1].ifEmpty([]), EVALUATE.out[2].ifEmpty([]), VERSIONS.out)
}

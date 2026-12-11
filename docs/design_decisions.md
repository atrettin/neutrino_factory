# Design decisions

A dated log of architectural rationale and caveats: why the framework is built
the way it is, and what was ruled out along the way. It records *decisions*;
what is true of the code today is described in the topic documents listed in
[README.md](README.md).

Entries whose subject matter later moved into a topic document are kept here as
dated pointers, so the chronology stays navigable.

**Contents**

- [Dual container pathways: Docker locally, Apptainer on the cluster (2026-07)](#dual-container-pathways-docker-locally-apptainer-on-the-cluster-2026-07)
- [Unified Apptainer runtime image on the cluster](#unified-apptainer-runtime-image-on-the-cluster)
- [Hand-written Apptainer definitions (no spython, no image transfer)](#hand-written-apptainer-definitions-no-spython-no-image-transfer)
- [Discovery-based, version-namespaced Apptainer composition](#discovery-based-version-namespaced-apptainer-composition)
- [GENIE flux: a histogram we write, divided out from the one GENIE saved (2026-07)](#genie-flux-a-histogram-we-write-divided-out-from-the-one-genie-saved-2026-07)
- [GiBUU cross-section weight (`xsec_weight`) normalization](#gibuu-cross-section-weight-xsec_weight-normalization)
- [GiBUU non-resonant background events are `dis`, and every channel is enabled (2026-07)](#gibuu-non-resonant-background-events-are-dis-and-every-channel-is-enabled-2026-07)
- [NEUT 5.7.0: a payload extracted from a published image, not built from source](#neut-570-a-payload-extracted-from-a-published-image-not-built-from-source)
- [NEUT output flattening (`nf_flatten.C`)](#neut-output-flattening-nf_flattenc)
- [NEUT cross-section weight (`xsec_weight`) normalization](#neut-cross-section-weight-xsec_weight-normalization)
- [NEUT flux: log bins of per-bin integrals, divided out on NEUT's own grid (2026-07)](#neut-flux-log-bins-of-per-bin-integrals-divided-out-on-neuts-own-grid-2026-07)
- [NEUT paths are limited to 80 characters](#neut-paths-are-limited-to-80-characters)
- [NEUT is not bit-reproducible from its seed](#neut-is-not-bit-reproducible-from-its-seed)
- [Derived kinematic variables in the common output](#derived-kinematic-variables-in-the-common-output)
- [Final-state content in the common output (2026-07-30)](#final-state-content-in-the-common-output-2026-07-30)
- [`analyze-kinematics`: weighted by default, with the weight efficiency in view](#analyze-kinematics-weighted-by-default-with-the-weight-efficiency-in-view)
- [Merging chunks averages cross-section weights, it does not sum them](#merging-chunks-averages-cross-section-weights-it-does-not-sum-them)
- [Weak current: enforced natively, recorded per event as `is_cc`](#weak-current-enforced-natively-recorded-per-event-as-is_cc)
- [Plots decide CC vs. NC from the data, not from `physics.current`](#plots-decide-cc-vs-nc-from-the-data-not-from-physicscurrent)
- [The probe flavour is one table, validated at config time (2026-07)](#the-probe-flavour-is-one-table-validated-at-config-time-2026-07)
- [GENIE: a probe with no staged spline is an error, not a zero weight (2026-07)](#genie-a-probe-with-no-staged-spline-is-an-error-not-a-zero-weight-2026-07)
- [A job label is a pure function of its own job](#a-job-label-is-a-pure-function-of-its-own-job)
- [Seeds are hashed, not laid out arithmetically](#seeds-are-hashed-not-laid-out-arithmetically)
- [GiBUU runs without FSI transport, because the output is inclusive (2026-08)](#gibuu-runs-without-fsi-transport-because-the-output-is-inclusive-2026-08)
- [Plots are grouped by the configuration, not by the events](#plots-are-grouped-by-the-configuration-not-by-the-events)
- [Two W columns, and negative W² blanked rather than clamped (2026-08-05)](#two-w-columns-and-negative-w²-blanked-rather-than-clamped-2026-08-05)
- [`resonant_primary` as a column, rather than relabelling NuWro's `res` (2026-08-05)](#resonant_primary-as-a-column-rather-than-relabelling-nuwros-res-2026-08-05)
- [Per-chunk sidecars record run progress and timing (2026-09)](#per-chunk-sidecars-record-run-progress-and-timing-2026-09)
- [NuWro's `w_true_gev` is taken from the outgoing hadrons (2026-09)](#nuwros-w_true_gev-is-taken-from-the-outgoing-hadrons-2026-09)
- [FSI is on in every generator, set by the framework or the GENIE tune (2026-10)](#fsi-is-on-in-every-generator-set-by-the-framework-or-the-genie-tune-2026-10)
- [Reweight universes for NuWro (2026-10)](#reweight-universes-for-nuwro-2026-10)
- [Reweight universes for GENIE, and switch variations (2026-10)](#reweight-universes-for-genie-and-switch-variations-2026-10)
- [GENIE dials checked against the tune at validation (2026-10)](#genie-dials-checked-against-the-tune-at-validation-2026-10)
- [GENIE dials for z-expansion tunes and every probe (2026-10)](#genie-dials-for-z-expansion-tunes-and-every-probe-2026-10)
- [Correlated universe parameters, and Meyer et al. for the z-expansion (2026-10)](#correlated-universe-parameters-and-meyer-et-al-for-the-z-expansion-2026-10)
- [Label columns: `interaction` as an HDF5 enum, the rest as metadata (2026-10)](#label-columns-interaction-as-an-hdf5-enum-the-rest-as-metadata-2026-10)
- [Failure diagnosis from files, and retries chosen by failure mode (2026-10)](#failure-diagnosis-from-files-and-retries-chosen-by-failure-mode-2026-10)
- [GiBUU QE oversampling, as passes in a `gibuu:` job section (2026-10)](#gibuu-qe-oversampling-as-passes-in-a-gibuu-job-section-2026-10)
- [Disk footprint: compressed narrow columns, NaN placeholders, raw pruning, streaming merge (2026-10)](#disk-footprint-compressed-narrow-columns-nan-placeholders-raw-pruning-streaming-merge-2026-10)
- [Old generator versions: NEUT 5.4.2 from source, GENIE 2.12.8 without MEC (2026-10)](#old-generator-versions-neut-542-from-source-genie-2128-without-mec-2026-10)
- [NuWro QE model as config versions `sf` and `lfg`; legacy config versions (2026-11)](#nuwro-qe-model-as-config-versions-sf-and-lfg-legacy-config-versions-2026-11)
- [Pruning removes every raw file but `translated_config.json` (2026-11)](#pruning-removes-every-raw-file-but-translated_configjson-2026-11)
- [NEUT 6 stays the `neut` generator, not a new one (2026-11)](#neut-6-stays-the-neut-generator-not-a-new-one-2026-11)
- [NEUT 6 config versions are named after T2K model sets (2026-11)](#neut-6-config-versions-are-named-after-t2k-model-sets-2026-11)

## Dual container pathways: Docker locally, Apptainer on the cluster (2026-07)

**Decision.** Generators (and, on the cluster, the CLI itself) run in
containers under one of two runtimes selected by `NF_CONTAINER_RUNTIME`:
Docker for local development, Apptainer for the MPCDF/ODSL cluster. Earlier
docs claimed Docker was the long-term HPC strategy; that was wrong — the
cluster forbids Docker (root escalation) and supports only Apptainer.

**Why env-driven runtime selection (not YAML).** The same run config must work
unchanged on the laptop and the cluster; only the machine differs. Runtime and
image location are machine facts, so they live in the environment
(`NF_CONTAINER_RUNTIME`, `NF_IMAGE_ROOT`), persisted per checkout in the
repo-root `.env` written by `neutrino-factory setup`. Precedence: real env >
`.env` > defaults.

## Unified Apptainer runtime image on the cluster

**Decision.** On the cluster, Python still never launches containers from
inside Python. However, Slurm now enters one unified runtime image
(`nf-base.sif`) for every task, and that image provides both the framework
Python runtime and generator entry wrappers.

**Why.**
- Apptainer-in-Apptainer does not work on this cluster (user-tested), so the
  local Docker pattern (Python wraps the generator in a container command)
  still cannot transfer.
- MPCDF removed the module system; the host Python is 3.9. Any modern Python
  must itself come from a container.
- MPCDF auto-mounts `/u`, `/ptmp`, `/cvmfs` inside containers, so host paths
  resolve unchanged inside. (`/scratch` turned out not to be mounted inside
  containers, so the project dropped its scratch-root concept entirely —
  everything lives on `/ptmp`.)

**Consequences.**
- The native-binary-first ordering in every adapter's `build_run_command`
  remains load-bearing on the cluster.
- The unified `nf-base.sif` carries one Python runtime plus framework
  dependencies; the project code is still provided from the repo checkout via
  `PYTHONPATH`, so code changes need no image rebuild.
- `sbatch` is invisible inside containers, so `submit` prints the `sbatch`
  command for the user to run in a host shell instead of failing.

## Hand-written Apptainer definitions (no spython, no image transfer)

**Decision.** Each `setup/apptainer/<gen>.def` is written by hand, mirroring
its `setup/Dockerfile.<gen>` (multi-stage structure preserved via `Stage:` +
`%files from`), and SIFs are built natively on odslserv01/02. No
Docker-tarball transfer, no registry.

**Why.** Automated Dockerfile→def translation (spython) is unreliable for
multi-stage Dockerfiles and would add a dependency for a one-shot command;
native cluster builds avoid multi-GB image transfers and produce genuinely
native x86_64 binaries (native builds also helped rule emulation out as the
cause of the GENIE MEC crash, later traced to ROOT being built without
Minuit2). The cost is deliberate duplication: **the Dockerfile and the def are
parallel implementations of one build and are only correct while they agree**
(each def's header names its source).

**Divergences allowed between the pairs**: defs drop `--platform` pinning, add
the Python runtime deps, and (NuWro) relocate the ROOTEGPythia6 build dir out
of `/tmp`, because Apptainer bind-mounts the host `/tmp` over the image's at
runtime and would shadow the baked-in dictionary path.

## Discovery-based, version-namespaced Apptainer composition

**Decision.** `nf-base.sif` is composed by *auto-discovering* every built
per-generator payload SIF from the catalog, not from a fixed generator list.
Each payload stages a **self-contained, version-namespaced** tree under
`/opt/nf/generators/<gen>/<code_version>/` and ships its own `bin/<binary>`
wrapper plus an `nf-payload.json` descriptor. `build_apptainer_images.sh`
generates the composed def (one `localimage` stage + one generic `%files` copy
per payload) and `nf-base.def` is a generator-agnostic tail that installs a
single `nf-run <gen> <code_version> <binary>` dispatcher and descriptor-driven
default-version symlinks. Under the apptainer runtime each adapter's
`build_run_command` rewrites the native command to the explicit `nf-run` form
via `containers.apptainer_dispatch`.

**Why.**
- Extensibility was the requirement: adding a generator or a new version of an
  existing one must not touch `nf-base.def` or the build script's generator
  logic. Discovery + generated stages achieve that; the only inputs are a
  `<gen>.def` and a `CODE_VERSIONS` entry (plus the adapter's
  `build_arg_name` when the build takes a version argument).
- **Multiple versions of one generator must coexist** in the same image.
  Version-namespaced payload paths + explicit `nf-run` version dispatch make
  that possible; distinct image tags (`<name>:<code_version>`) already yield
  distinct SIF filenames.
- Per-generator env/launch knowledge was duplicated in up to five places, with
  the *richest* form (NuWro's `-i/-o` absolutize + `cd`, GiBUU's binary `find`)
  living wrongly inside `nf-base.def`. Moving it into each payload's shipped
  wrapper makes the payload the single source of truth.

**Consequences / trade-offs.**
- The adapters' native-binary-first probe (`shutil.which`) is preserved by
  keeping bare default-version symlinks; the executed command still names the
  version explicitly. Detection logic is unchanged, and its branch order is
  load-bearing: Apptainer cannot nest, so a task already inside the image must
  take the native branch.
- Payloads bundle their own ROOT, so `nf-base.sif` grows roughly linearly with
  the number of composed versions (accepted: recompose is fast, disk on
  `/ptmp`). GiBUU's ROOT (from the `rootproject/root` base) is folded into its
  payload; NuWro keeps relying on `libpcre3` from `nf-base.def`'s fixed runtime
  baseline rather than bundling it, to avoid perturbing the ROOT-linked
  generators that also need it.
- Wrappers are **self-locating** (`readlink -f "$0"`), so their text is
  version-independent and `{{ }}` templating is confined to `%files`/
  `%environment`/`%test` (never inside a quoted `%post` heredoc).
- Code versions must be filesystem-safe: `nf-run` and payload staging apply the
  same `[^A-Za-z0-9._-]→_` transform, so the dispatch arg and the on-disk
  directory never diverge.
- Moving wrappers out of `nf-base.def` touches no Dockerfile; the
  `/opt/nf/generators/<cv>` staging is Apptainer-composition-only and has no
  Docker counterpart, so the def/Dockerfile pairing does not apply to it.

## GENIE flux: a histogram we write, divided out from the one GENIE saved (2026-07)

2026-07 — moved to [generators/genie.md](generators/genie.md#the-flux-histogram-is-written-by-hand-2026-07).

## GiBUU cross-section weight (`xsec_weight`) normalization

2026-07 — moved to [generators/gibuu.md](generators/gibuu.md#cross-section-weight).

## GiBUU non-resonant background events are `dis`, and every channel is enabled (2026-07)

2026-07 — moved to [generators/gibuu.md](generators/gibuu.md#the-non-resonant-background-is-counted-as-dis-2026-07)
(the `dis` label) and [generators/gibuu.md](generators/gibuu.md#configuring-a-job)
(the enabled channels).

## NEUT 5.7.0: a payload extracted from a published image, not built from source

2026-07 — moved to [generators/neut.md](generators/neut.md#a-payload-extracted-from-a-published-image).

## NEUT output flattening (`nf_flatten.C`)

2026-07 — moved to [generators/neut.md](generators/neut.md#flattening-nf_flattenc).

## NEUT cross-section weight (`xsec_weight`) normalization

2026-07 — moved to [generators/neut.md](generators/neut.md#cross-section-weight).

## NEUT flux: log bins of per-bin integrals, divided out on NEUT's own grid (2026-07)

2026-07 — moved to [generators/neut.md](generators/neut.md#log-spaced-per-bin-integrals-2026-07).

## NEUT paths are limited to 80 characters

2026-07 — moved to [generators/neut.md](generators/neut.md#paths-must-be-bare-filenames).

## NEUT is not bit-reproducible from its seed

2026-07 — moved to [generators/neut.md](generators/neut.md#seed-reproducibility).

## Derived kinematic variables in the common output

2026-07 — moved to [physics.md](physics.md#derived-kinematic-variables).

## Final-state content in the common output (2026-07-30)

2026-10 — moved to [physics.md](physics.md#final-state-content).

## `analyze-kinematics`: weighted by default, with the weight efficiency in view

2026-07 — moved to [physics.md](physics.md#weighted-statistics-and-weight-efficiency).

## Merging chunks averages cross-section weights, it does not sum them

2026-07 — moved to [physics.md](physics.md#merging-chunks-averages-it-does-not-sum).

## Weak current: enforced natively, recorded per event as `is_cc`

2026-07 — moved to [physics.md](physics.md#weak-current).

## Plots decide CC vs. NC from the data, not from `physics.current`

`plot-output` splits the cross-section figure into a CC and an NC panel when a
dataset is *inclusive*, and it decides that from the `is_cc` column of the file
it is plotting — a panel is drawn for a current only if the file actually holds
events of that current — rather than from the run configuration's
`physics.current`.

Two reasons. First, `--input` mode is handed a bare HDF5 file with no config in
sight, and the file is the authority on its own contents in any case; keying off
the data means the single-file and `--config` paths cannot disagree. Second, a
configured-inclusive run that produced no NC events (a small run, or a generator
whose NC channels were all masked out) would otherwise get an empty NC panel
that looks like a physics result of zero. One panel labelled CC is the honest
rendering of a file that contains only CC events.

The consequence to be aware of: the panel layout of a figure describes the
sample, not the request. An inclusive run whose NC events are simply missing
produces a one-panel figure, which is a signal worth investigating rather than a
plotting artefact — `check-status` and `analyze-kinematics` are the tools for
confirming the run itself is complete.

## The probe flavour is one table, validated at config time (2026-07)

2026-07 — moved to [physics.md](physics.md#probes-and-targets). Kept here: the
antineutrino sign comes from the PDG code because `translators/gibuu.py` used to
negate `process_ID` when the flavour string ended in `bar`, and a name-based test
silently produces a *neutrino* run for any probe spelled differently. Validating
the name at config time means a typo fails at `validate-config` rather than as a
`KeyError` inside a translator once Slurm tasks are already running.

## GENIE: a probe with no staged spline is an error, not a zero weight (2026-07)

2026-07 — moved to [generators/genie.md](generators/genie.md#a-probe-with-no-spline-is-an-error-2026-07).

## A job label is a pure function of its own job

Output paths are keyed by the job label
(`<generator>_<versions>_<particle>_<nucleus>_<current>`, or an explicit
`name:`). Labels are never disambiguated against the other jobs in a
configuration — two jobs that produce the same label are a hard error instead.

The alternative, appending a suffix on collision, would make a label depend on
the rest of the file: adding an unrelated job could silently rename another job's
HDF5 outputs, invalidating anything downstream that referenced them by name.
These files are provenance records for physics samples, so path stability under
edits to the configuration matters more than the convenience of never having to
name a job. The error message says which two entries collided and that an
explicit `name:` resolves it.

## Seeds are hashed, not laid out arithmetically

A task's seed is `blake2b(run.seed | job label | chunk id) % 2_000_000_000 + 1`
rather than the previous `run.seed + generator_index * 1000 + chunk_id`.

Two properties motivated the change. First, the offset scheme collided outright
at 1000 or more chunks per job, which per-job chunking makes reachable. Second,
and more importantly, it made every seed depend on a job's *position* in the
configuration, so inserting a job re-seeded every job after it — re-running a
campaign with one generator added would have silently regenerated different
events for all the others. Hashing the job's own identity makes a seed
reproducible from `run.seed` alone and independent of its neighbours.

The modulus keeps a seed (plus GiBUU's `PASS_SEED_OFFSET` of 1e6 for the NC pass
of an inclusive run) inside the signed 32-bit range Fortran generators require;
GiBUU's QE-oversampling passes add further multiples of the offset, and
`MAX_QES_OVERSAMPLING` in `translators/gibuu.py` caps the pass count so the sum
stays in range.
`build_task_manifest` asserts all seeds in a manifest are distinct: a hash
collision is astronomically unlikely and silently catastrophic, since two tasks
would generate identical events and inflate the sample's statistics.

## GiBUU runs without FSI transport, because the output is inclusive (2026-08)

2026-10 — superseded: the final-state columns are hadronic observables, the
condition this entry named for reversing it. See the FSI entry below and
[generators/gibuu.md](generators/gibuu.md#fsi-transport).

## Plots are grouped by the configuration, not by the events

`make_config_plots` groups merged outputs into comparison figures by the
`(flux.particle, target.nucleus)` of the **job**, not by the `probe`/`target`
columns of the events in each file.

Three reasons. The event columns are reduced to a single label per file, which
degenerates to `"mixed"` when a file disagrees with itself — a grouping key must
not be data-dependent that way. The set of figures a run produces should be
derivable from the configuration alone, without opening any HDF5. And if a
generator ever writes an unexpected target string, the figure should still be
filed under the initial state that was actually requested, with the discrepancy
visible in the per-dataset title (which does come from the events) rather than
silently splitting one comparison into two.

Cross sections on different nuclei, or for different flavours, are not
comparable quantities, so generators are only ever drawn on shared axes within
one such group.

## Two W columns, and negative W² blanked rather than clamped (2026-08-05)

**Decision.** The hadronic invariant mass enters the common output as *two*
columns, `w_gev` (lepton-only, fixed nucleon mass at rest) and `w_true_gev`
(against the per-event struck initial-state system), and both are blanked rather
than clamped when W² comes out negative. The definitions, the per-generator
sources of the struck system, and the blanking rules live in
[physics.md](physics.md#the-two-hadronic-mass-columns); only the rationale is
here.

**Why W at all.** The `interaction` label cannot be aligned across generators in
the shallow-inelastic region: NEUT's single-pion modes lump the resonant and
non-resonant pieces together, and no relabelling separates them. W is the axis
the generators' own thresholds are expressed in, and unlike a channel flag it is
computable by one formula from four-vectors all four generators supply.

**Why two columns rather than one.** They answer different questions and neither
subsumes the other. `w_gev` is comparable *between* generators — one formula, no
dependence on how a generator treats binding or off-shellness — but it cannot
reproduce a generator's internal cut, because that cut is on the true mass.
`w_true_gev` reproduces the cut but inherits each generator's own treatment, so
a disagreement between two generators' `w_true_gev` distributions is ambiguous
between physics and bookkeeping. Carrying one would have meant choosing which of
the two uses to give up; carrying both also makes their difference a measurable
quantity, which is the size of the Fermi-motion smearing.

**Why blank, not clamp.** The neighbouring Q² clamp is not a precedent: it
removes floating-point noise near forward scattering, where the true value is
zero. Negative W² is a genuine kinematic corner, and clamping it would produce a
spike at exactly W = 0 that no downstream histogram could distinguish from
measured values — the placeholder-mistaken-for-physics failure the project
avoids elsewhere. Raising was rejected as disproportionate: a handful of
threshold-corner events is not a broken normalizer, and an exception would
discard the whole chunk. Blank-and-count routes them into the blank counter
`analyze-kinematics` already reports.

**What was ruled out.** Reading GENIE's native `W` branch instead of deriving:
it is not a true W (it is the lepton-only formula with GENIE's own nucleon mass),
no other generator has an equivalent, and it would break the "one formula for
every generator" promise. Emitting NEUT's two 2p2h nucleons as separate branches
rather than summing them: it doubles a schema only one generator can populate,
and nothing in the rectangular common format could consume it.

## `resonant_primary` as a column, rather than relabelling NuWro's `res` (2026-08-05)

**Decision.** The resonant/non-resonant character of the primary hadronic system
is recorded in its own column, `resonant_primary`, and `interaction` is left
exactly as each generator assigned it. The column's per-generator sources and
measured effect are in
[physics.md](physics.md#the-resonant_primary-column).

**The problem.** NuWro's RES channel blends non-resonant background into itself
over 1.6–1.9 GeV, so 38.6% of its `res` cross section is what GENIE would have
produced from its DIS generator and labelled `dis`. Since the taxonomy is pinned
to GENIE, those events are arguably mislabelled, and NuWro is visibly the
outlier: `res` 46.5% of the total cross section against 26–37% for the others.

**Why not relabel them.** Rebucketing on `flag.res_delta` does fix the outlier
(NuWro moves to 28.5% / 41.1%, inside the range the others span), and it was
considered. Two things ruled it out. It would make `interaction` mean "the
channel the generator assigned, except for NuWro, where it means the mechanism" —
destroying the one property the column exists to guarantee. And it is impossible
for NEUT, whose single-pion modes lump the mechanisms with no flag to separate
them, so the fix would cover three generators out of four and convert a visible
inconsistency into a hidden partial one.

**Why an integer with an unknown state, not a boolean.** "This generator does not
expose the distinction" (NEUT, every event) and "not applicable to this channel"
(quasi-elastic, coherent, 2p2h) are real states. A boolean would have to encode
them as `false`, which reads as "non-resonant" — a placeholder mistakable for a
measurement, which the project avoids.

**Why NuWro's `res_kind` is checked rather than assumed.** `flag.res_delta` only
marks every resonant final state under the hybrid model (`res_kind = 2`, the
default). Under `resevent2.cc` the below-PYTHIA-threshold branch leaves it false,
which would label the entire Δ peak non-resonant — a silent, total inversion. The
normalizer raises instead of filling the column from a run it cannot interpret.

## Per-chunk sidecars record run progress and timing (2026-09)

**The problem.** A chunk's only observable state used to be its HDF5 file: absent
meant not-done, present meant done. That cannot tell whether a task has *started*
but not finished (so a long-running job looks identical to one that crashed
before writing anything), and a finished file carries no wall-clock cost.

**The decision.** Each chunk writes a small JSON sidecar (`<chunk>.sidecar.json`)
beside its normalized HDF5, through `local.run_task` — the single funnel every
executor (local and Slurm) passes through. At task start it records the start
time and the task's identity; at finish it is updated with the stop time,
wall-clock duration and whether the normalized output validated. `check-status`
rolls these up into a per-job table: started/finished/valid chunk counts, first
start, last finish, and average/maximum chunk run time.

**Why a sidecar rather than inferring from the HDF5.** Existence is a latching
boolean: it can confirm a finish but never an in-flight start, and it is
ambiguous between "still running" and "crashed". The sidecar is written before
the generator runs, so a start is recorded independently of any output, and a
task that raises still records `status="failed"` / `valid=False` instead of
silently leaving nothing to inspect.

**Why JSON beside the output, not in the HDF5.** The sidecar must be writable and
readable independently of the generator and of HDF5 validity — a corrupt or
missing output must not destroy the timing record that explains it. JSON also
keeps `check-status` able to read progress without opening HDF5 at all. Writes
are atomic (write-to-temp then rename) so a reader never sees a half-written
sidecar.

## NuWro's `w_true_gev` is taken from the outgoing hadrons (2026-09)

**The problem.** NuWro's `w_true_gev` was computed like every other generator's,
`(p_ν + p_N − p_l)²` with `p_N` from the stored initial nucleon (`e/in`). It did
not reproduce the W that NuWro cut on: 2.8% of `res` fell above `res_dis_cut`.
NuWro solves its RES/DIS vertex against a copy of that nucleon with a binding
energy taken off its energy. It stores the unbound nucleon, not the copy. The
three-momentum balances exactly, so the whole difference is that binding energy
(median 33 MeV).

**The decision.** For NuWro, `p_N` is inferred as the nucleon that balances the
pre-FSI outgoing hadrons, `Σ e/out[1:] − p_ν + p_l`, so `w_true_gev` is the
hadrons' invariant mass. That is NuWro's own `event::W()`, and it reproduces
`res_dis_cut` exactly. For `qel`, only `e/out[1]` is used, because the spectral
function also emits a spectator SRC partner at `e/out[2]`. Coherent events stay
blank.

**What was ruled out.** Taking W from a generator-supplied number: there is none
to take (`event::W()` is not stored), and the four-vector sum is ours anyway.
Subtracting the binding energy ourselves: it depends on the local Fermi momentum
at the vertex, which would mean reimplementing NuWro's density profile. Details
and measurements are in
[generators/nuwro.md](generators/nuwro.md#w_true_gev-is-nuwros-own-w).

## FSI is on in every generator, set by the framework or the GENIE tune (2026-10)

**Decision.** The final-state columns (multiplicities, hadronic energy; see
[physics.md](physics.md#final-state-content)) are read from post-FSI particle
lists, so every generator runs its intranuclear cascade. GiBUU's jobcard moved
from `numTimeSteps = 0` to 150 × 0.2 fm, the only change of behaviour. NuWro
(`FSI_on = 1`) and NEUT (`NEUT-NEFF 0`, `NUCRES-RESCAT 1`) already defaulted to
FSI on; the framework now pins those values, as it already pins NuWro's `dyn_*`
switches, so the columns do not depend on a generator's built-in defaults.
GENIE is the exception: hadron transport is part of the tune
(`HadronTransp-Enable` / `HadronTransp-Model` in each tune's
`ModelConfiguration.xml`), so the framework leaves it to the tune.

**GiBUU's bound nucleons are dropped in the normalizer, not in GiBUU.** Its
end-of-transport list includes nucleons still in the potential, a quarter of
them bound on Ar40. GiBUU can cut these itself (`applyCuts = 2` in
`&neutrinoAnalysis`), but only for its `FinalEvents.dat` text output, not for the
RootTuple the framework reads. `_leave_nucleus` therefore applies GiBUU's own
`IsBound` criterion, `E < m_N`, to the RootTuple and puts the rest on shell; see
[physics.md](physics.md#the-particle-list-is-post-fsi-and-fsi-is-on-in-every-generator).

**What it costs.** GiBUU's wall clock grew about 4× with transport on Ar40 (65.6 s
against 15.9 s); the figures in [performance.md](performance.md) predate it. The inclusive cross section does not
change — `weight` is fixed at the vertex and inherited through transport, and
a same-seed C12 run gave bit-identical weights both ways.

## Reweight universes for NuWro (2026-10)

**The problem.** We want cross-section uncertainties and bin-to-bin correlations
(including between jobs) without regenerating MC, by reweighting each event under
many parameter throws.

**The decisions.**

- **Explicit, shared seed; one stream per parameter.** Seeding from the job label
  would give each job its own universe *k* and destroy cross-job correlations.
  Per-parameter streams keep existing throws stable when a parameter is added or
  `count` is raised.
- **Central from generation, not config.** Writing a configurable central into
  `params.txt` would make the central MC drift from its `config_version` while
  keeping the same version identity. That identity is what the merge checks, so
  such chunks would merge silently. The block therefore gives only sigma.
- **Optional log-space sampling per parameter**, so that a covariance can be
  formed in log space (Peelle's Pertinent Puzzle).
- **`nf_reweight` instead of `reweight_to`.** The latter spends ~12.5 s of fixed
  setup per universe, ~21 min per chunk at 100 universes. The single-pass driver
  over the same engines takes 2.3 s and gives identical weights.
- **2D float32 `universe_weights` dataset** rather than N scalar columns: one
  optional key for writer, reader, merger and validator. float32 is ample for
  ratios.
- **No weighted generation.** NuWro's `save_test_events = 2` was considered as a
  way to cover phase space better. The parameters that can be reweighted leave
  the region where σ is non-zero unchanged, so ratio weights on
  rejection-sampled events are already unbiased. The weighted mode drops
  zero-weight events anyway, and its normalization is a running estimate
  (upstream issue 7 in [generators/nuwro.md](generators/nuwro.md)). It would buy
  tail statistics at the cost of effective sample size.

**What was ruled out.** RES parameters (`pion_axial_mass`, `pion_C5A`): broken in
the hybrid model (all RES weights NaN), and the hybrid model's generation does
not depend on them either. Correlated priors are deferred. Details and measurements are in
[generators/nuwro.md](generators/nuwro.md#reweight-universes).

## Reweight universes for GENIE, and switch variations (2026-10)

**The problem.** NuWro's own reweighting turned out narrow: only the QE axial
form factor works, plus channel norms applied in Python (see the entry above).
GENIE Reweight covers more of the model, so it was added as a second backend
with the same output contract.

**The decisions.**

- **One generic sampler, per-generator tables.** `universes.py` draws the
  throws, writes the binary's input and reads its output for both generators.
  What is generator-specific is only the allowlist and the binary. The config
  key mirrors NuWro's (`genie.universes`, same schema), so no existing config
  changed.
- **GENIE dials are fractional scales with central 1, and GENIE's own 1σ table
  is overridden to 1.** The dial then equals the fractional change exactly,
  and the config's `sigma` is the only prior. This also gives `log: true` the
  same meaning as for NuWro's norms. GENIE's table, with its asymmetric
  NormCCQE entry, never enters, so the metadata fully describes the prior.
- **Switch-type knobs are variations, not universes.** Interpolations between
  two models on [0, 1] (RPA on/off, MEC decay angle, …) have no Gaussian prior.
  Each gets one deterministic column in a separate `variation_weights` dataset,
  so a covariance built from `universe_weights` can never mix them in.
- **Own driver (`nf_genie_reweight`), not the shipped apps.** `grwght1p` scans
  one dial; `grwghtnp` covers a subset of engines and miswires `NormCCRES`.
  The driver adopts only the engines the dials need, because the hA2018 FSI
  engine exits on any other tune. It fails loudly on a dial the tune's model
  does not handle.
- **The nominal dσ is recomputed, not read from the event.** For
  G18_10a_02_11a's RES and COH models the stored dσ differs from the model's
  own by event-dependent factors up to ~38×, which turned every weight into
  noise (upstream issue 1 in [generators/genie.md](generators/genie.md)).
- **The allowlist is what passed a per-dial check on a real sample.** Each dial
  was checked for nominal weight exactly 1, finite weights, the right channel,
  and a plausible sign and size; MaCCQE also passed closure against a directly
  generated sample. The rest fail validation until checked.

**What was ruled out.** `FormZone` and the AGKY dials, which are not
σ-preserving and log FATAL errors or give single weights up to 5. NC and
antineutrino variants and the z-expansion dials for AR23_20i were not ruled out,
only unchecked; they were added in the second round (2026-10, below). Under a tune without
hA2018 FSI the FSI dials cannot work at all, and validation refuses them (see
the 2026-10 section on checking dials against the tune). Details and measurements are in
[generators/genie.md](generators/genie.md#reweight-universes).

## GENIE dials checked against the tune at validation (2026-10)

**The problem.** Which GENIE Reweight dials work depends on the tune's models.
`nf_genie_reweight` caught a mismatch only after `gevgen` had finished, and some
mismatches, such as `RPA_CCQE` under a model without RPA, gave weights of 1
without any error.

**The decision.** `validate-config` checks each dial against the models of the
job's comprehensive model configuration (CMC). The models come from a
checked-in snapshot of every CMC's `ModelConfiguration.xml`
(`GENIE_TUNE_MODELS`), not from the payload at validation time. The CLI also
runs where no GENIE payload is present (the Docker dev setup, where generators
live in images), and a check that silently disappears there would let the same
config pass in one place and fail in another. A test compares the snapshot with
the payload wherever the payload is present. A dial that cannot work under the
tune is an error. A dial whose engine model only differs from the one it was
checked under (G18_10a) is a warning, logged once per dial and CMC. A large
matrix such as `keystone_prod_v2.yml` would otherwise repeat it for every job.
Rules and lists are in
[generators/genie.md](generators/genie.md#which-dials-a-tune-allows).

## GENIE dials for z-expansion tunes and every probe (2026-10)

**The problem.** Under AR23_20i (and every other z-expansion tune) no CCQE dial
was accepted, so a universe set varied no CCQE parameter at all. The four
accepted non-resonant background dials act only on neutrino CC events
(`GReWeightNonResonanceBkg` picks the dial per event via `GSyst::RBkg`), so
antineutrino jobs and NC events had no non-resonant background variation, and
nothing said so.

**The decision.** Accept `ZNormCCQE`, `ZExpA1CCQE`–`ZExpA4CCQE`, `CoulombCCQE`
and the remaining 12 `NonRESBG*` dials, each read off the R-1_04_02 engine
sources: the CCQE engine picks its z-expansion mode by itself under a
z-expansion form factor, and `CoulombCCQE` acts only through the Nieves model's
`CoulombScale`, so both get a tune rule. The z-expansion dials cannot act under
G18_10a, so the CMC a dial was checked under is now per dial
(`GENIE_DIAL_VALIDATED_CMC`, AR23_20i for them). A dial that cannot act on a
job's probe or current is a warning, not an error: refusing it would force one
parameter list per flavor, while a shared block keeps universe *k* the same
throws in every job, which is what makes cross-flavor correlations estimable.
All 18 passed the per-dial checks of `scripts/check_genie_dials.py` on four
20k-event samples (2026-10-26); a dial that fails a later check moves to the
rejected list. `configs/schema/genie_dials.yaml` lists every accepted dial at
GENIE's default 1σ, so a config can be assembled by copying rather than from
the documentation's tables; a test keeps it equal to the allowlist and, where
`GSystUncertaintyTable.xml` is present, to GENIE's values.

## Correlated universe parameters, and Meyer et al. for the z-expansion (2026-10)

**The problem.** The 1000-universe pilot of
`configs/high_stats_genie_universes.yml` threw `ZExpA1CCQE`–`ZExpA4CCQE`
independently in log mode with GENIE's table sigmas. Under the 1/Q⁴ sum rules,
F_A at high Q² is a near-cancellation between the z-expansion coefficients, so
independent throws inflated it by orders of magnitude: single CCQE weights
reached ~2500 and single universes 10× nominal in a 0.5–5 GeV bin. The
coefficients come from one fit (Meyer et al. 2016) with strongly correlated
errors, and the universes had no way to express that.

**The decision.** A `universes` block takes optional `correlations`: groups of
its parameters, each with a correlation matrix, applied as `z ← L z` with `L`
the Cholesky factor. It is generic, not GENIE-specific, and acts on the
standard-normal throws, so each parameter's `sigma` and `log` keep their
meaning. The matrix is between the parameters *as thrown*: for GENIE, between
the scale dials. The alternative, the paper's matrix as printed with the code
flipping signs by the tune's coefficients, would put per-tune knowledge of
GENIE's central values into the generic sampling code. The sign conversion
lives in `configs/schema/genie_dials.yaml` instead, and a test recomputes it
from the paper's Eq. 36 and 38. The four coefficients take Meyer et al.'s
sigmas, not GENIE's table: the table does not match the fit, and only the fit's
sigmas belong with its correlations. They are thrown linearly, because a
coefficient may legitimately change sign. A z-expansion block without the group
only warns, so that a single-dial study stays possible. Details and numbers are
in [generators/genie.md](generators/genie.md#z-expansion-dials).

## Label columns: `interaction` as an HDF5 enum, the rest as metadata (2026-10)

**The problem.** The four label columns (`interaction`, `probe`, `target`,
`generator`) were variable-length UTF-8 strings. Loading a 1M-event merged
file into pandas took 2.5 s, against 45 ms for all 17 numeric columns. Each
string column cost ~400 ms just to read, because h5py builds one Python object
per element. How it was decoded afterwards mattered much less. The strings were
also half the file: 282 MB, versus 126 MB with integer codes.

**The decision.** `interaction` is an HDF5 enum with base type `int8` and fixed
codes (`common_output.INTERACTION_CODES`). The label of each code is stored in
the dataset's type, so the file needs no outside convention to be read.
`probe`, `target` and `generator` are constant within a file, since one file is
one job, so they are written once as `metadata` attributes. `read_events` and
the merger still hand them out per event. Loading the same file now takes
~40 ms. The writer rejects interaction labels outside the enum and files that
mix initial states, so merging unlike jobs now fails instead of producing a
mixed file. Stub mode labels its events `other` instead of the physics mode.
Files in the old layout are still readable, and merging them again converts
them.

**Ruled out.** Converting to categories at load time, with the format
unchanged: only 1.25× faster, because the read itself is the cost.
Fixed-length byte strings: 4.5× faster, still ~13× slower than the enum. Bare
integer codes with a category list in an attribute: as fast as the enum, but
the mapping becomes a convention the HDF5 type does not record.

## Failure diagnosis from files, and retries chosen by failure mode (2026-10)

**The problem.** The `keystone_prod_v3_pilot` run had 90 failed tasks of five
kinds: node failures, seed-dependent NEUT and NuWro crashes, NuWro hangs, and
GiBUU on H1 never finishing. `check-status` reported them only as missing
chunks, hidden under 215 lines about merged files that had not been made yet.
Telling the kinds apart took hand-written scripts over sidecars, logs and file
times, plus `sacct`. `retry` relaunched every missing chunk, which would have
duplicated the still-running hung tasks and rerun the crashes with the seeds
that crashed.

**The decision.** `diagnosis.py` classifies each task from evidence readable
inside the container, where Slurm's own tools are not: the sidecar, Slurm's
messages in the task's stderr, and modification times. Every mode needs
positive evidence. A task with no sidecar and no log is `no_output` rather than
a guessed node failure, because a queued task looks the same; `check-status`
prints the `sacct` command that settles it. Hung tasks are detected by
silence, with a 4 h default set from the ~80 min gaps measured in healthy GiBUU
chunks. `retry --modes` picks modes, and never `running` or `hung`; a hung task is
cancelled first, using the `scancel` line `check-status` prints, and then
retried as `cancelled`. `--new-seed` adds an attempt counter to the seed hash.
Attempt 0 hashes exactly as before, so no existing seed changes. The new seeds
are written into the manifest, so it remains the record of what ran.

**Ruled out.** Guessing node failures from array order (a no-log task below
indices that already ran): Slurm holds back tasks for reasons other than node
failure, such as the per-user job limit. Reading `sacct` output from a file the
user dumps on the host: one more manual step, and the printed `sacct` command
covers the only case where it matters.

## GiBUU QE oversampling, as passes in a `gibuu:` job section (2026-10)

**The problem.** In `keystone_prod_v3_pilot`, quasi-elastic events carried
>90% of the variance of GiBUU's inclusive cross section below 2 GeV, in CC and
NC, for every flavor and nucleus. The per-energy-bin QE Kish efficiency is ~2%,
and the heavy weights are spread over the whole QE peak rather than in a corner
of phase space. No other channel came close.

**The decision.** `gibuu.qes_oversampling: K` adds K QE-only passes per current
inside each task, the way `inclusive` already runs a CC and an NC pass. The
normalizer divides a QE event's weight by K+1, the number of passes that
sampled QE, before computing `xsec_weight`, and leaves the other channels alone.
Each chunk file therefore remains one σ estimate, and `xsec_norm_count` and
merging are unchanged. With K = 0 the jobcards and seeds are bit-identical to
before. The knob is a per-job generator section, like `genie:`/`nuwro:`, whose
values the translator checks (`ConfigTranslator.validate_section`).

**Ruled out.**
- *QE passes as separate Slurm tasks.* Better parallelism, but merging would
  need per-channel normalization, and a partial merge missing QE chunks would
  misweight the rest silently.
- *A generic `arguments:` dictionary interpreted by each translator.* It would
  duplicate the existing per-generator sections, lose the check that a section
  matches its job's generator, and invite physics settings that bypass the
  version identity merging relies on. Physics settings belong in a
  `config_version`; sections hold statistics and run-strategy settings.
- *Fixing GiBUU's QE sampling.* That would mean patching GiBUU's QE kinematics
  sampling: a maintained physics-code patch, which is more than more samples
  need. The pilot showed QE `n_eff` growing linearly with the sample (9.6–9.96×
  for 10×).


## Disk footprint: compressed narrow columns, NaN placeholders, raw pruning, streaming merge (2026-10)

**The problem.** The full v3 production (~5.8e9 stored events) was projected
at ~9 TB against the 6 TB `/ptmp` quota. Raw generator ROOT files were ~6.3 TB
of that. The common output was ~2.9 TB (chunks plus merged copies), at 251 B
per event: uncompressed, and with 31 of 35 columns in 64 bits, including
multiplicities that never exceed ~20. Merging a GiBUU job of ~1.9e8 events was
not possible either, because the merge built one Python dict per event.

**The decisions.**
- *gzip (level 4) with shuffle on every `events` dataset, and narrow on-disk
  dtypes* (`common_output.STORAGE_DTYPES`): `float32` for the kinematic and
  final-state floats, `int16` for multiplicities, `int32` for
  `native_interaction_code`. Measured on pilot chunks this is 77–80 B per event,
  3.1–3.3x smaller. Readers cast back to the `NUMERIC_FIELD_SPECS` dtypes, so
  nothing downstream changes. Writing a value its narrow dtype cannot hold
  raises instead of wrapping.
- *Kept at full width:* `energy_gev`, because `float32(0.1) != 0.1` and an event
  at the flux edge must stay inside the simulated range; `weight` and
  `xsec_weight`, which are summed over up to ~1e8 events (storing `xsec_weight`
  as float32 would only have saved another 9%); `event_id` and `seed`, which
  compress to almost nothing anyway.
- *gzip, not lzf:* every HDF5 tool reads gzip, and gzip is ~10% smaller. It
  costs ~3 s per 1e6 events to write and 0.4 s to read.
- *NaN placeholders for float columns.* The -1/-999 sentinels bought nothing,
  and they could be processed as if they were physics. keystone, for example,
  folds overflow into its edge bins by default, which put coherent events'
  `bjorken_x = -1` into the lowest x bin. NaN costs nothing on disk and is
  dropped by binning. Integer columns cannot hold NaN and keep `-1` (counts) and
  `-2**31` (native code). Files get a `missing_float = "nan"` attribute;
  `_read_event_columns` maps the legacy sentinels of unstamped files to NaN,
  per column, so merges of old and new chunks are consistent.
- *`storage.keep_raw`*, default `all`, with `first_chunk` for production. Chunk
  0 of each job stays as a raw sample for debugging the normalizer; the rest is
  deleted once its chunk validates.
- *A two-pass streaming merge.* The first pass reads only metadata and shapes,
  so every check (version identity, skipped inputs, `xsec_norm_count`, weight
  matrices, initial state) still happens before anything is written. The second
  pass copies one input at a time into preallocated datasets. The output is
  written under a temporary name and renamed into place only once complete.

**Ruled out.**
- *Dropping derived columns* (`lepton_momentum_gev`, `lepton_p_parallel_gev` and
  `lepton_p_transverse_gev` follow from energy, angle and mass). That would save
  ~15% more, but it changes the schema keystone reads.
- *Deleting chunks after merging.* Chunks are what a merge is redone from after
  retries, and compressed they cost only ~0.5 TB.


## Old generator versions: NEUT 5.4.2 from source, GENIE 2.12.8 without MEC (2026-10)

**The need.** Production with NEUT 5.4.2 and GENIE R-2_12_8 with no 2p2h.
Until now NEUT ran only as 5.7.0 extracted from a published image, and GENIE
only at 3.x.

**NEUT.** 5.4.2 is compiled inside `nuisancemc/tutorial:nuint2024`, the image
the 5.7.0 payload already comes from, because that image carries a CERNLIB with
every library NEUT 5.4.2 links and the ROOT and gfortran it needs; NEUT is
installed over `/opt/neut`, so the image's environment and the existing
`neut.def` stage 2 apply unchanged. One script, `setup/neut/build_neut.sh`, is
shared by `setup/Dockerfile.neut` and `neut.def` stage 1. The source is
access-restricted, so it is fetched on the host into a git-ignored
`setup/neut/src/` and never inside a build. Details and the four build fixes are
in [generators/neut.md](generators/neut.md#container-build).
- *Ruled out: building CERNLIB 2005 from source.* A project of its own, for
  libraries the image already has.
- *Ruled out: a separate def per NEUT version.* `build_apptainer_images.sh` maps
  one def per generator; the def branches on whether the tarball for
  `CODE_VERSION` exists, and the script now passes `CODE_VERSION` to every def.

**GENIE.** R-2_12_8 shares `Dockerfile.genie`/`genie.def` with GENIE 3, with a
`GENIE_TAG` branch around configure. "No MEC" needs no switch: 2.12.8's `CC`,
`NC` and `Default` event-generator lists contain no MEC generator. FNAL's
2.12.8 splines exist only bundled with a MEC model, so the MEC splines are
stripped at staging to keep the `xsec_weight` spline sum equal to what `gevgen`
generates; the staged set is named `default`. Details in
[generators/genie.md](generators/genie.md#genie-2-r-2_12_8).
- *Ruled out: computing splines with `gmkspl`.* Hours per target under
  emulation, for numbers FNAL already publishes.
- *Ruled out: filtering MEC in the spline-sum code.* It would make a GENIE-wide
  normalization path version-dependent; stripping at staging keeps the staged
  file an exact description of the generated channels.


## NuWro QE model as config versions `sf` and `lfg`; legacy config versions (2026-11)

**The problem.** NuWro's `default` config version wrote no QE parameters, so it
ran NuWro's built-in spectral function (`sf_method = 1`), which exists only for
C12, O16, Ar40 and Fe56. On every other nucleus NuWro generated no QE events
and reported no error. Every NuWro H1 and W184 sample since the first
production run lacks QE ([generators/nuwro.md](generators/nuwro.md#no-qe-without-a-spectral-function)).

**The decision.**
- Two config versions that differ only in the QE model: `sf` (spectral
  function) and `lfg` (local Fermi gas, every nucleus). The samples exist to
  learn correlations between targets of one generator, so every target of a
  config version must share the same physics.
- A config version with a nucleus-limited model refuses the other nuclei at
  validation time (`ConfigTranslator.validate_target`), and the translator
  checks again.
- `default` becomes a *legacy* config version (`legacy_config_versions` on the
  adapter, with its reason): it still validates, with a warning, so old runs can
  be merged and analyzed. `submit` and `retry` refuse it, and
  `list-generators` no longer offers it. Its tasks write exactly the parameters
  they did before.
- `keystone_prod_v3_rejection` runs NuWro `sf` and drops NuWro's H1 and W184
  targets.

**Ruled out.**
- *Falling back to the local Fermi gas where the spectral function is missing.*
  It fills the gap, but with different physics on different targets under one
  label, which is exactly what the comparisons must not contain.
- *Removing `default`.* Every command validates the config on load, so the
  configs of v1, v2 and the v3 pilot would no longer load for merging or
  analysis, and renaming their entries would change their job labels and lose
  their chunk files.
- *Making `default` an alias of `sf`.* Two names for the same physics in the
  version identity, and the old configs with NuWro H1/W184 jobs would still
  stop loading.


## Pruning removes every raw file but `translated_config.json` (2026-11)

**The problem.** `storage.keep_raw` deleted only `*.root` files. GiBUU leaves
~16 auxiliary files per pass (density tables, potentials, cross-section and
multiplicity summaries, ~4.6 MB per pass), so a chunk with
`qes_oversampling: 8` kept ~300 files and ~85 MB after pruning. The 4800
GiBUU chunks of `keystone_prod_v3_gibuu` would have left ~1.4M files, beyond
the 1 048 576-file `/ptmp` quota, and ~0.4 TB.

**The decision.** Pruning deletes everything in a validated chunk's raw
directory except `translated_config.json`, and removes the emptied
subdirectories. That file records everything the task was run with: the
jobcards, params files and flux tables are generated from it. Nothing reads a
validated chunk's raw directory: `check-status --task` lists its newest files
only as context, and the Slurm logs live in `work_root/logs/`.

**Ruled out.**
- *Per-generator lists of files to keep or delete.* They would have to follow
  every generator's output files, and a file missed would accumulate silently.
- *Keeping the jobcards as well.* They follow from the translated config, and
  chunk 0 of every job keeps its complete raw directory as a sample.

## NEUT 6 stays the `neut` generator, not a new one (2026-11)

**The question.** NEUT 6 rewrote the build (CMake in place of autotools) and the
card format (TOML in place of the Fortran `KEY value` card). Would a separate
generator with its own adapter, translator and normalizer fit it better than a
new `code_version` of `neut`?

**What the 6.2.4 source shows** (compared file by file against the 5.4.2 tag):
- `neutroot2` still writes `neuttree` with NeutVect objects when
  `output_format = "neutroot"`. NeutVect (ClassDef 6 → 8) and NeutPart only gain
  members.
- Interaction modes are unchanged: the `nemodsel` table is identical.
- The flux histogram is sampled by the same `Ufm2TH1dist`. The same
  `flux_<flavour>`/`evtrt_<flavour>`/`fluxhisto`/`ratehisto` histograms reach
  the output.
- The seed is read from `$RANFILE` by the same `nerdseed`.
- `mode_choice_type = "rescaled"` fills the same CRSNEUT/CRSNEUTB arrays (with
  NEMODFLG −1) that `NEUT-CRS`/`NEUT-CRSB` fill in NEUT 5.

The adapter, the normalizer, `nf_flatten.C` and the cross-section weight
therefore carry over unchanged. The two exceptions are a TOML card renderer
(`NeutTranslator._toml_card`) and the dictionary library's new name
(`libNEUTROOTClass`).

**The decision.** NEUT 6.2.4 is a `code_version` of `neut`. Its catalog entry
carries `card_format: "toml"`, and the translator picks the card from that.
`setup/neut/build_neut.sh` picks CMake or autotools by whether the source tree
has a top-level `CMakeLists.txt`.

**Ruled out.** *A separate `neut6` generator.* It would duplicate about 1000
lines that do not differ. It would also split one generator across two names in
every cross-generator comparison and plot.

## NEUT 6 config versions are named after T2K model sets (2026-11)

**The question.** What should NEUT 6's `config_version` be called, and what
should it select? It was first `default`, meaning NEUT 6's shipped
`NEUT.Defaults.toml` unchanged.

**What the evidence shows.** The NEUT 6.2 release-validation talk (linked from
the 6.2.4 release notes; see `docs/generators/neut.md`, "NEUT 6 model sets")
names two T2K model sets, B25 and A25, plus A25 with DCC binding energy off. The
shipped defaults are not exactly B25: they leave FSI Pauli blocking `"on"`,
where B25 lists hybrid blocking. A `default` label would therefore have meant a
model nobody else uses, under a name that sounds as if it were NEUT's own
choice.

**The decision.** NEUT 6's only config version is `b25`, the shipped defaults
plus `pauli_blocking_fsi = "hybrid"`. `a25` and `a25_Eb_off` are the planned
names for the A25 sets. They are not catalogued: ED-RMF needs tensor tables from
the private `neut-devel/neut-data` repository, and a catalogued config version
that cannot run would pass `validate-config` and fail only in the generator.
NEUT 5 keeps `default`, so the two major versions never share a config-version
name for different physics.

**Ruled out.** *Keeping `default` as an alias of `b25`.* That would bring back
the ambiguity that the rename removes.

## GENIE 2 gets its DIS PDF from LHAPDF 5 (2026-11)

**Context.** GENIE 2.12.8's default DIS structure functions read their PDF
through `genie::PDFLIB`, which needs LHAPDF 5. A build without it does not fail;
every DIS cross section and DIS kinematics draw then uses garbage
([GENIE 2](generators/genie.md#genie-2-r-2_12_8)).

**The decision.** The GENIE 2 image builds LHAPDF 5.9.1 and links it, and the
wrappers point `LHAPATH` at the `GRV98lo_patched` grid GENIE ships. This is the
configuration the FNAL 2.12.8 splines were made with, so events and the staged
splines share one PDF path.

**Ruled out.** *Switching the `Default` `PDF-Set` to the built-in
`genie::GRV98LO`.* It is a two-line config change and needs no LHAPDF, but it
is a different interpolation of the same grid from the one the FNAL splines
used, and it changes GENIE 2's shipped configuration.

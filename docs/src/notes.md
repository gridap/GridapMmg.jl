# Notes and caveats

## Supported meshes

- Only simplicial meshes: triangles and tetrahedra. Use `simplexify(model)` for
  others.
- High-order geometry is dropped: only the vertices are passed to MMG.
- Parallel remeshing: tetrahedra only, no level sets (see
  [Parallel remeshing (ParMmg)](parallel.md)).

## Signal handlers

MMG's library drivers (`mmg2dlib`, `mmg3dlib`, `mmg3dls`, ...) install
handlers for `SIGSEGV`, `SIGINT`, `SIGTERM`, `SIGABRT`, `SIGFPE` and `SIGILL`,
which print an error and call `exit(1)`. When they return, they reset those
signals to the system default instead of restoring the previous handlers.

Julia relies on its own handlers: `SIGSEGV` is how the GC stops threads at
safepoints, and `SIGINT` becomes an `InterruptException`. Left as is, the next
GC that has to stop a thread running Julia code kills Julia with a segmentation
fault.

GridapMmg saves the process' handlers before each of those calls and restores
them afterwards, also on error. Two gaps remain *while MMG runs*, because
signal handlers are process-wide:

- Ctrl-C terminates the Julia process instead of throwing an `InterruptException`.
- With several Julia threads, a GC triggered by another thread can reach
  MMG's handler and terminate the process. Avoid running Julia code that
  allocates on other threads during a remesh.

MMG builds without these handlers (`deps/build_mmg.jl`, see
[MMG and ParMmg libraries](libraries.md)) close both gaps. A fix is also proposed for
`MMG_jll` and upstream MMG. ParMmg's functions do not install handlers.

## Known MMG 5.8 issues

- **Multi-material level sets.** In 3D and for surfaces, MMG's multi-material
  level-set mode fails or corrupts references (its lookup table is indexed
  without bound checks). [`remesh_levelset`](@ref) therefore requires a single
  cell entity there. In 2D, several cell entities are split independently.
- **Interior facets between cells of the same entity** (cracks, internal
  boundaries) are dropped by MMG unless told otherwise. They are kept with
  `opnbdy` in 3D, and as required edges in 2D and on surfaces, where MMG
  cannot preserve them otherwise (see [Labels](labels.md)). With ParMmg, `opnbdy`
  turns off surface remeshing (`nosurf`).
- **`MMGS_Set_edges`** reads its `refs` argument shifted by one. GridapMmg
  sets surface edges one at a time with `MMGS_Set_edge` instead.

## Errors

MMG functions that fail throw an error naming the function. When remeshing
fails, re-run with `verbose = 1` (or higher) to see MMG's diagnostics. A
remesh that partially fails (`MMG5_LOWFAILURE`) returns a valid but possibly
unsatisfactory mesh, with a warning.

# GridapMmg

Remeshing of [Gridap](https://github.com/gridap/Gridap.jl) models with
[MMG](https://www.mmgtools.org): metric-based adaptation, level-set
discretization (body-fitted meshes) and Medit `.mesh` I/O. It supports planar
triangle meshes (`mmg2d`), tetrahedral meshes (`mmg3d`) and surface meshes in 3D (`mmgs`).

The MMG libraries come from `MMG_jll` and are called directly. Meshes stay in
memory: no files and no executables are involved.

## Usage

```julia
using Gridap, GridapMmg
using Gridap.TensorValues: SymTensorValue

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (10, 10)))

# Uniform refinement / quality improvement
model2 = remesh(model; hmax=0.02, hausd=1e-3)

# Isotropic metric: target edge size, as a Function, CellField (e.g. FEFunction) or vector of vertex values
model3 = remesh(model; metric=x -> 0.005 + 0.05 * x[1])

# Anisotropic metric (SymTensorValue): h = 0.2 along x and 0.01 along y
model4 = remesh(model; metric=SymTensorValue(1 / 0.2^2, 0.0, 1 / 0.01^2))

# Body-fitted mesh of the level set φ = 0
φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2) - 0.3
model5 = remesh_levelset(model, φ; hmax=0.02)
Ω_in = Triangulation(model5; tags="inside")                       # φ < 0
Γ = Triangulation(ReferenceFE{1}, model5; tags="interface")       # φ = 0

# Medit files
writemesh(model, "model.mesh"; metric=x -> 0.01)                  # model.mesh + model.sol
model6 = MmgDiscreteModel("model.mesh")                           # or DiscreteModelFromFile("model.mesh")
```

### Labels

Face labels are preserved. Each Gridap face entity becomes an MMG reference
and back. A boundary condition on `"tag_5"` or `"boundary"` of the old model
is still valid on the remeshed one. Corners, edges and facets with their own
entity (including interior interfaces) are kept by MMG. All other faces
inherit their entity from the faces around them: the one of lowest dimension,
then of lowest id.

Where this would not recover a face's entity, e.g. on the line where an
internal surface meets the boundary, those faces are handed to MMG as well,
under an auxiliary reference (a *junction*) that maps back to their entity.
The one exception goes the other way: a face that would inherit a *more
specific* entity than its own takes it. This happens when tags are added to
facets only, e.g. the edges inside a tagged internal surface keep the
`interior` entity. Such edges and vertices then belong to the surface's tag,
and the surface is not frozen.

`remesh_levelset` splits every cell entity into an inside part (`φ < 0`) and
an outside part. The original tags contain both parts, and the tags
`"inside"`, `"outside"` and `"interface"` are added. Their names can be set
with keyword arguments.

Medit files only store integer references. Models read from file get one tag
per `(dimension, reference)` pair, named `"vertex_<ref>"`, `"edge_<ref>"`,
`"facet_<ref>"` or `"cell_<ref>"`.

### Parallel remeshing (ParMmg)

`remesh` also takes a `GridapDistributed` tetrahedral model, and remeshes it in
parallel with [ParMmg](https://github.com/MmgTools/ParMmg):

```julia
using Gridap, GridapDistributed, PartitionedArrays, MPI, GridapMmg

with_mpi() do distribute
  ranks = distribute(LinearIndices((4,)))
  model = simplexify(CartesianDiscreteModel(ranks, (2, 2, 1), (0, 1, 0, 1, 0, 1), (8, 8, 8)))
  model2 = remesh(model; metric = x -> 0.02 + 0.1 * x[1], hgrad = 1.5)
end
```

It returns a `DistributedDiscreteModel` with one layer of ghost cells, with the
same tags. Metrics are as in serial (number, function, distributed CellField or
FE function, `SymTensorValue`). Other keyword arguments are ParMmg parameters
(`hmin`, `hmax`, `hausd`, `hgrad`, `niter`, `nobalancing`, ...). ParMmg also
rebalances the cells among the parts.

This lives in a package extension (`ext/GridapMmgDistributedExt`), loaded with
GridapDistributed, PartitionedArrays and MPI. There is no `ParMmg_jll` yet:
build ParMmg against the MPI that MPI.jl uses, which also sets the `libparmmg`
preference:

```sh
julia --project=deps/parmmg deps/build_parmmg.jl [prefix] [path/to/your/environment]
```

See `deps/yggdrasil` for a draft `ParMmg_jll` recipe.

Limitations: ParMmg only handles tetrahedral meshes (no 2D, no surfaces), and
level sets are not supported yet. With internal surfaces between cells of the
same entity (which need `opnbdy`), ParMmg does not remesh surfaces
(`nosurf`): boundary and internal surface triangles are kept as they are.

### Moving fields to the new mesh

Remeshed models are not nested in the original ones. Interpolate across them with
Gridap's `Interpolable`:

```julia
uh2 = interpolate(Gridap.CellData.Interpolable(uh), V2)
```

### MMG parameters

Every keyword argument of `remesh`/`remesh_levelset` other than those
documented is an MMG parameter (`IPARAM`/`DPARAM`), e.g. `hmin`, `hmax`,
`hsiz`, `hausd`, `hgrad`, `angleDetection`, `optim`, `noinsert`, `nosurf`,
`rmc` or `verbose` (`-1` by default, silent). To list them:

```julia
GridapMmg.LibMMG.parameter_names(MMG2D())
```

## Design

```
src/
  LibMMG/            Low-level bindings: 1-to-1 with the C API
    libmmg_api.jl    generated by Clang.jl (gen/generator.jl)
    variadic.jl      *_Init_mesh, *_Free_all, ... (variadic, by hand)
    dispatch.jl      MMG2D/MMG3D/MMGS tags: `Set_vertices(MMG3D(), ...)` calls `MMG3D_Set_vertices(...)`
    signals.jl       protection of Julia's signal handlers (see below)
  MmgMeshes.jl       MmgMesh (memory-managed handle) and MeshData (arrays in MMG layout)
  Entities.jl        Gridap face labelings <-> MMG references
  DiscreteModels.jl  DiscreteModel <-> MeshData/MmgMesh, Medit I/O
  VertexFields.jl    metrics and level sets at vertices from Functions/CellFields/vectors
  Remeshing.jl       remesh, remesh_levelset
ext/GridapMmgDistributedExt/   Parallel remeshing with ParMmg
  LibParMmg/         Low-level ParMmg bindings, generated by Clang.jl (gen/parmmg/generator.jl)
  ParMeshes.jl       ParMesh (handle), mesh/metric/communicator transfer
  Partitions.jl      distributed model -> per-part input (owned cells + face communicators)
  Ghosts.jl          per-part output -> distributed model (ghost layer exchange)
  Remeshing.jl       remesh(::DistributedDiscreteModel)
deps/
  build_parmmg.jl    builds ParMmg and sets the `libparmmg` preference
  yggdrasil/         draft ParMmg_jll recipe
```

`GridapMmg.LibMMG` can be used directly, as in C. For example:

```julia
using GridapMmg.LibMMG
mesh = Ref{MMG5_pMesh}(C_NULL); met = Ref{MMG5_pSol}(C_NULL)
MMG2D_Init_mesh(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end)
...
```

The intermediate layer (`MmgMesh`, `MeshData`, `set_metric!`, `mmglib!`,
`mmgls!`, `save_mesh`, ...) gives full control over the MMG data without Gridap labels.

### Regenerating the bindings

```
julia --project=gen -e 'using Pkg; Pkg.instantiate()'
julia --project=gen gen/generator.jl
```

The headers are taken from the `MMG_jll` artifact, so the bindings always
match the libraries. Re-check `SIGNAL_INSTALLING_FUNCTIONS` in
`gen/generator.jl` after bumping `MMG_jll`.

The ParMmg bindings are generated from the headers of the ParMmg install that
the `libparmmg` preference points to (or `PARMMG_DIR`):

```
julia --project=gen gen/parmmg/generator.jl
```

Unlike MMG's drivers, ParMmg's functions do not install signal handlers.

### Notes and caveats

- **Signal handlers.** MMG's library drivers (`mmg2dlib`, `mmg3dlib`,
  `mmg3dls`, ...) start by installing handlers for `SIGSEGV`, `SIGINT`,
  `SIGTERM`, `SIGABRT`, `SIGFPE` and `SIGILL`, which print an error and call
  `exit(1)`. When they return, they reset those signals to the system default,
  without restoring the previous handlers. The calls are unconditional (no
  build option or parameter disables them).

  Julia relies on its own handlers: `SIGSEGV` is how the GC stops threads at
  safepoints (and how stack overflows are detected), and `SIGINT` becomes an
  `InterruptException`. Without a workaround, the first GC after a remesh kills
  Julia with a segmentation fault. This is not a lifetime problem (as with
  PETSc objects): keeping references alive cannot prevent it.

  The generated bindings of those drivers (`SIGNAL_INSTALLING_FUNCTIONS` in
  `gen/generator.jl`) save Julia's handlers with `sigaction` before the call
  and restore them afterwards, also on error. Two gaps remain *while MMG runs*,
  because signal handlers are process-wide:
  - Ctrl-C terminates the Julia process instead of throwing an
    `InterruptException`.
  - With several Julia threads, a GC triggered by another thread can reach
    MMG's handler and terminate the process. Avoid running Julia code that
    allocates on other threads during a remesh.

  The proper fix is to remove the `signal` calls from library builds of MMG
  (upstream, or as a patch in the `MMG_jll` recipe).
- **MMG 5.8 bug.** `MMGS_Set_edges` reads its `refs` argument shifted by one.
  Surface edges are therefore set one at a time with `MMGS_Set_edge`.
- **Custom MMG builds.** Override the `MMG_jll` library paths with
  [preferences](https://docs.binarybuilder.org/stable/jll/#Overriding-the-artifacts-in-JLL-packages),
  e.g. `libmmg2d_path`.
- **MMG 5.8 multi-material level sets.** In 3D (and for surfaces), MMG's
  multi-material level-set mode fails or corrupts references. Its lookup
  table is indexed without bounds checks. `remesh_levelset` therefore needs a
  single cell entity there. In 2D, several cell entities (materials) are split
  independently.
- **Interior facets between cells of the same entity** (e.g. cracks, internal
  boundaries) are kept with MMG3D's `opnbdy`. In 2D and on surfaces, where
  MMG 5.8 cannot preserve them otherwise, they become required edges.
- Only simplicial meshes are supported. Use `simplexify(model)` for others.
  High-order geometry is dropped: only the vertices are passed to MMG.

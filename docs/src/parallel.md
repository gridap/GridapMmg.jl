# Parallel remeshing (ParMmg)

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

Run it with MPI, e.g. `mpiexec -n 4 julia --project script.jl` (with the
`mpiexec` of MPI.jl, see `MPI.install_mpiexecjl`).

It returns a `DistributedDiscreteModel` with one layer of ghost cells and the
same tags as the input. ParMmg also rebalances the cells among the parts, so
the partition changes.

- `metric`: as in serial (a number, a function, a distributed `CellField` or
  FE function, a `SymTensorValue` for anisotropic metrics), or a distributed
  array of values at the vertices of each local model.
- Other keyword arguments are ParMmg parameters: `hmin`, `hmax`, `hausd`,
  `hgrad`, `niter` (number of remeshing iterations), `nobalancing`, ...
  `verbose` is `-1` (silent) by default.

Fields are moved to the new model as in serial, with `Interpolable` (which
works across distributed models with different partitions).

## Requirements

- The extension `GridapMmgDistributedExt` is loaded together with
  GridapDistributed, PartitionedArrays and MPI.
- A ParMmg library. There is no `ParMmg_jll` yet: build it with
  `deps/build_parmmg.jl`, see [MMG and ParMmg libraries](libraries.md).

## Limitations

- Tetrahedral meshes only: no 2D, no surfaces.
- No level sets.
- With internal surfaces between cells of the same entity (which need
  `opnbdy`), ParMmg does not remesh surfaces (`nosurf`): boundary and internal
  triangles are kept as they are.

# Changelog

## [0.1.0] - Unreleased

### Added

- `LibMMG`: low-level bindings to MMG 5.8 (`libmmg2d`, `libmmg3d`, `libmmgs`), generated with Clang.jl.
- `MmgMesh`/`MeshData`: memory-managed MMG meshes and their array representation.
- `remesh`: metric-based remeshing (isotropic/anisotropic) of Gridap models, preserving face labels.
- `remesh_levelset`: level-set discretization into body-fitted models.
- Medit I/O: `MmgDiscreteModel(filename)`, `DiscreteModelFromFile`, `writemesh`.
- Parallel remeshing of `GridapDistributed` tetrahedral models with ParMmg (`remesh(::DistributedDiscreteModel)`), in the `GridapMmgDistributedExt` extension, with Clang.jl-generated `LibParMmg` bindings. `deps/build_parmmg.jl` builds ParMmg; `deps/yggdrasil` holds a draft `ParMmg_jll` recipe.
- Labels where entities meet (e.g. an internal surface and the boundary) are preserved through *junction* references.

# Changelog

## [0.1.0] - Unreleased

### Added

- `LibMMG`: low-level bindings to MMG 5.8 (`libmmg`), generated with Clang.jl.
- `MmgMesh`/`MeshData`: memory-managed MMG meshes and their array representation.
- `remesh`: metric-based remeshing (isotropic/anisotropic) of Gridap models, preserving face labels.
- `remesh_levelset`: level-set discretization into body-fitted models.
- Medit I/O: `MmgDiscreteModel(filename)`, `DiscreteModelFromFile`, `writemesh`.
- Parallel remeshing of `GridapDistributed` tetrahedral models with ParMmg (`remesh(::DistributedDiscreteModel)`), in the `GridapMmgDistributedExt` extension, with Clang.jl-generated `LibParMmg` bindings. `deps/yggdrasil` holds a draft `ParMmg_jll` recipe.
- Labels where entities meet (e.g. an internal surface and the boundary) are preserved through *junction* references.
- Local MMG and ParMmg builds through preferences: `GridapMmg.use_mmg_library`, `GridapMmg.use_parmmg_library`. `deps/build_mmg.jl` builds MMG without the signal handlers of its library functions; `deps/build_parmmg.jl` builds ParMmg linked dynamically to the same MMG.
- Documentation (Documenter.jl, with the README as home page) and an MIT license.
- Examples (`examples/`): adaptive Poisson, Hessian-based anisotropic adaptation, a two-material level-set problem and parallel remeshing. The tests run them and the code of the README.

# Changelog

## [0.1.0] - Unreleased

### Added

- `LibMMG`: low-level bindings to MMG 5.8 (`libmmg2d`, `libmmg3d`, `libmmgs`), generated with Clang.jl.
- `MmgMesh`/`MeshData`: memory-managed MMG meshes and their array representation.
- `remesh`: metric-based remeshing (isotropic/anisotropic) of Gridap models, preserving face labels.
- `remesh_levelset`: level-set discretization into body-fitted models.
- Medit I/O: `MmgDiscreteModel(filename)`, `DiscreteModelFromFile`, `writemesh`.

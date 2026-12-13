# API reference

```@docs
GridapMmg
```

## Remeshing

```@docs
remesh
remesh_levelset
GridapMmg.vertex_values
```

## Parallel remeshing

```@docs
GridapMmgDistributedExt
GridapMmg.remesh(::GridapDistributed.DistributedDiscreteModel{3,3})
```

## Models and files

```@docs
MmgDiscreteModel
writemesh
GridapMmg.read_mesh
```

## Libraries

```@docs
GridapMmg.use_mmg_library
GridapMmg.use_parmmg_library
MMG2D
MMG3D
MMGS
GridapMmg.mmg_library
```

## MMG meshes

```@docs
MmgMesh
MeshData
GridapMmg.Entities
GridapMmg.free!
GridapMmg.set_mesh!
GridapMmg.set_parameters!
GridapMmg.set_metric!
GridapMmg.get_metric
GridapMmg.set_levelset!
GridapMmg.get_levelset
GridapMmg.mmglib!
GridapMmg.mmgls!
GridapMmg.load_mesh!
GridapMmg.save_mesh
GridapMmg.load_metric!
GridapMmg.load_levelset!
```

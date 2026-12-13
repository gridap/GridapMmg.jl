# Low-level interface

GridapMmg is organised in layers. [`remesh`](@ref) and
[`remesh_levelset`](@ref) are built on the ones below, which can be used
directly for more control.

| Layer | Contents |
|:------|:---------|
| High level | [`remesh`](@ref), [`remesh_levelset`](@ref), [`MmgDiscreteModel`](@ref), [`writemesh`](@ref) |
| Gridap ↔ MMG | [`MeshData`](@ref) from/to Gridap models, [`GridapMmg.Entities`](@ref) (labels ↔ references), [`GridapMmg.vertex_values`](@ref) |
| MMG meshes | [`MmgMesh`](@ref): a memory-managed MMG mesh, independent of Gridap |
| `GridapMmg.LibMMG` | raw bindings to the MMG C API, 1-to-1 with C |

## `MmgMesh` and `MeshData`

[`MmgMesh`](@ref) owns the MMG structures of a mesh (mesh, metric, level set)
and frees them with a finalizer. [`MeshData`](@ref) is a mesh stored as plain
arrays in MMG's layout. A remesh, step by step:

```@example lowlevel
using Gridap, GridapMmg
using GridapMmg: set_parameters!, set_metric!, mmglib!, get_metric

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (4, 4)))
data = MeshData(model)            # arrays, with Gridap's entities as references
m = MmgMesh(data; hausd = 1e-3)   # an MMG mesh, with parameters
set_parameters!(m; hgrad = 1.3)
set_metric!(m, GridapMmg.vertex_values(x -> 0.02 + 0.1 * x[1], model))
mmglib!(m)                        # remesh in place
new_data = MeshData(m)            # back to arrays
size(new_data.face_vertices[2])   # triangles: 3 × number of cells
```

`MmgDiscreteModel(m)` or `MmgDiscreteModel(new_data)` turn them into a Gridap
model. Without the [`GridapMmg.Entities`](@ref) of the original model, every
`(dimension, reference)` becomes an entity with a generic tag, as for models
read from file. With them, the tags of the original model are restored, which
is what [`remesh`](@ref) does:

```@example lowlevel
ents = GridapMmg.Entities(get_face_labeling(model))
m = MmgMesh(MeshData(model, ents); hmax = 0.05)
mmglib!(m)
model2 = MmgDiscreteModel(m, ents)
get_face_labeling(model2).tag_to_name
```

The metric MMG interpolated onto the new mesh is available with
[`GridapMmg.get_metric`](@ref), and Medit files can be read and written at this
level too ([`GridapMmg.save_mesh`](@ref), [`GridapMmg.load_mesh!`](@ref), ...).

## `LibMMG`: the C API

`GridapMmg.LibMMG` holds bindings to the whole MMG C API, generated with
Clang.jl. Functions and constants keep their C names, and are used as in C:
pass a `Ref{T}` or an `Array` where C expects a `T*`.

```@example lowlevel
using GridapMmg.LibMMG

mesh = Ref{MMG5_pMesh}(C_NULL)
met = Ref{MMG5_pSol}(C_NULL)
MMG2D_Init_mesh(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end)
MMG2D_Set_meshSize(mesh[], 4, 2, 0, 4)
MMG2D_Set_vertices(mesh[], [0.0 1 1 0; 0 0 1 1], MMG5_int[0, 0, 0, 0])
MMG2D_Set_triangles(mesh[], MMG5_int[1 1; 2 3; 3 4], MMG5_int[1, 1])
MMG2D_Set_edges(mesh[], MMG5_int[1 2 3 4; 2 3 4 1], MMG5_int[1, 2, 3, 4])
MMG2D_Set_iparameter(mesh[], met[], MMG2D_IPARAM_verbose, -1)
MMG2D_Set_dparameter(mesh[], met[], MMG2D_DPARAM_hmax, 0.1)
MMG2D_mmg2dlib(mesh[], met[]) == MMG5_SUCCESS
```

```@example lowlevel
np, nt, nquad, na = Ref{MMG5_int}(0), Ref{MMG5_int}(0), Ref{MMG5_int}(0), Ref{MMG5_int}(0)
MMG2D_Get_meshSize(mesh[], np, nt, nquad, na)
MMG2D_Free_all(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end)
(vertices = np[], triangles = nt[])
```

Memory is managed by hand at this level: free what you initialize.

To write code once for the three libraries, every `<PREFIX>_<name>` function
has a generic method `<name>(lib, args...)` that dispatches on the library tag
([`MMG2D`](@ref), [`MMG3D`](@ref), [`MMGS`](@ref)). For example,
`LibMMG.Set_vertices(MMG3D(), mesh, coords, refs)` calls `MMG3D_Set_vertices`.

The ParMmg bindings live in the extension, as
`Base.get_extension(GridapMmg, :GridapMmgDistributedExt).LibParMmg`.

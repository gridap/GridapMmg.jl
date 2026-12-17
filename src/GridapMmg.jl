"""
    GridapMmg

Remeshing of Gridap models with [MMG](https://www.mmgtools.org).

The package is organised in layers:

- `LibMMG`: raw bindings to the MMG C API, generated with Clang.jl.
- [`MmgMesh`](@ref) and [`MeshData`](@ref): a memory-managed handle to an MMG
  mesh and its array representation, independent of Gridap.
- Conversions between Gridap models and MMG meshes ([`MmgDiscreteModel`](@ref)),
  which translate face labelings to and from MMG references.
- High-level API: [`remesh`](@ref), [`remesh_levelset`](@ref) and Medit file
  I/O ([`MmgDiscreteModel`](@ref) with a file name, [`writemesh`](@ref)).
"""
module GridapMmg

using LinearAlgebra: cross, norm
using Preferences: @load_preference

using Gridap
using Gridap.Helpers: @check, @notimplementedif
using Gridap.Arrays: Table, collect1d, array_cache, getindex!, testitem
using Gridap.Fields: constant_field
using Gridap.TensorValues: SymTensorValue
using Gridap.ReferenceFEs: TRI, TET, LagrangianRefFE
using Gridap.Geometry: GridTopology, FaceLabeling, UnstructuredGrid, UnstructuredGridTopology
using Gridap.Geometry: UnstructuredDiscreteModel, Oriented, NonOriented
using Gridap.Geometry: get_grid_topology, get_face_labeling, get_faces, get_face_entity, get_cell_type
using Gridap.Geometry: get_tag_entities, _prepare_tags
using Gridap.Geometry: get_vertex_coordinates, get_cell_node_ids
using Gridap.Geometry: find_cell_to_faces, expand_cell_data, get_polytopes
using Gridap.CellData: CellField, CellPoint, ReferenceDomain

import Gridap.Geometry: num_cell_dims, num_point_dims, num_vertices, num_faces, num_cells, num_dims

include("Libraries.jl")
include("LibMMG/LibMMG.jl")
using .LibMMG: MMG5_int, MMG5_pMesh, MMG5_pSol, MmgLibrary, MMG2D, MMG3D, MMGS, prefix, parameter, parameter_names
using .LibMMG: MMG5_ARG_start, MMG5_ARG_end, MMG5_ARG_ppMesh, MMG5_ARG_ppMet, MMG5_ARG_ppLs
using .LibMMG: MMG5_SUCCESS, MMG5_LOWFAILURE, MMG5_Vertex, MMG5_Scalar, MMG5_Tensor, MMG5_MMAT_Split, MG_MINUS, MG_PLUS
using .LibMMG: Init_mesh, Free_all, Set_vertices, Set_corner, Set_edges, Set_triangles, Set_tetrahedra
using .LibMMG: Get_vertices, Get_edges, Get_triangles, Get_tetrahedra, Set_iparameter, Set_dparameter
using .LibMMG: Set_solSize, Get_solSize, Set_scalarSols, Get_scalarSols, Set_tensorSols, Get_tensorSols
using .LibMMG: Set_multiMat, Set_requiredEdge, Set_ridge, loadMesh, saveMesh, loadSol, saveSol
using .LibMMG: MMG2D_Set_meshSize, MMG3D_Set_meshSize, MMGS_Set_meshSize, MMGS_Set_edge
using .LibMMG: MMG2D_Get_meshSize, MMG3D_Get_meshSize, MMGS_Get_meshSize
using .LibMMG: MMG2D_mmg2dlib, MMG3D_mmg3dlib, MMGS_mmgslib, MMG2D_mmg2dls, MMG3D_mmg3dls, MMGS_mmgsls

export MMG2D, MMG3D, MMGS
export MmgMesh, MeshData
export MmgDiscreteModel, writemesh
export remesh, remesh_levelset

include("MmgMeshes.jl")
include("Entities.jl")
include("DiscreteModels.jl")
include("VertexFields.jl")
include("Remeshing.jl")

# Parallel remeshing with ParMmg lives in the `GridapMmgDistributedExt`
# extension. There is no ParMmg JLL yet: the library path is a preference (see
# `use_parmmg_library`), read here so that changing it triggers recompilation.
const LIBPARMMG = @load_preference("libparmmg", "libparmmg")

end # module

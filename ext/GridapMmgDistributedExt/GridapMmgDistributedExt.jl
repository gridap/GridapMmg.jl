"""
    GridapMmgDistributedExt

Parallel remeshing of `GridapDistributed` models with ParMmg: `remesh` for
`DistributedDiscreteModel`s. Loaded when GridapDistributed, PartitionedArrays
and MPI are loaded together with GridapMmg.

- `LibParMmg/`: raw bindings to the ParMmg C API, generated with Clang.jl.
- `ParMeshes.jl`: `ParMesh` (memory-managed handle), mesh/metric/communicator transfer.
- `Partitions.jl`: distributed model -> per-part ParMmg input.
- `Ghosts.jl`: per-part ParMmg output -> distributed model with ghost cells.
- `Remeshing.jl`: `remesh`.
"""
module GridapMmgDistributedExt

using MPI
using PartitionedArrays
using Gridap.Helpers: @check
using Gridap.TensorValues: SymTensorValue
using Gridap.Geometry: DiscreteModel, Point, get_grid_topology, get_face_labeling, get_faces,
  get_face_entity, get_vertex_coordinates, num_cell_dims, num_point_dims, num_cells, num_faces,
  num_vertices
using GridapDistributed: DistributedDiscreteModel, GenericDistributedDiscreteModel,
  get_cell_gids, get_face_gids, local_views

using GridapMmg
using GridapMmg: MeshData, MmgDiscreteModel, Entities, RefResolver, new_refs, register_refs!, mmg_references,
  is_mmg_face, vertex_values, _tensor_type
using GridapMmg.LibMMG: MMG5_int, MMG5_Vertex, MMG5_Scalar, MMG5_Tensor
import GridapMmg: num_vertices, num_cells

include("LibParMmg/LibParMmg.jl")
using .LibParMmg

include("ParMeshes.jl")
include("Partitions.jl")
include("Ghosts.jl")
include("Remeshing.jl")

end # module

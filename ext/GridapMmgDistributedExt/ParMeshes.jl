
# Memory-managed handle on a ParMmg parallel mesh, and the transfer of meshes,
# metrics and communicators between Julia arrays and ParMmg.
#
# Everything is per process: each rank sets its part of the mesh. The calls to
# `ParMesh` and `parmmglib!` are collective.

"""
    ParMesh(comm::MPI.Comm; verbose=-1, kwargs...)

Handle to a ParMmg parallel (tetrahedral) mesh distributed over the ranks of
`comm`. Collective. Keyword arguments are ParMmg parameters (see
[`set_parameter!`](@ref)); `verbose` sets the verbosity of ParMmg and MMG.

The structure is freed by [`free!`](@ref) or when the handle is garbage
collected. Freeing is local: it involves no communication.
"""
mutable struct ParMesh
  parmesh::Base.RefValue{PMMG_pParMesh}
  comm::MPI.Comm
end

function ParMesh(comm::MPI.Comm; verbose::Integer=-1, kwargs...)
  ref = Ref{PMMG_pParMesh}(C_NULL)
  ret = PMMG_Init_parMesh(
    PMMG_ARG_start, PMMG_ARG_ppParMesh, ref, PMMG_ARG_pMesh, PMMG_ARG_pMet,
    PMMG_ARG_dim, 3, PMMG_ARG_MPIComm, comm, PMMG_ARG_end
  )
  _check(ret, :PMMG_Init_parMesh)
  pm = finalizer(free!, ParMesh(ref, comm))
  set_parameters!(pm; verbose, mmgVerbose=verbose, kwargs...)
  return pm
end

"""
    free!(pm::ParMesh)

Free the ParMmg structures of `pm`. Safe to call more than once.
"""
function free!(pm::ParMesh)
  if pm.parmesh[] != C_NULL
    PMMG_Free_all(PMMG_ARG_start, PMMG_ARG_ppParMesh, pm.parmesh, PMMG_ARG_end)
    pm.parmesh[] = C_NULL
  end
  return nothing
end

_ptr(pm::ParMesh) = (@check pm.parmesh[] != C_NULL "ParMesh has been freed"; pm.parmesh[])

_check(ret::Integer, fname) = (ret == 1 || error("ParMmg `$fname` failed"); nothing)

# Parameters

"""
    parameter(name::Symbol) -> (:i|:d, id) | nothing

The ParMmg parameter `PMMG_IPARAM_<name>` (integer) or `PMMG_DPARAM_<name>` (real).
"""
function parameter(name::Symbol)
  for (kind, p) in ((:i, :PMMG_IPARAM_), (:d, :PMMG_DPARAM_))
    sym = Symbol(p, name)
    isdefined(LibParMmg, sym) && return (kind, getfield(LibParMmg, sym))
  end
  return nothing
end

function parameter_names()
  names = String[]
  for sym in Base.names(LibParMmg; all=true), p in ("PMMG_IPARAM_", "PMMG_DPARAM_")
    s = string(sym)
    startswith(s, p) && push!(names, s[length(p)+1:end])
  end
  return sort!(names)
end

"""
    set_parameter!(pm::ParMesh, name::Symbol, value)
    set_parameters!(pm::ParMesh; kwargs...)

Set ParMmg parameters by name, e.g. `hmax`, `hausd`, `niter`, `nobalancing`.
"""
function set_parameter!(pm::ParMesh, name::Symbol, value)
  param = parameter(name)
  isnothing(param) && error("Unknown ParMmg parameter `$name`. Valid parameters: $(join(parameter_names(), ", "))")
  kind, id = param
  ret = kind === :i ? PMMG_Set_iparameter(_ptr(pm), id, Cint(value)) : PMMG_Set_dparameter(_ptr(pm), id, Float64(value))
  _check(ret, "PMMG_Set_$(kind)parameter($name)")
end

function set_parameters!(pm::ParMesh; kwargs...)
  for (name, value) in kwargs
    set_parameter!(pm, name, value)
  end
  return pm
end

# Mesh

"""
    set_mesh!(pm::ParMesh, data::MeshData{3,3})

Set the local part of the mesh: vertices (with corners), tetrahedra and the
triangles and edges with a reference. The triangles on the parallel interfaces
must be included, see [`set_face_communicators!`](@ref).
"""
function set_mesh!(pm::ParMesh, data::MeshData{3,3})
  p = _ptr(pm)
  nv = num_vertices(data)
  edges, triangles, tetrahedra = data.face_vertices
  _check(PMMG_Set_meshSize(p, nv, size(tetrahedra, 2), 0, size(triangles, 2), 0, size(edges, 2)), :PMMG_Set_meshSize)
  _check(PMMG_Set_vertices(p, _flat(data.vertex_coordinates), data.vertex_refs), :PMMG_Set_vertices)
  _check(PMMG_Set_tetrahedra(p, tetrahedra, data.face_refs[3]), :PMMG_Set_tetrahedra)
  isempty(triangles) || _check(PMMG_Set_triangles(p, triangles, data.face_refs[2]), :PMMG_Set_triangles)
  isempty(edges) || _check(PMMG_Set_edges(p, edges, data.face_refs[1]), :PMMG_Set_edges)
  for v in findall(data.vertex_is_corner)
    _check(PMMG_Set_corner(p, v), :PMMG_Set_corner)
  end
  return pm
end

_flat(x::Vector{<:Point}) = reinterpret(Float64, x)

"""
    FaceCommunicator

The triangles of a part shared with the neighbor `rank` (0-based): their
positions in the local triangle list and their global ids, which match on both
sides of the interface.
"""
struct FaceCommunicator
  rank::Cint
  local_ids::Vector{Cint}
  global_ids::Vector{Cint}
end

"""
    set_face_communicators!(pm::ParMesh, comms::Vector{FaceCommunicator})

Describe the parallel interfaces of the local part through its triangles.
"""
function set_face_communicators!(pm::ParMesh, comms::AbstractVector{FaceCommunicator})
  p = _ptr(pm)
  set_parameter!(pm, :APImode, PMMG_APIDISTRIB_faces)
  _check(PMMG_Set_numberOfFaceCommunicators(p, length(comms)), :PMMG_Set_numberOfFaceCommunicators)
  for (k, c) in enumerate(comms)
    _check(PMMG_Set_ithFaceCommunicatorSize(p, k - 1, c.rank, length(c.local_ids)), :PMMG_Set_ithFaceCommunicatorSize)
    _check(PMMG_Set_ithFaceCommunicator_faces(p, k - 1, c.local_ids, c.global_ids, 1), :PMMG_Set_ithFaceCommunicator_faces)
  end
  return pm
end

"""
    set_metric!(pm::ParMesh, values::AbstractVector)

Set the metric at the local vertices: a size (`Real`) or a `SymTensorValue{3}`.
"""
function set_metric!(pm::ParMesh, values::AbstractVector{<:Real})
  _check(PMMG_Set_metSize(_ptr(pm), MMG5_Vertex, length(values), MMG5_Scalar), :PMMG_Set_metSize)
  _check(PMMG_Set_scalarMets(_ptr(pm), convert(Vector{Float64}, values)), :PMMG_Set_scalarMets)
end

function set_metric!(pm::ParMesh, values::AbstractVector{<:SymTensorValue{3}})
  v = convert(Vector{_tensor_type(3)}, values)
  _check(PMMG_Set_metSize(_ptr(pm), MMG5_Vertex, length(v), MMG5_Tensor), :PMMG_Set_metSize)
  _check(PMMG_Set_tensorMets(_ptr(pm), reinterpret(Float64, v)), :PMMG_Set_tensorMets)
end

"""
    parmmglib!(pm::ParMesh)

Remesh, with distributed input and output. Collective.
"""
function parmmglib!(pm::ParMesh)
  status = PMMG_parmmglib_distributed(_ptr(pm))
  if status == PMMG_LOWFAILURE
    @warn "ParMmg returned PMMG_LOWFAILURE: the mesh is valid but may not satisfy the requested metric"
  elseif status != PMMG_SUCCESS
    error("ParMmg failed (status $status). Re-run with `verbose=1` (or higher) for details.")
  end
  return pm
end

"""
    MeshData(pm::ParMesh) -> MeshData{3,3}

The local part of the mesh, after remeshing.
"""
function GridapMmg.MeshData(pm::ParMesh)
  p = _ptr(pm)
  nv, nt, ntri, ne = Ref{Cint}(), Ref{Cint}(), Ref{Cint}(), Ref{Cint}()
  _check(PMMG_Get_meshSize(p, nv, nt, C_NULL, ntri, C_NULL, ne), :PMMG_Get_meshSize)

  coords = Vector{Point{3,Float64}}(undef, nv[])
  vertex_refs, corners, required = (Vector{Cint}(undef, nv[]) for _ in 1:3)
  _check(PMMG_Get_vertices(p, _flat(coords), vertex_refs, corners, required), :PMMG_Get_vertices)

  tetrahedra, tet_refs = Matrix{Cint}(undef, 4, nt[]), Vector{Cint}(undef, nt[])
  _check(PMMG_Get_tetrahedra(p, tetrahedra, tet_refs, Vector{Cint}(undef, nt[])), :PMMG_Get_tetrahedra)
  triangles, tri_refs = Matrix{Cint}(undef, 3, ntri[]), Vector{Cint}(undef, ntri[])
  if ntri[] > 0
    _check(PMMG_Get_triangles(p, triangles, tri_refs, Vector{Cint}(undef, ntri[])), :PMMG_Get_triangles)
  end
  edges, edge_refs = Matrix{Cint}(undef, 2, ne[]), Vector{Cint}(undef, ne[])
  if ne[] > 0
    _check(PMMG_Get_edges(p, edges, edge_refs, Vector{Cint}(undef, ne[]), Vector{Cint}(undef, ne[])), :PMMG_Get_edges)
  end
  MeshData{3}(coords, vertex_refs, map(!iszero, corners), [edges, triangles, tetrahedra], [edge_refs, tri_refs, tet_refs])
end

"""
    vertex_global_ids(pm::ParMesh) -> (global_ids, owners)

Global (1-based) ids of the local vertices, and the (0-based) rank that owns
each. Requires the `globalNum` parameter to be set before remeshing.
"""
function vertex_global_ids(pm::ParMesh)
  nv = Ref{Cint}()
  _check(PMMG_Get_meshSize(_ptr(pm), nv, C_NULL, C_NULL, C_NULL, C_NULL, C_NULL), :PMMG_Get_meshSize)
  ids, owners = Vector{Cint}(undef, nv[]), Vector{Cint}(undef, nv[])
  _check(PMMG_Get_verticesGloNum(_ptr(pm), ids, owners), :PMMG_Get_verticesGloNum)
  return ids, owners
end

"""
    node_communicators(pm::ParMesh) -> Vector{Pair{Cint,Vector{Cint}}}

For each neighbor (0-based rank), the local vertices shared with it.
"""
function node_communicators(pm::ParMesh)
  p = _ptr(pm)
  n = Ref{Cint}()
  _check(PMMG_Get_numberOfNodeCommunicators(p, n), :PMMG_Get_numberOfNodeCommunicators)
  map(0:n[]-1) do k
    rank, nitems = Ref{Cint}(), Ref{Cint}()
    _check(PMMG_Get_ithNodeCommunicatorSize(p, k, rank, nitems), :PMMG_Get_ithNodeCommunicatorSize)
    nodes = Vector{Cint}(undef, nitems[])
    _check(PMMG_Get_ithNodeCommunicator_nodes(p, k, nodes), :PMMG_Get_ithNodeCommunicator_nodes)
    rank[] => nodes
  end
end

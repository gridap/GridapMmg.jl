
# MmgMesh: a Julia handle to the MMG data structures of one mesh, plus the
# array-based representation (`MeshData`) used to move meshes in and out of MMG.
# Nothing in this file knows about Gridap's face labelings: references are
# plain integers here.

const LIBRARY_DIMS = ((MMG2D(), 2, 2), (MMG3D(), 3, 3), (MMGS(), 2, 3))

num_cell_dims(lib::MmgLibrary) = first(d for (l, d, _) in LIBRARY_DIMS if l === lib)
num_point_dims(lib::MmgLibrary) = first(d for (l, _, d) in LIBRARY_DIMS if l === lib)

"""
    mmg_library(Dc, Dp) -> MmgLibrary

The MMG library handling meshes of `Dc`-dimensional simplices embedded in `Dp`
dimensions: `MMG2D()` for `(2,2)`, `MMG3D()` for `(3,3)` and `MMGS()` for `(2,3)`.
"""
function mmg_library(Dc::Integer, Dp::Integer)
  for (lib, dc, dp) in LIBRARY_DIMS
    (dc, dp) == (Dc, Dp) && return lib
  end
  error("MMG cannot handle meshes with Dc=$Dc and Dp=$Dp: supported (Dc,Dp) are (2,2), (3,3) and (2,3)")
end

"""
    struct MeshData{Dc,Dp}

A simplicial mesh stored as arrays in MMG's layout. It is the intermediate
representation between Gridap models and [`MmgMesh`](@ref)es.

The `d`-faces MMG knows about are, for `d = 1:Dc`, edges, triangles and
tetrahedra. For `d = Dc` they are all the cells. For `d < Dc` they are only the
faces that carry a reference: boundaries, interfaces and ridges.

# Fields
- `vertex_coordinates::Vector{Point{Dp,Float64}}`
- `vertex_refs::Vector{MMG5_int}`
- `vertex_is_corner::Vector{Bool}`: vertices that MMG keeps: corners or required vertices.
- `face_vertices::Vector{Matrix{MMG5_int}}`: entry `d` is a `(d+1)×n_d` matrix
  with the vertex ids of the `d`-faces.
- `face_refs::Vector{Vector{MMG5_int}}`: entry `d` holds the references of those faces.
"""
struct MeshData{Dc,Dp}
  vertex_coordinates::Vector{Point{Dp,Float64}}
  vertex_refs::Vector{MMG5_int}
  vertex_is_corner::Vector{Bool}
  face_vertices::Vector{Matrix{MMG5_int}}
  face_refs::Vector{Vector{MMG5_int}}
  function MeshData{Dc}(vertex_coordinates::Vector{Point{Dp,Float64}}, vertex_refs, vertex_is_corner, face_vertices, face_refs) where {Dc,Dp}
    nv = length(vertex_coordinates)
    @check length(vertex_refs) == length(vertex_is_corner) == nv
    @check length(face_vertices) == length(face_refs) == Dc
    for d in 1:Dc
      @check size(face_vertices[d], 1) == d + 1
      @check size(face_vertices[d], 2) == length(face_refs[d])
    end
    new{Dc,Dp}(vertex_coordinates, vertex_refs, vertex_is_corner, face_vertices, face_refs)
  end
end

num_cell_dims(::MeshData{Dc}) where Dc = Dc
num_point_dims(::MeshData{Dc,Dp}) where {Dc,Dp} = Dp
num_vertices(data::MeshData) = length(data.vertex_coordinates)
num_faces(data::MeshData, d::Integer) = d == 0 ? num_vertices(data) : size(data.face_vertices[d], 2)
num_cells(data::MeshData{Dc}) where Dc = num_faces(data, Dc)
mmg_library(::MeshData{Dc,Dp}) where {Dc,Dp} = mmg_library(Dc, Dp)

"""
    mutable struct MmgMesh{L<:MmgLibrary}

Owns the MMG structures of one mesh: the mesh itself, a metric and a level
set (both `MMG5_pSol`). The memory is released by a finalizer, or explicitly
with [`free!`](@ref).

    MmgMesh(lib::MmgLibrary; kwargs...)
    MmgMesh(data::MeshData; kwargs...)
    MmgMesh(model::DiscreteModel; kwargs...)

Keyword arguments are MMG parameters, see [`set_parameters!`](@ref). MMG output
is silenced by default (`verbose = -1`).
"""
mutable struct MmgMesh{L<:MmgLibrary}
  lib::L
  mesh::Base.RefValue{MMG5_pMesh}
  met::Base.RefValue{MMG5_pSol}
  ls::Base.RefValue{MMG5_pSol}
end

function MmgMesh(lib::MmgLibrary; verbose=-1, kwargs...)
  m = MmgMesh(lib, Ref{MMG5_pMesh}(C_NULL), Ref{MMG5_pSol}(C_NULL), Ref{MMG5_pSol}(C_NULL))
  _check(Init_mesh(lib, MMG5_ARG_start, _sol_args(m)..., MMG5_ARG_end), :Init_mesh)
  finalizer(free!, m)
  set_parameters!(m; verbose, kwargs...)
  return m
end

function MmgMesh(data::MeshData; kwargs...)
  m = MmgMesh(mmg_library(data); kwargs...)
  set_mesh!(m, data)
  return m
end

_sol_args(m::MmgMesh) = (MMG5_ARG_ppMesh, m.mesh, MMG5_ARG_ppMet, m.met, MMG5_ARG_ppLs, m.ls)

"""
    free!(m::MmgMesh)

Release the MMG memory held by `m`. Called automatically by the finalizer.
"""
function free!(m::MmgMesh)
  if m.mesh[] != C_NULL
    Free_all(m.lib, MMG5_ARG_start, _sol_args(m)..., MMG5_ARG_end)
    m.mesh[] = C_NULL; m.met[] = C_NULL; m.ls[] = C_NULL
  end
  return nothing
end

_ptr(m::MmgMesh) = (@check m.mesh[] != C_NULL "MmgMesh has been freed"; m.mesh[])

function _check(ret::Integer, fname)
  ret == 1 || error("MMG call `$fname` failed (returned $ret)")
  return nothing
end

num_cell_dims(m::MmgMesh) = num_cell_dims(m.lib)
num_point_dims(m::MmgMesh) = num_point_dims(m.lib)

Base.show(io::IO, m::MmgMesh) = print(io, "MmgMesh{$(prefix(m.lib))}")

# Mesh sizes. The only part of the API whose signature depends on the library.
# `nfaces[d]` is the number of `d`-faces: (edges, triangles[, tetrahedra]).

_set_mesh_size(::MMG2D, mesh, nv, nfaces) = MMG2D_Set_meshSize(mesh, nv, nfaces[2], 0, nfaces[1])
_set_mesh_size(::MMG3D, mesh, nv, nfaces) = MMG3D_Set_meshSize(mesh, nv, nfaces[3], 0, nfaces[2], 0, nfaces[1])
_set_mesh_size(::MMGS, mesh, nv, nfaces) = MMGS_Set_meshSize(mesh, nv, nfaces[2], nfaces[1])

function _get_mesh_size(::MMG2D, mesh)
  np, nt, nquad, na = ntuple(_ -> Ref{MMG5_int}(0), 4)
  _check(MMG2D_Get_meshSize(mesh, np, nt, nquad, na), :MMG2D_Get_meshSize)
  @notimplementedif nquad[] > 0 "Meshes with quadrilaterals are not supported"
  return np[], (na[], nt[])
end

function _get_mesh_size(::MMG3D, mesh)
  np, ne, nprism, nt, nquad, na = ntuple(_ -> Ref{MMG5_int}(0), 6)
  _check(MMG3D_Get_meshSize(mesh, np, ne, nprism, nt, nquad, na), :MMG3D_Get_meshSize)
  @notimplementedif (nprism[] > 0 || nquad[] > 0) "Meshes with prisms or quadrilaterals are not supported"
  return np[], (na[], nt[], ne[])
end

function _get_mesh_size(::MMGS, mesh)
  np, nt, na = ntuple(_ -> Ref{MMG5_int}(0), 3)
  _check(MMGS_Get_meshSize(mesh, np, nt, na), :MMGS_Get_meshSize)
  return np[], (na[], nt[])
end

# Bulk setters/getters of the d-faces. They share their signature across libraries.
_set_faces!(lib, mesh, ::Val{1}, conn, refs) = Set_edges(lib, mesh, conn, refs)
_set_faces!(lib, mesh, ::Val{2}, conn, refs) = Set_triangles(lib, mesh, conn, refs)
_set_faces!(lib, mesh, ::Val{3}, conn, refs) = Set_tetrahedra(lib, mesh, conn, refs)

# MMG 5.8 bug: `MMGS_Set_edges` reads `refs[i]` instead of `refs[i-1]`. The
# references are shifted by one and the last one is read out of bounds. The
# per-edge setter is correct, and surface meshes have few edges (ridges).
function _set_faces!(::MMGS, mesh, ::Val{1}, conn, refs)
  for k in eachindex(refs)
    MMGS_Set_edge(mesh, conn[1, k], conn[2, k], refs[k], k) == 1 || return 0
  end
  return 1
end

_get_faces!(lib, mesh, ::Val{1}, conn, refs, flags) = Get_edges(lib, mesh, conn, refs, flags, similar(flags))
_get_faces!(lib, mesh, ::Val{2}, conn, refs, flags) = Get_triangles(lib, mesh, conn, refs, flags)
_get_faces!(lib, mesh, ::Val{3}, conn, refs, flags) = Get_tetrahedra(lib, mesh, conn, refs, flags)

# Zero-copy views of the coordinates as a flat `Cdouble` array
_flat(x::Vector{<:Point}) = reinterpret(Float64, x)

"""
    set_mesh!(m::MmgMesh, data::MeshData)

Copy the mesh in `data` into `m` with MMG's bulk setters.
"""
function set_mesh!(m::MmgMesh, data::MeshData{Dc,Dp}) where {Dc,Dp}
  lib, mesh = m.lib, _ptr(m)
  @check (Dc, Dp) == (num_cell_dims(lib), num_point_dims(lib)) "$(prefix(lib)) cannot handle a mesh with Dc=$Dc, Dp=$Dp"
  nfaces = ntuple(d -> num_faces(data, d), Val(Dc))
  _check(_set_mesh_size(lib, mesh, num_vertices(data), nfaces), :Set_meshSize)
  _check(Set_vertices(lib, mesh, _flat(data.vertex_coordinates), data.vertex_refs), :Set_vertices)
  for (v, is_corner) in enumerate(data.vertex_is_corner)
    is_corner && _check(Set_corner(lib, mesh, v), :Set_corner)
  end
  for d in 1:Dc
    iszero(nfaces[d]) && continue
    _check(_set_faces!(lib, mesh, Val(d), data.face_vertices[d], data.face_refs[d]), :Set_faces)
  end
  return m
end

"""
    MeshData(m::MmgMesh) -> MeshData

Copy the current mesh of `m` into a [`MeshData`](@ref) with MMG's bulk getters.
"""
function MeshData(m::MmgMesh)
  lib, mesh = m.lib, _ptr(m)
  Dc, Dp = num_cell_dims(lib), num_point_dims(lib)
  nv, nfaces = _get_mesh_size(lib, mesh)

  coords = Vector{Point{Dp,Float64}}(undef, nv)
  vertex_refs = Vector{MMG5_int}(undef, nv)
  is_corner, is_required = Vector{Cint}(undef, nv), Vector{Cint}(undef, nv)
  _check(Get_vertices(lib, mesh, _flat(coords), vertex_refs, is_corner, is_required), :Get_vertices)
  vertex_is_corner = map((c, r) -> !iszero(c) || !iszero(r), is_corner, is_required)

  face_vertices = Vector{Matrix{MMG5_int}}(undef, Dc)
  face_refs = Vector{Vector{MMG5_int}}(undef, Dc)
  for d in 1:Dc
    n = nfaces[d]
    face_vertices[d] = Matrix{MMG5_int}(undef, d + 1, n)
    face_refs[d] = Vector{MMG5_int}(undef, n)
    flags = Vector{Cint}(undef, n)
    iszero(n) || _check(_get_faces!(lib, mesh, Val(d), face_vertices[d], face_refs[d], flags), :Get_faces)
  end
  MeshData{Dc}(coords, vertex_refs, vertex_is_corner, face_vertices, face_refs)
end

# Parameters

"""
    set_parameters!(m::MmgMesh; kwargs...)

Set MMG parameters by name, e.g. `set_parameters!(m; hmax=0.1, hausd=1e-3, verbose=-1)`.
Any `IPARAM` or `DPARAM` of the library is accepted, without its prefix. Use
`LibMMG.parameter_names(lib)` to list them. Boolean values are passed as `0/1`.
"""
function set_parameters!(m::MmgMesh; kwargs...)
  for (name, value) in kwargs
    isnothing(value) && continue
    set_parameter!(m, name, value)
  end
  return m
end

function set_parameter!(m::MmgMesh, name::Symbol, value)
  lib = m.lib
  param = parameter(lib, name, value)
  if isnothing(param)
    error("Unknown MMG parameter `$name` for $(prefix(lib)). Valid parameters: $(join(parameter_names(lib), ", "))")
  end
  kind, id = param
  ret = if kind === :i
    Set_iparameter(lib, _ptr(m), m.met[], id, MMG5_int(value))
  else
    Set_dparameter(lib, _ptr(m), m.met[], id, Float64(value))
  end
  _check(ret, Symbol(prefix(lib), :_Set_, kind, :parameter, "(", name, ")"))
end

# Solutions at vertices (metric, level set)

_sol_type(::Type{<:Real}) = MMG5_Scalar
_sol_type(::Type{<:SymTensorValue}) = MMG5_Tensor
_sol_type(::Type{T}) where T = error("Unsupported MMG solution type $T: use real numbers (isotropic) or SymTensorValue (anisotropic)")

# Gridap stores the upper triangle of a SymTensorValue row-wise, which is MMG's
# tensor layout: (m11,m12,m22) in 2D and (m11,m12,m13,m22,m23,m33) in 3D.
_tensor_type(D) = SymTensorValue{D,Float64,(D * (D + 1)) ÷ 2}

_set_sols!(lib, sol, v::Vector{Float64}) = Set_scalarSols(lib, sol, v)
_set_sols!(lib, sol, v::Vector{<:SymTensorValue}) = Set_tensorSols(lib, sol, reinterpret(Float64, v))

_get_sols(lib, sol, ::Val{MMG5_Scalar}, n) = (v = Vector{Float64}(undef, n); _check(Get_scalarSols(lib, sol, v), :Get_scalarSols); v)
function _get_sols(lib, sol, ::Val{MMG5_Tensor}, n)
  v = Vector{_tensor_type(num_point_dims(lib))}(undef, n)
  _check(Get_tensorSols(lib, sol, reinterpret(Float64, v)), :Get_tensorSols)
  return v
end

function _set_sol!(m::MmgMesh, sol::MMG5_pSol, values::AbstractVector)
  lib = m.lib
  T = _sol_type(eltype(values))
  T == MMG5_Tensor && @check eltype(values) <: SymTensorValue{num_point_dims(lib)}
  nv, _ = _get_mesh_size(lib, _ptr(m))
  @check length(values) == nv "Expected one value per vertex ($nv), got $(length(values))"
  _check(Set_solSize(lib, _ptr(m), sol, MMG5_Vertex, nv, T), :Set_solSize)
  v = convert(Vector{T == MMG5_Scalar ? Float64 : _tensor_type(num_point_dims(lib))}, values)
  _check(_set_sols!(lib, sol, v), :Set_sols)
  return m
end

function _get_sol(m::MmgMesh, sol::MMG5_pSol)
  lib = m.lib
  typ_entity, n, typ_sol = Ref{Cint}(0), Ref{MMG5_int}(0), Ref{Cint}(0)
  _check(Get_solSize(lib, _ptr(m), sol, typ_entity, n, typ_sol), :Get_solSize)
  iszero(n[]) && return nothing
  @notimplementedif typ_sol[] ∉ (MMG5_Scalar, MMG5_Tensor) "Only scalar and tensor solutions are supported"
  return _get_sols(lib, sol, Val(UInt32(typ_sol[])), n[])
end

"""
    set_metric!(m::MmgMesh, values::AbstractVector)

Set the target metric at the vertices of `m`. Real `values` give an isotropic
metric (the target edge size at each vertex). `SymTensorValue` values give an
anisotropic one.
"""
set_metric!(m::MmgMesh, values::AbstractVector) = _set_sol!(m, m.met[], values)

"""
    get_metric(m::MmgMesh) -> Union{Nothing,Vector}

The metric at the vertices of `m`, or `nothing` if no metric is set. After
remeshing, this is the metric MMG interpolated onto the new mesh.
"""
get_metric(m::MmgMesh) = _get_sol(m, m.met[])

"""
    set_levelset!(m::MmgMesh, values::AbstractVector{<:Real})

Set the level-set function at the vertices of `m`, to be discretized by [`mmgls!`](@ref).
"""
set_levelset!(m::MmgMesh, values::AbstractVector{<:Real}) = _set_sol!(m, m.ls[], values)

"""
    get_levelset(m::MmgMesh) -> Union{Nothing,Vector{Float64}}
"""
get_levelset(m::MmgMesh) = _get_sol(m, m.ls[])

# Running MMG

_mmglib(::MMG2D, mesh, met) = MMG2D_mmg2dlib(mesh, met)
_mmglib(::MMG3D, mesh, met) = MMG3D_mmg3dlib(mesh, met)
_mmglib(::MMGS, mesh, met) = MMGS_mmgslib(mesh, met)

_mmgls(::MMG2D, mesh, ls, met) = MMG2D_mmg2dls(mesh, ls, met)
_mmgls(::MMG3D, mesh, ls, met) = MMG3D_mmg3dls(mesh, ls, met)
_mmgls(::MMGS, mesh, ls, met) = MMGS_mmgsls(mesh, ls, met)

function _check_status(status::Integer, fname)
  if status == MMG5_LOWFAILURE
    @warn "MMG `$fname` returned MMG5_LOWFAILURE: the mesh is conforming but may not satisfy the requested metric"
  elseif status != MMG5_SUCCESS
    error("MMG `$fname` failed (status $status). Re-run with `verbose=1` (or higher) for details.")
  end
  return status
end

"""
    mmglib!(m::MmgMesh) -> status

Remesh `m` in place following its metric (if any) and parameters. This calls
`mmg2dlib`, `mmg3dlib` or `mmgslib`. Errors on `MMG5_STRONGFAILURE` and warns on
`MMG5_LOWFAILURE`.
"""
mmglib!(m::MmgMesh) = _check_status(_mmglib(m.lib, _ptr(m), m.met[]), :mmglib)

"""
    mmgls!(m::MmgMesh) -> status

Discretize the zero level set of `m` (see [`set_levelset!`](@ref)) in the mesh
and remesh it. This calls `mmg2dls`, `mmg3dls` or `mmgsls`.
"""
function mmgls!(m::MmgMesh)
  @check !isnothing(get_levelset(m)) "No level set: call set_levelset! first"
  set_parameter!(m, :iso, 1)
  _check_status(_mmgls(m.lib, _ptr(m), m.ls[], m.met[]), :mmgls)
end

# Medit (.mesh/.meshb) and .sol files, read and written by MMG itself

"""
    load_mesh!(m::MmgMesh, filename)

Read a Medit mesh (`.mesh` ASCII or `.meshb` binary) into `m`.
"""
function load_mesh!(m::MmgMesh, filename::AbstractString)
  isfile(filename) || error("Mesh file not found: $filename")
  _check(loadMesh(m.lib, _ptr(m), filename), :loadMesh)
  return m
end

"""
    save_mesh(m::MmgMesh, filename)

Write `m` to a Medit mesh file. The format (`.mesh` or `.meshb`) follows the extension.
"""
save_mesh(m::MmgMesh, filename::AbstractString) = (_check(saveMesh(m.lib, _ptr(m), filename), :saveMesh); filename)

"""
    load_metric!(m::MmgMesh, filename)
    save_metric(m::MmgMesh, filename)

Read or write the metric of `m` from or to a Medit `.sol` file.
"""
load_metric!(m::MmgMesh, filename::AbstractString) = (_check(loadSol(m.lib, _ptr(m), m.met[], filename), :loadSol); m)
save_metric(m::MmgMesh, filename::AbstractString) = (_check(saveSol(m.lib, _ptr(m), m.met[], filename), :saveSol); filename)

"""
    load_levelset!(m::MmgMesh, filename)
    save_levelset(m::MmgMesh, filename)

Read or write the level set of `m` from or to a Medit `.sol` file.
"""
load_levelset!(m::MmgMesh, filename::AbstractString) = (_check(loadSol(m.lib, _ptr(m), m.ls[], filename), :loadSol); m)
save_levelset(m::MmgMesh, filename::AbstractString) = (_check(saveSol(m.lib, _ptr(m), m.ls[], filename), :saveSol); filename)

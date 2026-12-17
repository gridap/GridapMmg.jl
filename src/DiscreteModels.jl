
# Conversion between Gridap discrete models and MMG meshes, and Medit file I/O.

# Gridap -> MMG

"""
    MeshData(model::DiscreteModel[, ents::Entities]) -> MeshData

The MMG representation of a simplicial `model`. Vertices and cells are those
of the model's grid topology, and references are face entities (see `Entities.jl`).
Pass the same `ents` to convert the result back, as it holds the junctions
created here.
High-order geometry is dropped: only the vertices are kept.
"""
function MeshData(
  model::DiscreteModel{Dc,Dp},
  ents::Entities=Entities(get_face_labeling(model)),
  labels::FaceLabeling=get_face_labeling(model)
) where {Dc,Dp}
  topo = get_grid_topology(model)
  _check_simplicial(topo)

  refs = mmg_references(topo, labels, ents)

  coords = convert(Vector{Point{Dp,Float64}}, collect1d(get_vertex_coordinates(topo)))
  vertex_is_corner = map(r -> is_mmg_face(ents, 0, Dc, r), refs[1])
  vertex_refs = map((r, c) -> c ? MMG5_int(r) : zero(MMG5_int), refs[1], vertex_is_corner)

  face_vertices = Vector{Matrix{MMG5_int}}(undef, Dc)
  face_refs = Vector{Vector{MMG5_int}}(undef, Dc)
  for d in 1:Dc
    dfaces = findall(r -> is_mmg_face(ents, d, Dc, r), refs[d+1])
    face_vertices[d] = _face_matrix(get_faces(topo, d, 0), d + 1, dfaces)
    face_refs[d] = convert(Vector{MMG5_int}, refs[d+1][dfaces])
  end
  MeshData{Dc}(coords, vertex_refs, vertex_is_corner, face_vertices, face_refs)
end

function _check_simplicial(topo::GridTopology)
  Dc = num_cell_dims(topo)
  simplex = Dc == 2 ? TRI : Dc == 3 ? TET : nothing
  if !all(==(simplex), get_polytopes(topo))
    error("MMG only handles meshes of triangles or tetrahedra. Use `simplexify(model)` to split the cells of other models into simplices.")
  end
end

# Columns: the vertices of the selected faces
function _face_matrix(face_to_vertices::Table, nv::Integer, faces::AbstractVector{<:Integer})
  data, ptrs = face_to_vertices.data, face_to_vertices.ptrs
  m = Matrix{MMG5_int}(undef, nv, length(faces))
  for (i, face) in enumerate(faces)
    @check ptrs[face+1] - ptrs[face] == nv
    for k in 1:nv
      m[k, i] = data[ptrs[face]+k-1]
    end
  end
  return m
end

MmgMesh(model::DiscreteModel; kwargs...) = MmgMesh(MeshData(model); kwargs...)

# MMG -> Gridap

"""
    MmgDiscreteModel(filename::AbstractString; library=nothing) -> UnstructuredDiscreteModel
    MmgDiscreteModel(m::MmgMesh[, ents::Entities]) -> UnstructuredDiscreteModel
    MmgDiscreteModel(data::MeshData[, ents::Entities]) -> UnstructuredDiscreteModel

Build a Gridap model from a Medit file (`.mesh`/`.meshb`), an [`MmgMesh`](@ref) or
a [`MeshData`](@ref).

MMG references become face entities. Without `ents`, which is the case for
meshes read from file, each `(dimension, reference)` pair is an entity, and a
tag named `"<facename>_<ref>"` holds it. `facename` is `vertex`, `edge`,
`facet` or `cell`. For example, the boundary edges of a 2D mesh with reference
`3` are in the tag `"facet_3"`. Only vertices that are corners or required
carry a reference.

Cells are oriented in Gridap's sense, with increasing vertex ids.
"""
MmgDiscreteModel(m::MmgMesh, ents::Entities=Entities()) = MmgDiscreteModel(MeshData(m), ents)

function MmgDiscreteModel(data::MeshData{Dc,Dp}, ents::Entities=Entities(), resolve::RefResolver=RefResolver(ents, Dc)) where {Dc,Dp}
  grid = _unstructured_grid(data)
  topo = UnstructuredGridTopology(grid, get_cell_node_ids(grid), Base.OneTo(num_vertices(data)))
  labels = face_labeling(topo, data, ents, resolve)
  UnstructuredDiscreteModel(grid, topo, labels)
end

function _unstructured_grid(data::MeshData{Dc,Dp}) where {Dc,Dp}
  coords = data.vertex_coordinates
  conn = copy(data.face_vertices[Dc])
  nc, nvc = size(conn, 2), Dc + 1
  if Dc == Dp
    # Volume mesh: sorting the vertices of each cell makes the grid Oriented
    foreach(sort!, eachcol(conn))
    orientation, facet_normal = Oriented(), nothing
  else
    # Surface mesh: keep MMG's (consistent) orientation, which defines the normals
    orientation, facet_normal = NonOriented(), _cell_normals(coords, conn)
  end
  cell_node_ids = Table(vec(conn), collect(Int32, 1:nvc:(nc*nvc+1)))
  reffe = LagrangianRefFE(Float64, Dc == 2 ? TRI : TET, 1)
  UnstructuredGrid(coords, cell_node_ids, [reffe], ones(Int8, nc), orientation, facet_normal)
end

function _cell_normals(coords::Vector{<:Point{3}}, conn::Matrix)
  normals = map(eachcol(conn)) do (a, b, c)
    n = cross(coords[b] - coords[a], coords[c] - coords[a])
    n / norm(n)
  end
  lazy_map(constant_field, normals)
end

# Medit files

"""
    read_mesh(filename; library=nothing) -> MmgMesh

Read a Medit mesh file (`.mesh` or `.meshb`) into an [`MmgMesh`](@ref). By default
the library is deduced from the file: `MMG2D` for 2D meshes, `MMG3D` for 3D
meshes with tetrahedra and `MMGS` for 3D meshes without them.
"""
function read_mesh(filename::AbstractString; library::Union{Nothing,MmgLibrary}=nothing, kwargs...)
  isfile(filename) || error("Mesh file not found: $filename")
  lib = isnothing(library) ? _detect_library(filename) : library
  load_mesh!(MmgMesh(lib; kwargs...), filename)
end

function MmgDiscreteModel(filename::AbstractString; library=nothing)
  MmgDiscreteModel(read_mesh(filename; library))
end

Gridap.Geometry.DiscreteModelFromFile(filename::AbstractString, ::Val{:mesh}) = MmgDiscreteModel(filename)
Gridap.Geometry.DiscreteModelFromFile(filename::AbstractString, ::Val{:meshb}) = MmgDiscreteModel(filename)

"""
    writemesh(model::DiscreteModel, filename; metric=nothing, levelset=nothing) -> filenames

Write `model` to a Medit mesh file (`.mesh` ASCII or `.meshb` binary, after the
extension). Face entities are written as references. The cell vertices may be
reordered, since MMG orients cells positively. If given, `metric` and
`levelset` (anything accepted by [`vertex_values`](@ref)) are written to
`<name>.sol` and `<name>.ls.sol`. Returns the names of the files written.
"""
function writemesh(model::DiscreteModel, filename::AbstractString; metric=nothing, levelset=nothing)
  m = MmgMesh(model)
  files = [save_mesh(m, filename)]
  base = first(splitext(filename))
  if !isnothing(metric)
    set_metric!(m, vertex_values(metric, model))
    push!(files, save_metric(m, base * ".sol"))
  end
  if !isnothing(levelset)
    set_levelset!(m, vertex_values(levelset, model))
    push!(files, save_levelset(m, base * ".ls.sol"))
  end
  return files
end

# The library is deduced from the dimension of the file and the presence of
# tetrahedra, read from the Medit keywords without loading the mesh.
function _detect_library(filename::AbstractString)
  D, has_tetrahedra = _medit_header(filename)
  D == 2 && return MMG2D()
  D == 3 || error("Unsupported mesh dimension $D in $filename")
  return has_tetrahedra ? MMG3D() : MMGS()
end

"""
    _medit_header(filename) -> (dimension, has_tetrahedra)
"""
function _medit_header(filename::AbstractString)
  endswith(filename, ".meshb") ? _medit_header_binary(filename) : _medit_header_ascii(filename)
end

# Keywords are words at the start of a line, followed by their value (possibly
# on the next line). Lines starting with a number are skipped without parsing.
function _medit_header_ascii(filename)
  dim, ntets, pending = 0, 0, :none
  for line in eachline(filename)
    stripped = lstrip(line)
    (isempty(stripped) || (pending === :none && !isletter(first(stripped)))) && continue
    for token in split(first(split(stripped, '#')))
      if pending === :dim
        dim, pending = parse(Int, token), :none
      elseif pending === :tets
        ntets, pending = parse(Int, token), :none
      elseif token == "Dimension"
        pending = :dim
      elseif token == "Tetrahedra"
        pending = :tets
      end
    end
    ntets > 0 && break
  end
  dim == 0 && error("No `Dimension` keyword found in $filename")
  return dim, ntets > 0
end

# libMeshb layout: Int32 code (1, gives the endianness), Int32 version, then a
# chain of keyword blocks: Int32 keyword, position of the next block (Int64 from
# version 3 on), and data. Integers in the data are Int64 in version 4.
const GMF_DIMENSION, GMF_TETRAHEDRA, GMF_END = 3, 8, 54

function _medit_header_binary(filename)
  open(filename) do io
    code = read(io, Int32)
    fix = code == 1 ? identity : code == bswap(Int32(1)) ? bswap : error("Not a Medit binary file: $filename")
    version = fix(read(io, Int32))
    readint(T) = Int(fix(read(io, T)))
    Tpos, Tint = version >= 3 ? Int64 : Int32, version >= 4 ? Int64 : Int32
    dim, ntets = 0, 0
    while !eof(io)
      keyword = readint(Int32)
      keyword == GMF_END && break
      next = readint(Tpos)
      keyword == GMF_DIMENSION && (dim = readint(Tint))
      keyword == GMF_TETRAHEDRA && (ntets = readint(Tint))
      (next == 0 || ntets > 0) && break
      seek(io, next)
    end
    dim == 0 && error("No `Dimension` keyword found in $filename")
    return dim, ntets > 0
  end
end

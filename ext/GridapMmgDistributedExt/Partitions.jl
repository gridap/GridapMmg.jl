
# GridapDistributed -> ParMmg
#
# ParMmg takes a non-overlapping partition of the cells: each rank gives its
# owned cells, and describes the interfaces with its neighbors through the
# triangles they share (face communicators), identified by their global ids.

"""
    global_entities(model::DistributedDiscreteModel) -> AbstractArray{Entities}

The `Entities` of the model, identical on all parts. An entity may have no face
in some part: its dimension is gathered from all of them.
"""
function global_entities(model::DistributedDiscreteModel)
  part_ents = map(m -> Entities(get_face_labeling(m)), local_views(model))
  part_dims = map(ents -> [(e, d) for (e, d) in ents.entity_to_dim], part_ents)
  all_dims = gather(part_dims; destination=:all)
  map(part_ents, all_dims) do ents, all_dims
    for (e, d) in all_dims.data
      ents.entity_to_dim[e] = max(d, get(ents.entity_to_dim, e, -1))
    end
    ents
  end
end

"""
    PartInput

The ParMmg input of a part: its owned cells as `MeshData`, the local ids (in
the part's model) of the vertices of `data`, and its face communicators.
"""
struct PartInput
  data::MeshData{3,3}
  vertices::Vector{Int32}
  face_comms::Vector{FaceCommunicator}
end

"""
    PartInput(model, cell_ids, facet_ids, ents, comm) -> PartInput

The ParMmg input of the local `model` of a part (with ghost cells), given the
local indices of its cells and facets. Collective on `comm`, which the parts
use to agree on junctions (see `GridapMmg.mmg_references`).
"""
function PartInput(model::DiscreteModel{3,3}, cell_ids, facet_ids, ents::Entities, comm::MPI.Comm)
  topo = get_grid_topology(model)
  labels = get_face_labeling(model)
  GridapMmg._check_simplicial(topo)
  Dc = 3

  owned_cells = collect(Int32, own_to_local(cell_ids))
  cell_is_owned = falses(num_cells(model))
  cell_is_owned[owned_cells] .= true

  # Vertices of the owned cells, renumbered
  cell_to_vertices = get_faces(topo, Dc, 0)
  vertex_is_used = falses(num_vertices(topo))
  for cell in owned_cells, v in cell_to_vertices[cell]
    vertex_is_used[v] = true
  end
  vertices = findall(vertex_is_used)
  new_vertex = zeros(MMG5_int, length(vertex_is_used))
  new_vertex[vertices] .= 1:length(vertices)

  # Faces of owned cells see all the cells around them (ghosts included): their
  # references are the same in all the parts that share them
  refs = mmg_references(topo, labels, ents, keys -> _allunion(keys, comm))

  coords = convert(Vector{Point{3,Float64}}, get_vertex_coordinates(topo)[vertices])
  vertex_to_ref = refs[1][vertices]
  vertex_is_corner = map(r -> is_mmg_face(ents, 0, Dc, r), vertex_to_ref)
  vertex_refs = map((r, c) -> c ? MMG5_int(r) : zero(MMG5_int), vertex_to_ref, vertex_is_corner)

  # Edges and triangles of the owned cells with their own entity, and facets
  # on the interfaces between parts
  face_vertices = Vector{Matrix{MMG5_int}}(undef, Dc)
  face_refs = Vector{Vector{MMG5_int}}(undef, Dc)
  facet_neighbor = _facet_neighbors(topo, cell_is_owned, local_to_owner(cell_ids))
  face_comms = FaceCommunicator[]
  for d in 1:Dc-1
    dface_to_ref = refs[d+1]
    has_ref(f) = is_mmg_face(ents, d, Dc, dface_to_ref[f])
    is_interface(f) = d == Dc - 1 && !iszero(facet_neighbor[f])
    is_selected = _faces_of(topo, owned_cells, d)
    dfaces = findall(f -> is_selected[f] && (has_ref(f) || is_interface(f)), eachindex(is_selected))
    face_vertices[d] = _renumber!(GridapMmg._face_matrix(get_faces(topo, d, 0), d + 1, dfaces), new_vertex)
    # Interface facets without their own entity have no reference
    face_refs[d] = map(f -> has_ref(f) ? MMG5_int(dface_to_ref[f]) : zero(MMG5_int), dfaces)
    if d == Dc - 1
      face_comms = _face_communicators(dfaces, facet_neighbor, local_to_global(facet_ids))
    end
  end
  face_vertices[Dc] = _renumber!(GridapMmg._face_matrix(cell_to_vertices, Dc + 1, owned_cells), new_vertex)
  face_refs[Dc] = convert(Vector{MMG5_int}, get_face_entity(labels, Dc)[owned_cells])

  data = MeshData{Dc}(coords, vertex_refs, vertex_is_corner, face_vertices, face_refs)
  PartInput(data, vertices, face_comms)
end

_renumber!(m::Matrix, new_ids) = map!(i -> new_ids[i], m, m)

# Mask of the d-faces of the given cells
function _faces_of(topo, cells, d)
  cell_to_faces = get_faces(topo, num_cell_dims(topo), d)
  mask = falses(num_faces(topo, d))
  for cell in cells, f in cell_to_faces[cell]
    mask[f] = true
  end
  return mask
end

# For each facet between an owned and a ghost cell, the part owning the ghost
# cell. Zero for the other facets.
function _facet_neighbors(topo, cell_is_owned, cell_to_owner)
  Dc = num_cell_dims(topo)
  facet_to_cells = get_faces(topo, Dc - 1, Dc)
  map(facet_to_cells) do cells
    length(cells) == 2 || return zero(Int32)
    a, b = cells
    cell_is_owned[a] == cell_is_owned[b] && return zero(Int32)
    Int32(cell_to_owner[cell_is_owned[a] ? b : a])
  end
end

# Positions (in the triangle list) of the interface facets grouped by neighbor,
# sorted by global id on both sides
function _face_communicators(facets, facet_neighbor, facet_to_gid)
  by_neighbor = Dict{Int32,Vector{Tuple{Cint,Cint}}}()
  for (pos, f) in enumerate(facets)
    nb = facet_neighbor[f]
    iszero(nb) && continue
    push!(get!(by_neighbor, nb, Tuple{Cint,Cint}[]), (Cint(pos), Cint(facet_to_gid[f])))
  end
  map(sort!(collect(keys(by_neighbor)))) do nb
    items = sort!(by_neighbor[nb]; by=last)
    FaceCommunicator(Cint(nb - 1), first.(items), last.(items))
  end
end

# Union of the junction keys `(entity, references around)` of all the ranks
function _allunion(keys::AbstractVector{Tuple{Int32,Vector{Int32}}}, comm::MPI.Comm)
  flat = Int32[]
  for (e, refs) in keys
    push!(flat, e, length(refs))
    append!(flat, refs)
  end
  counts = MPI.Allgather(Cint(length(flat)), comm)
  all_flat = Vector{Int32}(undef, sum(counts))
  MPI.Allgatherv!(flat, MPI.VBuffer(all_flat, counts), comm)
  union = Set{Tuple{Int32,Vector{Int32}}}()
  i = 1
  while i <= length(all_flat)
    e, n = all_flat[i], all_flat[i+1]
    push!(union, (e, all_flat[i+2:i+1+n]))
    i += 2 + n
  end
  return collect(union)
end

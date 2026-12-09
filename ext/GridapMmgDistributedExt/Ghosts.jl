
# ParMmg -> GridapDistributed
#
# ParMmg returns a non-overlapping partition: each rank owns its cells, and
# knows the vertices it shares with each neighbor (node communicators) and the
# global ids of its vertices. GridapDistributed needs, in addition, a layer of
# ghost cells: all the cells that share a vertex with an owned cell (as in
# `GridapDistributed.compute_cell_graph`).
#
# The cells of a part that share a vertex with a neighbor are exactly the ghost
# cells of that neighbor, so each part sends them, together with their
# vertices and labeled faces, to every neighbor in one exchange.
#
# Vertices are numbered locally by increasing global id. Gridap orients
# simplices by sorting their vertices, so this makes the orientation of every
# face the same in all the parts that see it.

"""
    PartOutput

The ParMmg output of a part: its owned cells as `MeshData`, the global ids of
its vertices, and the vertices it shares with each neighbor part.
"""
struct PartOutput
  data::MeshData{3,3}
  vertex_gids::Vector{Int}
  neighbors::Vector{Int32}
  shared_vertices::Vector{Vector{Int32}}
end

function PartOutput(pm::ParMesh)
  data = MeshData(pm)
  gids, _ = vertex_global_ids(pm)
  comms = node_communicators(pm)
  PartOutput(data, gids, Int32[rank + 1 for (rank, _) in comms], Vector{Int32}[nodes for (_, nodes) in comms])
end

"""
    distributed_model(ranks, outputs, ents) -> GenericDistributedDiscreteModel

Assemble the distributed model of the remeshed parts. `ents` are the
`Entities` of the input model, identical on all parts.
"""
function distributed_model(ranks, outputs::AbstractArray{PartOutput}, ents)
  # Global cell ids: the owned cells of each part, in order
  n_own = map(o -> num_cells(o.data), outputs)
  first_gid = scan(+, n_own; type=:exclusive, init=0)
  n_cells = reduction(+, n_own; destination=:all, init=0)

  graph = ExchangeGraph(map(o -> o.neighbors, outputs); symmetric=true)
  ints, floats = map(_ghost_messages, outputs, first_gid) |> tuple_of_arrays
  rcv_ints = fetch(exchange(ints, graph))
  rcv_floats = fetch(exchange(floats, graph))

  datas, cell_gids, cell_owners = map(_add_ghosts, ranks, outputs, first_gid, rcv_ints, rcv_floats, graph.rcv) |> tuple_of_arrays

  # Same new entities in all parts
  resolvers = map((ents, data) -> RefResolver(deepcopy(ents), 3), ents, datas)
  all_pairs = gather(map(new_refs, resolvers, datas); destination=:all)
  map((r, pairs) -> register_refs!(r, sort!(unique(pairs.data))), resolvers, all_pairs)

  models = map((data, r) -> MmgDiscreteModel(data, r.ents, r), datas, resolvers)
  indices = map(ranks, n_cells, cell_gids, cell_owners) do rank, n, gids, owners
    LocalIndices(n, rank, gids, owners)
  end
  assembly_neighbors(indices; symmetric=true)
  model = GenericDistributedDiscreteModel(models, PRange(indices))
  _make_labels_consistent!(model)
  return model
end

# The messages for every neighbor: the cells sharing a vertex with it, their
# vertices, and the triangles and edges with a reference among them.
#   Int:   [nc, (gid, 4 vertex gids, ref) * nc,
#           nv, (gid, ref, is_corner) * nv,
#           nt, (3 vertex gids, ref) * nt,
#           ne, (2 vertex gids, ref) * ne]
#   Float: [(x, y, z) * nv]
function _ghost_messages(o::PartOutput, first_gid)
  data = o.data
  tets = data.face_vertices[3]
  vertex_to_cells = _vertex_to_cells(tets, num_vertices(data))
  ints, floats = Vector{Int}[], Vector{Float64}[]
  for shared in o.shared_vertices
    cells = sort!(unique(reduce(vcat, (vertex_to_cells[v] for v in shared); init=Int32[])))
    is_sent = falses(num_vertices(data))
    for c in cells, v in view(tets, :, c)
      is_sent[v] = true
    end
    vertices = findall(is_sent)
    msg = Int[length(cells)]
    for c in cells
      push!(msg, first_gid + c)
      foreach(v -> push!(msg, o.vertex_gids[v]), view(tets, :, c))
      push!(msg, data.face_refs[3][c])
    end
    push!(msg, length(vertices))
    for v in vertices
      push!(msg, o.vertex_gids[v], data.vertex_refs[v], data.vertex_is_corner[v])
    end
    for d in (2, 1)
      faces = [f for f in axes(data.face_vertices[d], 2) if !iszero(data.face_refs[d][f]) && all(v -> is_sent[v], view(data.face_vertices[d], :, f))]
      push!(msg, length(faces))
      for f in faces
        foreach(v -> push!(msg, o.vertex_gids[v]), view(data.face_vertices[d], :, f))
        push!(msg, data.face_refs[d][f])
      end
    end
    push!(ints, msg)
    push!(floats, collect(reinterpret(Float64, data.vertex_coordinates[vertices])))
  end
  return JaggedArray(ints), JaggedArray(floats)
end

function _vertex_to_cells(tets::Matrix, nv::Integer)
  vertex_to_cells = [Int32[] for _ in 1:nv]
  for c in axes(tets, 2), v in view(tets, :, c)
    push!(vertex_to_cells[v], c)
  end
  return vertex_to_cells
end

# Local mesh with ghost cells. Returns the MeshData, and the global ids and
# owners of its cells.
function _add_ghosts(rank, o::PartOutput, first_gid, rcv_ints, rcv_floats, senders)
  data = o.data
  # Vertices: local ones, then new ones, finally sorted by global id
  vertex_gids = copy(o.vertex_gids)
  gid_to_vertex = Dict(g => Int32(v) for (v, g) in enumerate(vertex_gids))
  coords = copy(data.vertex_coordinates)
  vertex_refs = copy(data.vertex_refs)
  vertex_is_corner = copy(data.vertex_is_corner)

  # Cells and faces, with their vertices as global ids: local ones first
  cell_vertex_gids = vertex_gids[vec(data.face_vertices[3])]
  cell_refs = copy(data.face_refs[3])
  cell_gids = collect(first_gid .+ (1:num_cells(data)))
  cell_owners = fill(Int32(rank), num_cells(data))
  face_gids = (vertex_gids[vec(data.face_vertices[2])], vertex_gids[vec(data.face_vertices[1])])  # triangles, edges
  face_refs = (copy(data.face_refs[2]), copy(data.face_refs[1]))

  for (msg, xyz, sender) in zip(rcv_ints, rcv_floats, senders)
    i = 1
    take() = (i += 1; msg[i-1])
    for _ in 1:take()
      push!(cell_gids, take())
      for _ in 1:4
        push!(cell_vertex_gids, take())
      end
      push!(cell_refs, take())
      push!(cell_owners, sender)
    end
    for k in 1:take()
      gid, ref, is_corner = take(), take(), take()
      haskey(gid_to_vertex, gid) && continue
      push!(vertex_gids, gid)
      gid_to_vertex[gid] = length(vertex_gids)
      push!(coords, Point(xyz[3k-2], xyz[3k-1], xyz[3k]))
      push!(vertex_refs, ref)
      push!(vertex_is_corner, is_corner == 1)
    end
    for (k, nv) in ((1, 3), (2, 2))
      for _ in 1:take()
        for _ in 1:nv
          push!(face_gids[k], take())
        end
        push!(face_refs[k], take())
      end
    end
  end

  # Number the vertices by increasing global id
  perm = sortperm(vertex_gids)
  gid_to_new = Dict(g => Int32(v) for (v, g) in enumerate(vertex_gids[perm]))
  to_local(gids, n) = reshape(MMG5_int[gid_to_new[g] for g in gids], n, :)
  triangles, tri_refs = _unique_faces(to_local(face_gids[1], 3), face_refs[1])
  edges, edge_refs = _unique_faces(to_local(face_gids[2], 2), face_refs[2])
  tets = to_local(cell_vertex_gids, 4)

  local_data = MeshData{3}(coords[perm], vertex_refs[perm], vertex_is_corner[perm], [edges, triangles, tets], [edge_refs, tri_refs, cell_refs])
  return local_data, cell_gids, cell_owners
end

# Remove the faces received several times
function _unique_faces(faces::Matrix, refs::Vector)
  seen = Set{Vector{MMG5_int}}()
  keep = falses(size(faces, 2))
  for (k, f) in enumerate(eachcol(faces))
    key = sort(f)
    key in seen && continue
    push!(seen, key)
    keep[k] = true
  end
  return faces[:, keep], refs[keep]
end

# Faces only seen through ghost cells may lack part of their neighborhood, which
# can change the entity they inherit. Their owners see all the cells around
# them: take the entities from the owners.
function _make_labels_consistent!(model)
  for d in 0:num_cell_dims(model)-1
    gids = get_face_gids(model, d)
    entities = map(m -> get_face_entity(get_face_labeling(m), d), local_views(model))
    wait(consistent!(PVector(entities, partition(gids))))
  end
  return model
end


# Translation between Gridap face labelings and MMG references.
#
# Gridap labels every d-face of a model with an *entity* (an integer shared by
# all the faces of one geometric entity: a corner, a side, the interior, ...),
# and groups entities into named *tags*. MMG labels vertices, edges, triangles
# and tetrahedra with *references*, which it preserves when remeshing.
#
# The translation is the identity: the MMG reference of a face is its Gridap
# entity. Going to MMG, a d-face is handed over only if its entity is
# d-dimensional (i.e. the face is not interior to a higher-dimensional entity):
# corners, ridges, boundary/interface facets and all cells. Coming back, the
# faces MMG returns recover their entity from their reference, and the
# remaining faces *inherit* it from the (d+1)-faces around them: the entity of
# lowest dimension, then of lowest id (see `inherited_entity`).
#
# Inheritance fails where entities meet. For instance, the edges where an
# internal surface meets the boundary belong to a boundary entity, but they are
# surrounded by boundary and internal facets alike. Such faces are handed over
# too, with the reference of a *junction*: an auxiliary d-dimensional entity
# that stands for their original entity. Coming back, junctions are replaced by
# the entities they stand for.

const UNSET = Int32(0)

"""
    struct Entities

The geometric entities that MMG references stand for, together with the tags
grouping them (as in a `FaceLabeling`).

- `entity_to_dim::Dict{Int32,Int}`: dimension of each known entity. MMG faces
  whose reference is unknown become new entities when converting back to Gridap.
- `tag_to_entities::Vector{Vector{Int32}}`, `tag_to_name::Vector{String}`: tags.
- `junction_to_entity::Dict{Int32,Int32}`: the entity each junction stands for.

    Entities()
    Entities(labels::FaceLabeling)

The empty constructor is used for meshes that do not come from Gridap, e.g. read
from file. Every `(dimension, reference)` pair then becomes an entity.
"""
struct Entities
  entity_to_dim::Dict{Int32,Int}
  tag_to_entities::Vector{Vector{Int32}}
  tag_to_name::Vector{String}
  junction_to_entity::Dict{Int32,Int32}
end

Entities() = Entities(Dict{Int32,Int}(), Vector{Int32}[], String[], Dict{Int32,Int32}())

function Entities(labels::FaceLabeling)
  entity_to_dim = Dict{Int32,Int}()
  # Increasing d: an entity present in several dimensions keeps the largest one
  for d in 0:num_dims(labels), e in unique(get_face_entity(labels, d))
    entity_to_dim[e] = d
  end
  Entities(entity_to_dim, deepcopy(labels.tag_to_entities), copy(labels.tag_to_name), Dict{Int32,Int32}())
end

entity_dim(ents::Entities, e::Integer) = get(ents.entity_to_dim, Int32(e), -1)
max_entity(ents::Entities) = maximum(keys(ents.entity_to_dim); init=UNSET)

"""
    add_entity!(ents::Entities, d, tags...) -> entity

Register a new `d`-dimensional entity (with a fresh id) and add it to the given
tags, which are created if needed. Returns the new entity id.
"""
function add_entity!(ents::Entities, d::Integer, tags::AbstractString...)
  e = max_entity(ents) + Int32(1)
  ents.entity_to_dim[e] = d
  for name in tags
    tag = findfirst(==(name), ents.tag_to_name)
    if isnothing(tag)
      push!(ents.tag_to_name, name)
      push!(ents.tag_to_entities, Int32[e])
    elseif !(e in ents.tag_to_entities[tag])
      push!(ents.tag_to_entities[tag], e)
    end
  end
  return e
end

"""
    inherited_entity(ents::Entities, entities) -> entity

The entity a face without reference inherits from the `entities` of the
(d+1)-faces around it: the one of lowest dimension, then of lowest id. `UNSET`
if there is none.
"""
function inherited_entity(ents::Entities, entities)
  best, best_dim = UNSET, typemax(Int)
  for e in entities
    e == UNSET && continue
    d = entity_dim(ents, e)
    if d < best_dim || (d == best_dim && e < best)
      best, best_dim = e, d
    end
  end
  return best
end

original_entity(ents::Entities, e::Integer) = get(ents.junction_to_entity, Int32(e), Int32(e))

face_name(d::Integer, Dc::Integer) = d == 0 ? "vertex" : d == Dc ? "cell" : d == Dc - 1 ? "facet" : "edge"

# Gridap -> MMG

"""
    is_mmg_face(ents::Entities, d, entity) -> Bool

Whether a `d`-face with the given entity must be handed over to MMG: either
it is a cell, or its entity is `d`-dimensional.
"""
is_mmg_face(ents::Entities, d::Integer, Dc::Integer, e::Integer) = d == Dc || entity_dim(ents, e) == d

"""
    mmg_references(topo::GridTopology, labels::FaceLabeling, ents::Entities[, agree]) -> d_to_dface_to_ref

The MMG reference of every face. The faces to hand over to MMG are those whose
reference is `d`-dimensional (`is_mmg_face`): faces with a `d`-dimensional
entity, and junctions.

The other faces will inherit their entity back (`inherited_entity`). This
function predicts it, dimension by dimension, and stores the prediction as
their reference:
- If the prediction is their entity, nothing to do.
- If it is an entity of lower dimension, it is accepted: the face lies on that
  entity, but was labeled with a larger one around it. This is common when
  tags are added to facets only, e.g. the edges inside a tagged internal
  surface keep the `interior` entity.
- Otherwise, the face becomes a junction for its entity (see the top of this file).

Junctions are identified by the face dimension, the entity they stand for and
the references of the (d+1)-faces around them, and numbered in sorted order.
Distributed meshes must agree on them: `agree(keys)` returns the union of
`keys` over all the parts (by default, `keys`). New junctions are added to `ents`.
"""
function mmg_references(topo::GridTopology, labels::FaceLabeling, ents::Entities, agree=identity)
  Dc = num_cell_dims(topo)
  refs = [copy(get_face_entity(labels, d)) for d in 0:Dc]
  for d in Dc-1:-1:0
    dface_to_ufaces = get_faces(topo, d, d + 1)
    dface_to_ref, uface_to_ref = refs[d+1], refs[d+2]
    cache = array_cache(dface_to_ufaces)
    ufaces(f) = getindex!(cache, dface_to_ufaces, f)
    junction_faces = Int[]
    for f in eachindex(dface_to_ref)
      e = dface_to_ref[f]
      entity_dim(ents, e) == d && continue
      isempty(ufaces(f)) && continue
      inherited = inherited_entity(ents, view(uface_to_ref, ufaces(f)))
      original_entity(ents, inherited) == e && continue
      if entity_dim(ents, e) > entity_dim(ents, original_entity(ents, inherited))
        dface_to_ref[f] = inherited
      else
        push!(junction_faces, f)
      end
    end
    key(f) = (Int32(dface_to_ref[f]), sort!(unique(uface_to_ref[ufaces(f)])))
    keys = sort!(collect(agree(unique(key.(junction_faces)))))
    key_to_junction = Dict(k => add_junction!(ents, d, first(k)) for k in keys)
    for f in junction_faces
      dface_to_ref[f] = key_to_junction[key(f)]
    end
  end
  return refs
end

function add_junction!(ents::Entities, d::Integer, e::Integer)
  j = max_entity(ents) + Int32(1)
  ents.entity_to_dim[j] = d
  ents.junction_to_entity[j] = e
  return j
end

# MMG -> Gridap

"""
    RefResolver(ents::Entities, Dc)

Maps the `(d, ref)` pairs of an MMG mesh to Gridap entities:
- `ref` is a known `d`-dimensional entity: that entity.
- `ref` is a known entity of higher dimension, or `ref == 0` (no reference) for
  `d < Dc`: `UNSET`. The face inherits its entity from the faces around it.
- Otherwise, a new entity, added to the tag `"<facename>_<ref>"`, e.g. `"facet_3"`.

References are only matched against the entities known when the resolver is
created. New entity ids live in the same integer range as references, and must
not be mistaken for them.

New entities are numbered in order of appearance. When several meshes must
agree on them (e.g. the parts of a distributed mesh), register the pairs
beforehand, in the same order, with [`register_refs!`](@ref).
"""
struct RefResolver
  ents::Entities
  known_dims::Dict{Int32,Int}
  Dc::Int
  new_entities::Dict{Tuple{Int,Int32},Int32}
end

RefResolver(ents::Entities, Dc::Integer) = RefResolver(ents, copy(ents.entity_to_dim), Dc, Dict{Tuple{Int,Int32},Int32}())

function (r::RefResolver)(d::Integer, ref::Integer)
  is_new_ref(r, d, ref) || return _known_entity(r, d, ref)
  get!(r.new_entities, (d, Int32(ref))) do
    add_entity!(r.ents, d, "$(face_name(d, r.Dc))_$(ref)")
  end
end

_known_entity(r::RefResolver, d, ref) = get(r.known_dims, Int32(ref), -1) == d ? Int32(ref) : UNSET

"""
    is_new_ref(r::RefResolver, d, ref) -> Bool

Whether the `d`-dimensional reference `ref` stands for a new entity.
"""
function is_new_ref(r::RefResolver, d::Integer, ref::Integer)
  dim = get(r.known_dims, Int32(ref), -1)
  !(dim >= d || (iszero(ref) && d < r.Dc))
end

"""
    new_refs(r::RefResolver, data::MeshData) -> Vector{Tuple{Int,Int32}}

The sorted `(d, ref)` pairs of `data` that stand for new entities.
"""
function new_refs(r::RefResolver, data::MeshData{Dc}) where Dc
  pairs = Set{Tuple{Int,Int32}}()
  for (v, ref) in enumerate(data.vertex_refs)
    data.vertex_is_corner[v] && is_new_ref(r, 0, ref) && push!(pairs, (0, Int32(ref)))
  end
  for d in 1:Dc, ref in data.face_refs[d]
    is_new_ref(r, d, ref) && push!(pairs, (d, Int32(ref)))
  end
  return sort!(collect(pairs))
end

"""
    register_refs!(r::RefResolver, pairs) -> r

Create the new entities of the `(d, ref)` pairs, in the given order.
"""
function register_refs!(r::RefResolver, pairs)
  foreach(((d, ref),) -> is_new_ref(r, d, ref) && r(d, ref), pairs)
  return r
end

"""
    face_labeling(topo::GridTopology, data::MeshData, ents::Entities[, resolve::RefResolver]) -> FaceLabeling

Build the face labeling of a model created from the MMG mesh `data`. `topo`
is its topology, with the same vertex and cell numbering as `data`. `ents` is
updated with the entities that are new.
"""
function face_labeling(topo::GridTopology, data::MeshData{Dc}, ents::Entities, resolve::RefResolver=RefResolver(ents, Dc)) where Dc
  @check resolve.ents === ents
  d_to_dface_to_entity = [fill(UNSET, num_faces(topo, d)) for d in 0:Dc]

  # Cells: same numbering in MMG and Gridap
  cell_to_entity = d_to_dface_to_entity[Dc+1]
  for (cell, ref) in enumerate(data.face_refs[Dc])
    cell_to_entity[cell] = resolve(Dc, ref)
  end

  # Vertices: same numbering. Only the corners carry a meaningful reference.
  vertex_to_entity = d_to_dface_to_entity[1]
  for (v, ref) in enumerate(data.vertex_refs)
    data.vertex_is_corner[v] && (vertex_to_entity[v] = resolve(0, ref))
  end

  # Edges/facets: locate the MMG faces in the Gridap topology
  for d in 1:Dc-1
    mmgface_to_face = _find_faces(topo, d, data.face_vertices[d])
    dface_to_entity = d_to_dface_to_entity[d+1]
    for (mmgface, ref) in enumerate(data.face_refs[d])
      face, entity = mmgface_to_face[mmgface], resolve(d, ref)
      (face == UNSET || entity == UNSET) && continue
      dface_to_entity[face] = entity
    end
  end

  _propagate_entities!(d_to_dface_to_entity, topo, ents)
  for dface_to_entity in d_to_dface_to_entity
    map!(e -> original_entity(ents, e), dface_to_entity, dface_to_entity)
  end
  FaceLabeling(d_to_dface_to_entity, ents.tag_to_entities, ents.tag_to_name)
end

# Ids of the d-faces of `topo` with the vertices in the columns of `face_vertices`
function _find_faces(topo::GridTopology, d::Integer, face_vertices::Matrix{<:Integer})
  n = size(face_vertices, 2)
  ptrs = collect(Int32, 1:(d+1):(n*(d+1)+1))
  table = Table(vec(face_vertices), ptrs)
  lface_to_lvertices = [[collect(1:d+1)]]
  find_cell_to_faces(table, lface_to_lvertices, ones(Int8, n), get_faces(topo, 0, d)).data
end

# Unlabeled d-faces inherit their entity from the (d+1)-faces around them,
# which are already labeled: cells always are, and lower dimensions go after.
function _propagate_entities!(d_to_dface_to_entity, topo::GridTopology, ents::Entities)
  Dc = num_cell_dims(topo)
  for d in Dc-1:-1:0
    dface_to_entity, uface_to_entity = d_to_dface_to_entity[d+1], d_to_dface_to_entity[d+2]
    any(==(UNSET), dface_to_entity) || continue
    dface_to_ufaces = get_faces(topo, d, d + 1)
    cache = array_cache(dface_to_ufaces)
    for dface in eachindex(dface_to_entity)
      dface_to_entity[dface] == UNSET || continue
      ufaces = getindex!(cache, dface_to_ufaces, dface)
      dface_to_entity[dface] = inherited_entity(ents, view(uface_to_entity, ufaces))
    end
  end
  return d_to_dface_to_entity
end

"""
    delete_label(labels::FaceLabeling, tags) -> FaceLabeling

Return a new `FaceLabeling` with the given `tags` removed.

Entities that were associated only with the removed tag(s) (and are not
referenced by any remaining tag) are unset (`UNSET`) in `d_to_dface_to_entity`.
Entities shared with remaining tags are kept, and existing entity IDs of
remaining entities are preserved.
"""
function delete_label(labels::FaceLabeling, tags)
  _tags = _prepare_tags(labels, tags)
  tags_to_remove = Set{Int}(_tags)

  entities_in_removed = Set{Int32}()
  for tag in tags_to_remove
    for entity in labels.tag_to_entities[tag]
      push!(entities_in_removed, entity)
    end
  end

  tag_to_entities = Vector{Int32}[]
  tag_to_name = String[]
  entities_in_remaining = Set{Int32}()
  for (tag, name) in enumerate(labels.tag_to_name)
    if !(tag in tags_to_remove)
      entities = copy(labels.tag_to_entities[tag])
      push!(tag_to_entities, entities)
      push!(tag_to_name, name)
      for entity in entities
        push!(entities_in_remaining, entity)
      end
    end
  end

  entities_to_remove = setdiff!(entities_in_removed, entities_in_remaining)

  d_to_dface_to_entity = Vector{Int32}[
    Int32[e in entities_to_remove ? Int32(UNSET) : e for e in dface_to_entity]
    for dface_to_entity in labels.d_to_dface_to_entity
  ]

  FaceLabeling(d_to_dface_to_entity, tag_to_entities, tag_to_name)
end

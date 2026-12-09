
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
# remaining faces inherit it from the faces around them.

const UNSET = Int32(0)

"""
    struct Entities

The geometric entities that MMG references stand for, together with the tags
grouping them (as in a `FaceLabeling`).

- `entity_to_dim::Dict{Int32,Int}`: dimension of each known entity. MMG faces
  whose reference is unknown become new entities when converting back to Gridap.
- `tag_to_entities::Vector{Vector{Int32}}`, `tag_to_name::Vector{String}`: tags.

    Entities()
    Entities(labels::FaceLabeling)

The empty constructor is used for meshes that do not come from Gridap, e.g. read
from file. Every `(dimension, reference)` pair then becomes an entity.
"""
struct Entities
  entity_to_dim::Dict{Int32,Int}
  tag_to_entities::Vector{Vector{Int32}}
  tag_to_name::Vector{String}
end

Entities() = Entities(Dict{Int32,Int}(), Vector{Int32}[], String[])

function Entities(labels::FaceLabeling)
  entity_to_dim = Dict{Int32,Int}()
  # Increasing d: an entity present in several dimensions keeps the largest one
  for d in 0:num_dims(labels), e in unique(get_face_entity(labels, d))
    entity_to_dim[e] = d
  end
  Entities(entity_to_dim, deepcopy(labels.tag_to_entities), copy(labels.tag_to_name))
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
    else
      push!(ents.tag_to_entities[tag], e)
    end
  end
  return e
end

face_name(d::Integer, Dc::Integer) = d == 0 ? "vertex" : d == Dc ? "cell" : d == Dc - 1 ? "facet" : "edge"

# Gridap -> MMG

"""
    is_mmg_face(ents::Entities, d, entity) -> Bool

Whether a `d`-face with the given entity must be handed over to MMG: either
it is a cell, or its entity is `d`-dimensional.
"""
is_mmg_face(ents::Entities, d::Integer, Dc::Integer, e::Integer) = d == Dc || entity_dim(ents, e) == d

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

  _propagate_entities!(d_to_dface_to_entity, topo)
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

# Unlabeled d-faces take the entity of the first labeled adjacent j-face, j > d
function _propagate_entities!(d_to_dface_to_entity, topo::GridTopology)
  Dc = num_cell_dims(topo)
  for d in 0:Dc-1, j in d+1:Dc
    dface_to_entity, jface_to_entity = d_to_dface_to_entity[d+1], d_to_dface_to_entity[j+1]
    any(==(UNSET), dface_to_entity) || continue
    dface_to_jfaces = get_faces(topo, d, j)
    cache = array_cache(dface_to_jfaces)
    for dface in eachindex(dface_to_entity)
      dface_to_entity[dface] == UNSET || continue
      for jface in getindex!(cache, dface_to_jfaces, dface)
        e = jface_to_entity[jface]
        if e != UNSET
          dface_to_entity[dface] = e
          break
        end
      end
    end
  end
  return d_to_dface_to_entity
end

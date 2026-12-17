
# High-level remeshing of Gridap models.

"""
    remesh(model::DiscreteModel; metric=nothing, kwargs...) -> UnstructuredDiscreteModel

Remesh the simplicial `model` with MMG (`mmg2d`, `mmg3d` or `mmgs` according
to its dimensions) and return the new model. Face entities and tags are kept,
so boundary conditions and integration domains can be defined on the new
model with the same tag names.

- `metric`: target metric at the vertices, in any form accepted by
  [`vertex_values`](@ref). Real values give the target edge size (isotropic).
  `SymTensorValue`s give an anisotropic metric `M`, where an edge `e` has unit
  length when `e⋅M⋅e = 1`. Without a metric, MMG improves the mesh quality
  within the bounds given by the parameters.
- `kwargs`: MMG parameters, e.g. `hmin`, `hmax`, `hsiz`, `hausd`, `hgrad`,
  `angleDetection`, `optim`, `noinsert`, `verbose`. See
  `GridapMmg.LibMMG.parameter_names(GridapMmg.mmg_library(Dc, Dp))`.

The new mesh is not nested in the old one. To move fields across, interpolate,
e.g. `interpolate(Interpolable(uh), V_new)`.
"""
function remesh(model::DiscreteModel; metric=nothing, kwargs...)
  ents = Entities(get_face_labeling(model))
  m = _mmg_mesh(model, ents; kwargs...)
  isnothing(metric) || set_metric!(m, vertex_values(metric, model))
  mmglib!(m)
  return MmgDiscreteModel(m, ents)
end

"""
    remesh_levelset(model::DiscreteModel, φ; kwargs...) -> UnstructuredDiscreteModel

Discretize the isoline/isosurface `φ = isovalue` of the level set `φ` (anything
accepted by [`vertex_values`](@ref)) as a conforming interface, and remesh. The
result is a body-fitted model of both sides of the interface.

The new model keeps the face entities and tags of `model`. Each cell entity is
split into a part inside (`φ < isovalue`) and a part outside, and the tags that
contained it now contain both parts. New tags are added:

- `inside` (default `"inside"`): cells where `φ < isovalue`,
- `outside` (default `"outside"`): cells where `φ > isovalue`,
- `interface` (default `"interface"`): facets on `φ = isovalue`.

When `adapt=true`, any existing `inside`, `outside` and
`interface` entities on `model` (e.g. from a previous `remesh_levelset` call)
are reset before discretizing `φ`: `inside` and `outside` cell entities sharing
the same background tags are merged back, and the old `interface` facets are
dropped while keeping all other boundary tags, internal interfaces and
background materials. By default, `adapt=true` also disables MMG's sharp angle
detection (`angle=0`, equivalent to `-nr`) and enables small disconnected
component removal (`rmc=0.0`, MMG's default `1e-5` threshold, equivalent to
`-rmc`); both can be overridden via keyword arguments. Set `adapt=false` (the
default) to keep the existing entities and split each cell entity again.

Other keyword arguments: `metric` (as in [`remesh`](@ref)) and MMG parameters,
e.g. `hmin`, `hmax`, `hausd`, `hgrad`, `angle`, or `rmc` to remove small
components.
"""
function remesh_levelset(
  model::DiscreteModel, φ;
  isovalue::Real=0.0, metric=nothing,
  inside::AbstractString="inside", outside::AbstractString="outside", interface::AbstractString="interface",
  adapt::Bool=false,
  kwargs...
)
  labels = adapt ? _reset_levelset_labels(model; inside, outside, interface) : get_face_labeling(model)
  ents = Entities(labels)
  mmg_kwargs = adapt ? merge((; angle=0, rmc=0.0), NamedTuple(kwargs)) : kwargs
  m = _mmg_mesh(model, ents; labels, ls=isovalue, mmg_kwargs...)
  set_levelset!(m, vertex_values(φ, model))
  isnothing(metric) || set_metric!(m, vertex_values(metric, model))
  sides = _setup_levelset_entities!(m, ents; inside, outside, interface)
  mmgls!(m)
  data = MeshData(m)
  length(sides) == 1 && _relabel_sides!(data, only(sides))
  return MmgDiscreteModel(data, ents)
end

function _mmg_mesh(model::DiscreteModel, ents::Entities; labels::FaceLabeling=get_face_labeling(model), kwargs...)
  data = MeshData(model, ents, labels)
  m = MmgMesh(data)
  hidden = _hidden_interfaces(model, data.face_vertices[end-1], labels)
  isempty(hidden) || _preserve_hidden_interfaces!(m, hidden)
  set_parameters!(m; kwargs...)
  _mark_ridges!(m, data, ents; kwargs...)
  return m
end

# When sharp angle detection is off (`angle=0`), MMG3D does not detect ridges
# automatically, so existing 1D geometric edges (non-junctions) must be marked
# as ridges explicitly to keep flat boundary faces from bulging.
_mark_ridges!(::MmgMesh, ::MeshData, ::Entities; kwargs...) = nothing
function _mark_ridges!(m::MmgMesh{MMG3D}, data::MeshData, ents::Entities; kwargs...)
  angle = get(kwargs, :angle, nothing)
  (!isnothing(angle) && iszero(angle)) || return nothing
  for (k, r) in enumerate(data.face_refs[1])
    haskey(ents.junction_to_entity, Int32(r)) && continue
    _check(Set_ridge(m.lib, _ptr(m), k), :Set_ridge)
  end
  return nothing
end

# Facets handed over to MMG that lie between two cells of the same entity, e.g.
# a crack or an internal boundary. MMG keeps the facets between cells of
# different references, but drops these unless told otherwise. `facet_vertices`
# are the vertices (in the model's numbering) of the facets handed over, e.g.
# `MeshData(model, ents).face_vertices[Dc-1]`. Returns their positions.
function _hidden_interfaces(
  model::DiscreteModel,
  facet_vertices::AbstractMatrix{<:Integer},
  labels::FaceLabeling=get_face_labeling(model)
)
  Dc = num_cell_dims(model)
  topo = get_grid_topology(model)
  cell_to_entity = get_face_entity(labels, Dc)
  facet_to_cells = get_faces(topo, Dc - 1, Dc)
  facets = _find_faces(topo, Dc - 1, facet_vertices)
  findall(facets) do facet
    cells = facet_to_cells[facet]
    length(cells) == 2 && cell_to_entity[cells[1]] == cell_to_entity[cells[2]]
  end
end

# Reset an existing level-set discretization (`inside`, `outside`, `interface`)
# on a new `FaceLabeling`, without mutating `model`:
# - remove the level-set tags with `delete_label` (unsetting interface-only
#   entities while keeping entities shared with remaining tags),
# - merge active `inside`/`outside` cell entities sharing the same remaining
#   tags back into a single cell entity per background material,
# - re-propagate any `UNSET` lower-dimensional faces from surrounding faces.
function _reset_levelset_labels(model::DiscreteModel; inside, outside, interface)
  labels = get_face_labeling(model)
  present = String[name for name in (inside, outside, interface) if name in labels.tag_to_name]
  isempty(present) && return labels

  Dc = num_cell_dims(model)
  topo = get_grid_topology(model)
  ls_cells = Set{Int32}(
    e for name in (inside, outside) if name in labels.tag_to_name
    for e in get_tag_entities(labels, String(name))
  )

  # 1. Remove level-set tags (unsets interface-only entities; keeps shared cell entities)
  labels = delete_label(labels, present)

  # 2. Merge remaining `inside`/`outside` cell entities that share the same tags
  ents = Entities(labels)
  groups = Dict{Vector{Int},Vector{Int32}}()
  for e in sort!(collect(ls_cells))
    entity_dim(ents, e) == Dc || continue
    tags = findall(es -> e in es, labels.tag_to_entities)
    push!(get!(groups, tags, Int32[]), e)
  end

  merged = Set{Int32}(e for es in values(groups) for e in es)
  unused = Set{Int32}(e for e in ls_cells if !haskey(ents.entity_to_dim, e))
  foreach(es -> filter!(e -> !(e in merged || e in unused), es), labels.tag_to_entities)
  foreach(e -> delete!(ents.entity_to_dim, e), merged)

  next_id = max(max_entity(ents), maximum(es -> maximum(es; init=UNSET), labels.tag_to_entities; init=UNSET))
  remap = Dict{Int32,Int32}()
  for tags in sort!(collect(keys(groups)))
    next_id += Int32(1)
    ents.entity_to_dim[next_id] = Dc
    for e in groups[tags]
      remap[e] = next_id
    end
    for t in tags
      push!(labels.tag_to_entities[t], next_id)
    end
  end
  if !isempty(remap)
    for d in 0:Dc
      replace!(e -> get(remap, e, e), get_face_entity(labels, d))
    end
  end

  # If cells had no background tag, `delete_label` unset them: assign one entity
  cell_ents = get_face_entity(labels, Dc)
  if any(==(UNSET), cell_ents)
    next_id += Int32(1)
    ents.entity_to_dim[next_id] = Dc
    delete!(ents.entity_to_dim, UNSET)
    replace!(cell_ents, UNSET => next_id)
  end

  # 3. Re-propagate UNSET faces (from cleared `interface`)
  _propagate_entities!(labels.d_to_dface_to_entity, topo, ents)
  return labels
end

# MMG3D keeps them with `opnbdy`. In MMG 5.8, `opnbdy` has no effect on the
# edges of MMG2D, and MMGS lacks it: there, they become required edges.
_preserve_hidden_interfaces!(m::MmgMesh{MMG3D}, _) = set_parameter!(m, :opnbdy, 1)

function _preserve_hidden_interfaces!(m::MmgMesh, positions)
  @warn "Interior edges between cells of the same entity are kept as required edges: MMG cannot move or remove them." maxlog = 1
  for k in positions
    _check(Set_requiredEdge(m.lib, _ptr(m), k), :Set_requiredEdge)
  end
  return m
end

# Level-set mode. Both sides of every cell entity, and the interface, become
# new entities, whose ids cannot clash with existing ones. Returns the
# `(entity, inside, outside)` triplets.
#
# With a single cell entity (the common case) MMG labels the sides with its
# default references, `MG_MINUS` and `MG_PLUS`, and we relabel them afterwards
# (`_relabel_sides!`). With several, MMG's multi-material mode does the split.
# In MMG 5.8 that mode is only reliable in 2D: in 3D, `mmg3dls` fails or returns
# corrupted references, because its material lookup table is indexed without
# bound checks.
function _setup_levelset_entities!(m::MmgMesh, ents::Entities; inside, outside, interface)
  Dc = num_cell_dims(m)
  cell_entities = sort!([e for (e, d) in ents.entity_to_dim if d == Dc])
  iso = add_entity!(ents, Dc - 1, interface)
  set_parameter!(m, :isoref, iso)
  junction_targets = Set(values(ents.junction_to_entity))
  sides = map(cell_entities) do e
    tags = [name for (name, es) in zip(ents.tag_to_name, ents.tag_to_entities) if e in es]
    e_in = add_entity!(ents, Dc, inside, tags...)
    e_out = add_entity!(ents, Dc, outside, tags...)
    if !(e in junction_targets)
      for es in ents.tag_to_entities
        filter!(!=(e), es)
      end
    end
    (e, e_in, e_out)
  end
  if length(sides) > 1
    @notimplementedif !(m.lib isa MMG2D) "Level-set discretization of models with several cell entities (materials) is only supported in 2D (MMG 5.8 bug in 3D multi-material mode)"
    set_parameter!(m, :numberOfMat, length(sides))
    for (e, e_in, e_out) in sides
      _check(Set_multiMat(m.lib, _ptr(m), m.ls[], e, MMG5_MMAT_Split, e_in, e_out), :Set_multiMat)
    end
  end
  return sides
end

function _relabel_sides!(data::MeshData{Dc}, (_, e_in, e_out)) where Dc
  map!(data.face_refs[Dc], data.face_refs[Dc]) do ref
    ref == MG_MINUS ? e_in : ref == MG_PLUS ? e_out : error("Unexpected cell reference $ref after level-set discretization")
  end
  return data
end

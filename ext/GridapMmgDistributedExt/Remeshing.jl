
"""
    remesh(model::DistributedDiscreteModel{3,3}; metric=nothing, verbose=-1, kwargs...)

Remesh a distributed tetrahedral `model` in parallel with ParMmg, and return
the new `DistributedDiscreteModel`, with one layer of ghost cells.

As in the serial [`remesh`](@ref GridapMmg.remesh), tags are preserved, and
`metric` (optional) is the target mesh size: a number, a function of the
coordinates, a distributed `CellField` (e.g. an FE function), or a
distributed array of values at the vertices of each local model. A
`SymTensorValue{3}` metric gives anisotropic meshes. Other keyword arguments
are ParMmg parameters, e.g. `hmin`, `hmax`, `hausd`, `hgrad`, `niter`
(remeshing iterations) or `nobalancing`.

ParMmg also rebalances the cells among the parts. Requires MPI (see
`PartitionedArrays.with_mpi`).
"""
function GridapMmg.remesh(model::DistributedDiscreteModel{3,3}; metric=nothing, verbose::Integer=-1, kwargs...)
  ranks = linear_indices(local_views(model))
  comm = _mpi_comm(ranks)
  ents = global_entities(model)
  inputs = map(local_views(model), partition(get_cell_gids(model)), partition(get_face_gids(model, 2)), ents) do m, cell_ids, facet_ids, ents
    PartInput(m, cell_ids, facet_ids, ents, comm)
  end
  metrics = _local_metrics(metric, model, inputs)
  # MMG drops the facets between cells of the same entity, unless `opnbdy` is
  # on. ParMmg then freezes the surfaces (`nosurf`).
  opnbdy = reduction(|, map(_has_hidden_interfaces, local_views(model), inputs); destination=:all, init=false)
  outputs = map(inputs, metrics, opnbdy) do input, metric, opnbdy
    pm = ParMesh(comm; verbose, globalNum=1, distributedOutput=1, opnbdy=Int(opnbdy), kwargs...)
    try
      set_mesh!(pm, input.data)
      set_face_communicators!(pm, input.face_comms)
      isnothing(metric) || set_metric!(pm, metric)
      parmmglib!(pm)
      PartOutput(pm)
    finally
      free!(pm)
    end
  end
  distributed_model(ranks, outputs, ents)
end

function GridapMmg.remesh(model::DistributedDiscreteModel; kwargs...)
  error("ParMmg only remeshes tetrahedral meshes: got a distributed model of dimension $(num_cell_dims(model)) in $(num_point_dims(model))D.")
end

# Facets with a reference between cells of the same entity (the facets on the
# interfaces between parts have no reference)
function _has_hidden_interfaces(model, input::PartInput)
  facets, refs = input.data.face_vertices[2], input.data.face_refs[2]
  facet_vertices = input.vertices[facets[:, findall(!iszero, refs)]]
  !isempty(GridapMmg._hidden_interfaces(model, facet_vertices))
end

_mpi_comm(ranks::MPIArray) = ranks.comm
_mpi_comm(ranks) = error("Parallel remeshing with ParMmg requires MPI: build the distributed model inside `with_mpi`.")

# Metric values at the vertices of each part's input
function _local_metrics(metric, model, inputs)
  isnothing(metric) && return map(_ -> nothing, inputs)
  local_metric = (metric isa Union{Number,Function}) ? map(_ -> metric, inputs) : local_views(metric)
  map(local_metric, local_views(model), inputs) do m, model, input
    vertex_values(m, model)[input.vertices]
  end
end

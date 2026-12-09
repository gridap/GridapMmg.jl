
# Fields at the vertices of a model: the input format of MMG metrics and level sets.

"""
    vertex_values(f, model::DiscreteModel) -> AbstractVector

Values of `f` at the vertices of `model`, in the vertex numbering of its grid
topology. `f` can be:

- an `AbstractVector` with one value per vertex (returned as is),
- a `Number` (constant),
- a `Function` of the vertex coordinates, e.g. `x -> 0.1 + 0.2*x[1]`,
- a `CellField` (e.g. an `FEFunction`). It is evaluated at the vertices of each
  cell, and values are averaged over the cells around each vertex. This makes
  sense for discontinuous fields too.

Real values give isotropic metrics or level sets. `SymTensorValue`s give
anisotropic metrics.
"""
function vertex_values(v::AbstractVector, model::DiscreteModel)
  @check length(v) == num_vertices(model) "Expected one value per vertex ($(num_vertices(model))), got $(length(v))"
  return v
end

vertex_values(v::Number, model::DiscreteModel) = fill(v, num_vertices(model))

vertex_values(f::Function, model::DiscreteModel) = map(f, get_vertex_coordinates(get_grid_topology(model)))

function vertex_values(f::CellField, model::DiscreteModel)
  topo = get_grid_topology(model)
  Dc = num_cell_dims(model)
  ctype_to_vertex_coords = map(get_vertex_coordinates, get_polytopes(topo))
  cell_to_points = expand_cell_data(ctype_to_vertex_coords, get_cell_type(topo))
  x = CellPoint(cell_to_points, Triangulation(model), ReferenceDomain())
  cell_to_values = f(x)
  _average_at_vertices(cell_to_values, get_faces(topo, Dc, 0), num_vertices(model))
end

function _average_at_vertices(cell_to_values, cell_to_vertices::Table, nv::Integer)
  T = eltype(testitem(cell_to_values))
  sums = zeros(T, nv)
  counts = zeros(Int32, nv)
  cache = array_cache(cell_to_values)
  for cell in eachindex(cell_to_values)
    values = getindex!(cache, cell_to_values, cell)
    a = cell_to_vertices.ptrs[cell] - 1
    for (lv, value) in enumerate(values)
      v = cell_to_vertices.data[a+lv]
      sums[v] += value
      counts[v] += 1
    end
  end
  return sums ./ counts
end

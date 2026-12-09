# Helpers shared by the tests
module TestUtils

using Gridap
using Gridap.Geometry: get_face_mask, get_grid_topology, get_faces, get_vertex_coordinates

export unit_square, unit_cube, tag_counts, measure, edge_lengths, edge_midpoints

unit_square(n=4) = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (n, n)))
unit_cube(n=2) = simplexify(CartesianDiscreteModel((0, 1, 0, 1, 0, 1), (n, n, n)))

# Number of d-faces in each tag, for d = 0:Dc
tag_counts(model, tag) = [count(get_face_mask(get_face_labeling(model), tag, d)) for d in 0:num_cell_dims(model)]

measure(trian) = sum(∫(1) * Measure(trian, 2))

function edge_lengths(model)
  topo = get_grid_topology(model)
  X = get_vertex_coordinates(topo)
  [X[e[2]] - X[e[1]] for e in get_faces(topo, 1, 0)]
end

function edge_midpoints(model)
  topo = get_grid_topology(model)
  X = get_vertex_coordinates(topo)
  [(X[e[1]] + X[e[2]]) / 2 for e in get_faces(topo, 1, 0)]
end

end

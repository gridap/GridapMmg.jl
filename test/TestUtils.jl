# Helpers shared by the tests
module TestUtils

using Gridap
using Gridap.Geometry: get_face_mask, get_grid_topology, get_faces, get_vertex_coordinates

export unit_square, unit_cube, tag_counts, measure, edge_lengths, edge_midpoints
export boundary_is_labeled, fe_error

unit_square(n=4) = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (n, n)))
unit_cube(n=2) = simplexify(CartesianDiscreteModel((0, 1, 0, 1, 0, 1), (n, n, n)))

# Number of d-faces in each tag, for d = 0:Dc
tag_counts(model, tag) = [count(get_face_mask(get_face_labeling(model), tag, d)) for d in 0:num_cell_dims(model)]

measure(trian) = sum(∫(1) * Measure(trian, 2))

# Every vertex on the boundary of the unit square/cube is in the "boundary" tag
function boundary_is_labeled(model)
  X = get_vertex_coordinates(get_grid_topology(model))
  in_boundary = get_face_mask(get_face_labeling(model), "boundary", 0)
  all(v -> in_boundary[v] || !any(c -> c < 1e-12 || c > 1 - 1e-12, X[v]), eachindex(X))
end

# Error of a P1 Poisson solve with a linear solution and Dirichlet conditions
# on "boundary": zero (up to round-off) iff the boundary is fully labeled
function fe_error(model)
  u(x) = sum(x) + x[1]
  dΩ = Measure(Triangulation(model), 2)
  V = TestFESpace(model, ReferenceFE(lagrangian, Float64, 1); dirichlet_tags="boundary")
  uh = solve(AffineFEOperator((u, v) -> ∫(∇(u) ⋅ ∇(v))dΩ, v -> ∫(0 * v)dΩ, TrialFESpace(V, u), V))
  sqrt(sum(∫((uh - u) * (uh - u))dΩ))
end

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

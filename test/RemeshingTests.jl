# remesh: metrics, parameters and preservation of labels
module RemeshingTests

using Test
using LinearAlgebra: norm
using Gridap
using Gridap.TensorValues: SymTensorValue
using Gridap.Geometry: get_face_labeling, get_face_entity, add_tag!, get_grid_topology, get_faces, get_vertex_coordinates
using GridapMmg

include("TestUtils.jl"); using .TestUtils

# Labels are preserved: every tag keeps its geometric meaning
function test_tags_preserved(model, model2)
  @test get_face_labeling(model2).tag_to_name == get_face_labeling(model).tag_to_name
  for tag in get_face_labeling(model).tag_to_name
    @test (tag_counts(model2, tag) .> 0) == (tag_counts(model, tag) .> 0)
  end
end

@testset "2D" begin
  model = unit_square(4)
  model2 = remesh(model; hmax=0.05)
  @test num_cells(model2) > 500
  test_tags_preserved(model, model2)
  @test measure(Triangulation(model2)) ≈ 1
  @test measure(BoundaryTriangulation(model2)) ≈ 4
  for tag in ("tag_5", "tag_6", "tag_7", "tag_8")
    @test measure(BoundaryTriangulation(model2; tags=tag)) ≈ 1
  end
  @test tag_counts(model2, "tag_1") == [1, 0, 0]
  @test maximum(norm, edge_lengths(model2)) < 0.05 * 1.5
end

@testset "3D" begin
  model = unit_cube(2)
  model2 = remesh(model; hmax=0.2)
  test_tags_preserved(model, model2)
  @test measure(Triangulation(model2)) ≈ 1
  for tag in ("tag_21", "tag_22", "tag_23", "tag_24", "tag_25", "tag_26")
    @test measure(BoundaryTriangulation(model2; tags=tag)) ≈ 1
  end
  for tag in ("tag_09", "tag_10", "tag_11", "tag_12")  # cube edges
    @test measure(Triangulation(ReferenceFE{1}, model2; tags=tag)) ≈ 1
  end
end

@testset "Isotropic metrics" begin
  model = unit_square(10)
  h(x) = 0.01 + 0.1 * x[1]
  mean_length(model, pred) = (ls = [norm(e) for (x, e) in zip(edge_midpoints(model), edge_lengths(model)) if pred(x)]; sum(ls) / length(ls))
  V = FESpace(model, ReferenceFE(lagrangian, Float64, 1))
  for metric in (h, interpolate(h, V), GridapMmg.vertex_values(h, model))
    model2 = remesh(model; metric)
    @test 0.01 < mean_length(model2, x -> x[1] < 0.1) < 0.02
    @test 0.08 < mean_length(model2, x -> x[1] > 0.9) < 0.12
    @test measure(Triangulation(model2)) ≈ 1
  end
  model2 = remesh(model; metric=0.05)
  @test 0.04 < mean_length(model2, x -> true) < 0.06
end

@testset "Anisotropic metric" begin
  model = unit_square(10)
  M = SymTensorValue(1 / 0.2^2, 0.0, 1 / 0.01^2)  # h = 0.2 along x, 0.01 along y
  model2 = remesh(model; metric=M)
  E = edge_lengths(model2)
  @test maximum(e -> abs(e[2]), E) < 0.02
  @test maximum(e -> abs(e[1]), E) > 0.15
  @test measure(Triangulation(model2)) ≈ 1
end

@testset "Interior interfaces and subdomains" begin
  model = unit_square(4)
  labels = get_face_labeling(model)
  topo = get_grid_topology(model)
  X = get_vertex_coordinates(topo)
  # Facets on x = 0.5 (between cells of the same entity): needs `opnbdy`
  facet_to_entity = get_face_entity(labels, 1)
  for (f, (a, b)) in enumerate(get_faces(topo, 1, 0))
    (X[a][1] == X[b][1] == 0.5) && (facet_to_entity[f] = 10)
  end
  add_tag!(labels, "mid", [10])
  # Cells with y < 0.5 form a subdomain
  cell_to_entity = get_face_entity(labels, 2)
  for (c, vs) in enumerate(get_faces(topo, 2, 0))
    all(v -> X[v][2] <= 0.5, vs) && (cell_to_entity[c] = 11)
  end
  add_tag!(labels, "bottom", [11])

  model2 = remesh(model; hmax=0.05)
  @test measure(Triangulation(ReferenceFE{1}, model2; tags="mid")) ≈ 1
  @test measure(Triangulation(model2; tags="bottom")) ≈ 0.5
  @test measure(Triangulation(model2; tags="interior")) ≈ 0.5
  # The facets between subdomains are kept
  Γ = InterfaceTriangulation(Triangulation(model2; tags="bottom"), Triangulation(model2; tags="interior"))
  @test measure(Γ) ≈ 1

  # 3D: faces on x = 0.5 between cells of the same entity
  model = unit_cube(4)
  labels = get_face_labeling(model)
  topo = get_grid_topology(model)
  X = get_vertex_coordinates(topo)
  face_to_entity = get_face_entity(labels, 2)
  for (f, vs) in enumerate(get_faces(topo, 2, 0))
    all(v -> X[v][1] == 0.5, vs) && (face_to_entity[f] = 30)
  end
  add_tag!(labels, "mid", [30])
  model2 = remesh(model; hmax=0.1)
  @test measure(Triangulation(ReferenceFE{2}, model2; tags="mid")) ≈ 1
  @test tag_counts(model2, "mid")[3] > tag_counts(model, "mid")[3]
end


end

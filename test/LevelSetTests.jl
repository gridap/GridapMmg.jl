# remesh_levelset: body-fitted meshes from level sets
module LevelSetTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling
using GridapMmg

include("TestUtils.jl"); using .TestUtils

@testset "2D" begin
  model = unit_square(20)
  R = 0.3
  φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2) - R
  model2 = remesh_levelset(model, φ; hmax=0.05, hausd=1e-3)
  names = get_face_labeling(model2).tag_to_name
  @test names[1:end-3] == get_face_labeling(model).tag_to_name
  @test names[end-2:end] == ["interface", "inside", "outside"]
  Ωin, Ωout = Triangulation(model2; tags="inside"), Triangulation(model2; tags="outside")
  @test isapprox(measure(Ωin), π * R^2; rtol=1e-2)
  @test measure(Ωin) + measure(Ωout) ≈ 1
  # The tags of the original cells contain both sides
  @test measure(Triangulation(model2; tags="interior")) ≈ 1
  @test measure(BoundaryTriangulation(model2; tags="tag_5")) ≈ 1
  # The interface is a closed curve between both sides
  Γ = Triangulation(ReferenceFE{1}, model2; tags="interface")
  @test isapprox(measure(Γ), 2π * R; rtol=1e-2)
  @test measure(InterfaceTriangulation(Ωin, Ωout)) ≈ measure(Γ)
  @test tag_counts(model2, "interface")[1] == tag_counts(model2, "interface")[2]

  # Isovalue and tag names
  model3 = remesh_levelset(model, φ; isovalue=-0.1, inside="hole", outside="solid", interface="Γ", hmax=0.05)
  @test isapprox(measure(Triangulation(model3; tags="hole")), π * (R - 0.1)^2; rtol=2e-2)
  @test "Γ" in get_face_labeling(model3).tag_to_name
end

@testset "3D" begin
  # The interface is as accurate as the P1 interpolation of φ on the input mesh
  model = unit_cube(10)
  R = 0.3
  φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2 + (x[3] - 0.5)^2) - R
  model2 = remesh_levelset(model, φ; hmax=0.1, hausd=1e-3)
  Ωin = Triangulation(model2; tags="inside")
  @test isapprox(measure(Ωin), 4π * R^3 / 3; rtol=6e-2)
  @test measure(Triangulation(model2)) ≈ 1
  Γ = Triangulation(ReferenceFE{2}, model2; tags="interface")
  @test isapprox(measure(Γ), 4π * R^2; rtol=6e-2)
  @test measure(BoundaryTriangulation(model2; tags="tag_21")) ≈ 1
end

@testset "Several cell entities" begin
  model = unit_square(10)
  labels = get_face_labeling(model)
  cell_to_entity = Gridap.Geometry.get_face_entity(labels, 2)
  cell_to_x = map(xs -> sum(xs) / 3, Gridap.Geometry.get_cell_coordinates(Triangulation(model)))
  cell_to_entity[map(x -> x[1] < 0.5, cell_to_x)] .= 10
  Gridap.Geometry.add_tag!(labels, "left", [10])
  model2 = remesh_levelset(model, x -> x[2] - 0.5; hmax=0.05)
  # MMG relocates interface vertices slightly (it approximates the iso-line by a curve)
  @test isapprox(measure(Triangulation(model2; tags="inside")), 0.5; rtol=1e-4)
  @test measure(Triangulation(model2; tags="left")) ≈ 0.5
  @test isapprox(measure(Triangulation(model2; tags=["left", "inside"])), 0.75; rtol=1e-4)
  # Not supported in 3D (MMG 5.8 multi-material bug)
  model3 = unit_cube(2)
  Gridap.Geometry.get_face_entity(get_face_labeling(model3), 3)[1] = 99
  @test_throws ErrorException remesh_levelset(model3, x -> x[3] - 0.5)
end

@testset "Level set as FE function" begin
  model = unit_square(10)
  V = FESpace(model, ReferenceFE(lagrangian, Float64, 1))
  φh = interpolate(x -> x[1] - 0.5, V)
  model2 = remesh_levelset(model, φh)
  @test measure(Triangulation(model2; tags="inside")) ≈ 0.5
end

end

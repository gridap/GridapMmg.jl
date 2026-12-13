# The usage examples of the README, run as written and checked
module ReadmeTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling

include("readme.jl")
include("TestUtils.jl")
using .TestUtils: measure, edge_lengths

const README = joinpath(@__DIR__, "..", "README.md")

m = run_readme(README)

tags(model) = get_face_labeling(model).tag_to_name

@testset "Size fields" begin
  @test num_cells(m.model1) > 10 * num_cells(m.model)
  @test measure(Triangulation(m.model1)) ≈ 1
  @test issubset(tags(m.model), tags(m.model1))
end

@testset "Anisotropic metrics" begin
  # Stretched elements: much shorter edges than in an isotropic mesh of the same size
  ℓ = map(e -> sqrt(e ⋅ e), edge_lengths(m.model2))
  @test minimum(ℓ) < 0.01 < 0.03 < maximum(ℓ)
  @test measure(Triangulation(m.model2)) ≈ 1
end

@testset "Level sets" begin
  @test m.area ≈ π * (0.25^2 + 0.06^2 / 2) rtol = 1e-3
  @test measure(m.Ω_in) + measure(m.Ω_out) ≈ 1
  @test measure(m.Γ) > 2π * 0.25
  @test issubset(["inside", "outside", "interface", "boundary"], tags(m.model3))
  @test num_free_dofs(m.V) < num_vertices(m.model3)
end

@testset "3D" begin
  @test num_cell_dims(m.model4) == 3
  @test measure(m.Ω_solid) ≈ 0.5 rtol = 1e-2   # the gyroid splits the cube in halves
end

@testset "Fields and files" begin
  x = Point(0.3, 0.7)
  @test m.uh1(x) ≈ 0.3 * 0.7 rtol = 1e-2   # x y is not P1: interpolation error
  @test num_cells(m.model5) == num_cells(m.model1)
end

end

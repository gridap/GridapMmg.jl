# Finite elements on remeshed models, and transfer of fields between meshes
module FETests

using Test
using Gridap
using Gridap.CellData: Interpolable
using GridapMmg

include("TestUtils.jl"); using .TestUtils

# A linear solution is reproduced exactly by P1 elements
u(x) = sum(x) + 1.0

function solve_poisson(model)
  V = TestFESpace(model, ReferenceFE(lagrangian, Float64, 1); dirichlet_tags="boundary")
  U = TrialFESpace(V, u)
  dΩ = Measure(Triangulation(model), 2)
  op = AffineFEOperator((u, v) -> ∫(∇(u) ⋅ ∇(v))dΩ, v -> ∫(0.0 * v)dΩ, U, V)
  uh = solve(op)
  e = u - uh
  sqrt(sum(∫(e * e)dΩ)), uh
end

for model in (unit_square(4), unit_cube(2))
  model2 = remesh(model; hmax=0.1)
  err, uh2 = solve_poisson(model2)
  @test err < 1e-10
end

# Transfer to a non-nested mesh with Interpolable
model = unit_square(8)
model2 = remesh(model; metric=x -> 0.02 + 0.1 * x[1])
V = FESpace(model, ReferenceFE(lagrangian, Float64, 1))
V2 = FESpace(model2, ReferenceFE(lagrangian, Float64, 1))
uh = interpolate(u, V)
uh2 = interpolate(Interpolable(uh), V2)
dΩ2 = Measure(Triangulation(model2), 2)
@test sqrt(sum(∫((uh2 - u) * (uh2 - u))dΩ2)) < 1e-10

end

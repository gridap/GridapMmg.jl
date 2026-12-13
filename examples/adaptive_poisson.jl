# # Adaptive Poisson: a wave front
#
# ![](../docs/src/assets/adaptive_poisson.png)
#
# An adaptive loop for the Poisson equation `-Δu = f` on the unit square, with
# a solution that has a sharp circular front:
#
# ```math
# u(x) = \arctan\left(α \left(|x - x_c| - r_0\right)\right).
# ```
#
# Each iteration solves the problem, estimates the error of each cell, turns
# the estimate into a target edge size, and remeshes with MMG. For the same
# accuracy, a uniform mesh needs about six times more cells.

using LinearAlgebra: norm
using Gridap
using Gridap.FESpaces: get_fe_space
using GridapMmg

# ## Problem
#
# The exact solution and its source term. `Δ(u)` is computed by automatic
# differentiation.

const α, r₀, x_c = 60.0, 0.7, Point(-0.05, -0.05)
u(x) = atan(α * (norm(x - x_c) - r₀))
f(x) = -Δ(u)(x)

# A P1 solver, with the exact solution on the boundary:

function solve_poisson(model)
  Ω = Triangulation(model)
  dΩ = Measure(Ω, 2)
  V = TestFESpace(model, ReferenceFE(lagrangian, Float64, 1); dirichlet_tags = "boundary")
  U = TrialFESpace(V, u)
  op = AffineFEOperator((u, v) -> ∫(∇(u) ⋅ ∇(v))dΩ, v -> ∫(f * v)dΩ, U, V)
  return solve(op), Ω, dΩ
end

# ## Error estimator
#
# A gradient recovery (Zienkiewicz–Zhu) estimator: `∇uh` is projected onto
# continuous P1 vectors, and the difference with `∇uh` measures the error in
# each cell.

function estimate(uh, model, dΩ)
  W = FESpace(model, ReferenceFE(lagrangian, VectorValue{2,Float64}, 1))
  Gh = solve(AffineFEOperator((g, w) -> ∫(g ⋅ w)dΩ, w -> ∫(∇(uh) ⋅ w)dΩ, W, W))
  e = Gh - ∇(uh)
  return sqrt.(get_array(∫(e ⋅ e)dΩ))
end

# ## From the estimate to a metric
#
# The aim is the same error `tol / √N` in each of the `N` cells. In 2D the
# energy error of a P1 cell scales like `h²`, so a cell with estimate `η`
# should get the size `h (η_target / η)^(1/2)`. The sizes are a piecewise
# constant `CellField`, which GridapMmg averages at the vertices.

function target_sizes(η, Ω, dΩ; tol, hmin = 1e-3, hmax = 0.2)
  h = sqrt.(2 .* get_array(∫(1)dΩ))
  η_target = tol / sqrt(length(η))
  return CellField(clamp.(h .* sqrt.(η_target ./ η), hmin, hmax), Ω)
end

# ## Adaptive loop
#
# Halve the tolerance at each iteration, starting from a coarse mesh.

function adapt(model; tol = 1.0, niter = 5)
  history = NamedTuple[]
  uh = nothing
  for iter in 1:niter
    uh, Ω, dΩ = solve_poisson(model)
    e = uh - u
    err = sqrt(sum(∫(∇(e) ⋅ ∇(e))dΩ))
    η = estimate(uh, model, dΩ)
    push!(history, (; iter, cells = num_cells(model), dofs = num_free_dofs(get_fe_space(uh)), error = err, estimate = norm(η)))
    iter == niter && break
    model = remesh(model; metric = target_sizes(η, Ω, dΩ; tol), hgrad = 1.3)
    tol /= 2
  end
  return model, uh, history
end

model0 = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (8, 8)))
model, uh, history = adapt(model0)

# The estimator is close to the true error, and the error decreases like
# `N^{-1/2}`, the optimal rate for P1 elements:

for h in history
  println(rpad(h.dofs, 8), "dofs   error = ", round(h.error, sigdigits = 3), "   estimate = ", round(h.estimate, sigdigits = 3))
end

# ## Output

outdir = mkpath(joinpath(@__DIR__, "output"))
writevtk(Triangulation(model), joinpath(outdir, "adaptive_poisson"), cellfields = ["uh" => uh, "u" => u])

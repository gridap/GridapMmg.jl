# # Anisotropic adaptation: a Hessian-based metric
#
# ![](../docs/src/assets/anisotropic_adaptation.png)
#
# Sharp layers are best resolved by elements that are long along the layer and
# thin across it. This example builds such a mesh for the function
#
# ```math
# g(x) = \tanh\left(40 \left(y - \tfrac12 - \tfrac15 \sin(2πx)\right)\right),
# ```
#
# from the Hessian of its P1 interpolant: the interpolation error along a
# direction `e` scales like `|eᵀ H e|`, so the metric `M = |H| / ε` makes it
# about `ε` on every edge. The Hessian is recovered from the discrete
# function, so the same code works for an FE solution.

using LinearAlgebra: Diagonal, Symmetric, eigen
using Gridap
using Gridap.TensorValues: SymTensorValue, get_array
using GridapMmg

g(x) = tanh(40 * (x[2] - 0.5 - 0.2 * sin(2π * x[1])))

# ## Hessian recovery
#
# Project `∇gh` onto continuous P1 vectors, take its gradient (constant in each
# cell) and average it at the vertices with `GridapMmg.vertex_values`.

function recover_hessian(gh, model, dΩ)
  W = FESpace(model, ReferenceFE(lagrangian, VectorValue{2,Float64}, 1))
  Gh = solve(AffineFEOperator((a, w) -> ∫(a ⋅ w)dΩ, w -> ∫(∇(gh) ⋅ w)dΩ, W, W))
  return GridapMmg.vertex_values(∇(Gh), model)
end

# ## Metric
#
# At each vertex: the eigenvalues of `H` in absolute value, divided by `ε` and
# bounded by the minimum and maximum sizes `hmin` and `hmax`. The result is a
# `SymTensorValue`, which GridapMmg passes to MMG as an anisotropic metric.

function hessian_metric(H; ε, hmin = 1e-3, hmax = 0.3)
  map(H) do Hv
    A = get_array(Hv)
    F = eigen(Symmetric((A + A') / 2))
    λ = clamp.(abs.(F.values) ./ ε, 1 / hmax^2, 1 / hmin^2)
    M = F.vectors * Diagonal(λ) * F.vectors'
    SymTensorValue(M[1, 1], M[1, 2], M[2, 2])
  end
end

# ## Adaptation
#
# Interpolate, recover the Hessian, remesh, and repeat a few times. The
# interpolation error is measured in ``L^2``.

function interpolation_error(model)
  dΩ = Measure(Triangulation(model), 4)
  gh = interpolate(g, FESpace(model, ReferenceFE(lagrangian, Float64, 1)))
  e = gh - g
  return gh, dΩ, sqrt(sum(∫(e * e)dΩ))
end

function adapt(model; ε, niter = 4)
  for iter in 1:niter
    gh, dΩ, err = interpolation_error(model)
    println("iteration $iter: $(num_vertices(model)) vertices, error = $(round(err, sigdigits = 3))")
    M = hessian_metric(recover_hessian(gh, model, dΩ); ε)
    model = remesh(model; metric = M, hgrad = 2.0)
  end
  return model
end

model = adapt(simplexify(CartesianDiscreteModel((0, 1, 0, 1), (20, 20))); ε = 1e-2)

# ## Comparison with a uniform mesh
#
# With about the same number of vertices, the adapted mesh is far more
# accurate:

gh, _, err = interpolation_error(model)
n = round(Int, sqrt(num_vertices(model))) - 1
_, _, err_uniform = interpolation_error(simplexify(CartesianDiscreteModel((0, 1, 0, 1), (n, n))))
println("adapted: $(num_vertices(model)) vertices, error = $(round(err, sigdigits = 3))")
println("uniform: $((n + 1)^2) vertices, error = $(round(err_uniform, sigdigits = 3))")

# ## Output

outdir = mkpath(joinpath(@__DIR__, "output"))
writevtk(Triangulation(model), joinpath(outdir, "anisotropic_adaptation"), cellfields = ["gh" => gh])

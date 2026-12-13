# # Parallel remeshing with ParMmg
#
# ![](../docs/src/assets/parallel_remeshing.png)
#
# Remesh a distributed `GridapDistributed` model in parallel with ParMmg,
# then solve a Poisson problem on it. Run it with MPI, e.g.
#
# ```sh
# mpiexec -n 4 julia --project=examples examples/parallel_remeshing.jl
# ```
#
# using the `mpiexec` of MPI.jl (see `MPI.install_mpiexecjl`). This needs a
# ParMmg library: see [MMG and ParMmg libraries](../libraries.md).

using LinearAlgebra: norm
using MPI
using Gridap
using GridapDistributed
using PartitionedArrays
using GridapMmg

# ## Problem
#
# A solution with a sharp spherical front of radius `r₀` around `x_c`:

const α, r₀, x_c = 30.0, 0.35, Point(0.5, 0.5, 0.5)
u(x) = atan(α * (norm(x - x_c) - r₀))
f(x) = -Δ(u)(x)

function solve_poisson(model)
  Ω = Triangulation(model)
  dΩ = Measure(Ω, 2)
  V = TestFESpace(model, ReferenceFE(lagrangian, Float64, 1); dirichlet_tags = "boundary")
  U = TrialFESpace(V, u)
  uh = solve(AffineFEOperator((u, v) -> ∫(∇(u) ⋅ ∇(v))dΩ, v -> ∫(f * v)dΩ, U, V))
  e = uh - u
  return uh, sqrt(sum(∫(∇(e) ⋅ ∇(e))dΩ))
end

# ## Remeshing
#
# Start from a uniform distributed model, one part per process, and refine
# around the front: the target edge size is small at distance `r₀` from `x_c`.

h(x) = 0.02 + 0.3 * abs(norm(x - x_c) - r₀)

function main(distribute)
  np = MPI.Comm_size(MPI.COMM_WORLD)
  ranks = distribute(LinearIndices((np,)))
  model = simplexify(CartesianDiscreteModel(ranks, (np, 1, 1), (0, 1, 0, 1, 0, 1), (10, 10, 10)))
  _, err0 = solve_poisson(model)

  model2 = remesh(model; metric = h, hgrad = 1.5)
  uh2, err2 = solve_poisson(model2)

  # ParMmg also rebalanced the cells among the processes (owned cells, without ghosts):
  ncells = map(own_length, partition(get_cell_gids(model2)))
  map_main(gather(ncells)) do ncells
    println("cells per process: ", collect(ncells))
    println("H¹ error: uniform $(round(err0, sigdigits = 3)), remeshed $(round(err2, sigdigits = 3))")
  end

  outdir = mkpath(joinpath(@__DIR__, "output"))
  writevtk(Triangulation(model2), joinpath(outdir, "parallel_remeshing"), cellfields = ["uh" => uh2])
  return model2, uh2, err0, err2
end

with_mpi(main)

# The serial drivers in `examples/`, run as written and checked. The parallel
# one runs with the MPI tests (`mpi/runtests.jl`).
module ExamplesTests

using Test

const EXAMPLES = joinpath(@__DIR__, "..", "examples")

function run_example(name)
  mod = Module(Symbol(name))
  redirect_stdout(devnull) do
    Base.include(mod, joinpath(EXAMPLES, "$name.jl"))
  end
  return mod
end

@testset "Adaptive Poisson" begin
  m = run_example("adaptive_poisson")
  errors = [h.error for h in m.history]
  @test issorted(errors; rev = true)
  @test last(errors) < first(errors) / 20
  @test all(h -> isapprox(h.estimate, h.error; rtol = 0.1), m.history[3:end])
end

@testset "Anisotropic adaptation" begin
  m = run_example("anisotropic_adaptation")
  @test m.err < m.err_uniform / 10
end

@testset "Two materials" begin
  m = run_example("two_materials")
  @test m.area ≈ π * (0.25^2 + 0.06^2 / 2) rtol = 1e-3
  @test m.flux ≈ m.area rtol = 0.05
end

end

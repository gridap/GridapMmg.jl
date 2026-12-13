# Runs the ParMmg tests on several MPI processes. Skipped if libparmmg is not
# available (see `deps/build_parmmg.jl`).
using MPI
using GridapMmg

if Base.Libc.Libdl.dlopen(GridapMmg.LIBPARMMG; throw_error=false) === nothing
  @warn "Skipping the ParMmg tests: libparmmg not found (`libparmmg` preference: $(GridapMmg.LIBPARMMG)). See deps/build_parmmg.jl."
else
  for np in (1, 2, 4)
    cmd = `$(mpiexec()) -n $np $(Base.julia_cmd()) --project=$(Base.active_project()) $(joinpath(@__DIR__, "ParMmgTests.jl"))`
    @testset "$np processes" begin
      @test success(pipeline(cmd; stdout, stderr))
    end
  end
  # The parallel example of `examples/`
  example = joinpath(@__DIR__, "..", "..", "examples", "parallel_remeshing.jl")
  cmd = `$(mpiexec()) -n 2 $(Base.julia_cmd()) --project=$(Base.active_project()) $example`
  @testset "Example" begin
    @test success(pipeline(cmd; stdout, stderr))
  end
end

# Runs examples/parallel_remeshing.jl and writes its remeshed model to the
# directory ARGS[1], with the part of each cell. Called by make_images.jl.
using Gridap
using GridapDistributed
using PartitionedArrays

# The example, without its last line `with_mpi(main)`
const EXAMPLE = joinpath(@__DIR__, "..", "..", "examples", "parallel_remeshing.jl")
include_string(Main, replace(read(EXAMPLE, String), r"^with_mpi\(main\)\s*$"m => ""), EXAMPLE)

with_mpi() do distribute
  model2, uh2 = main(distribute)
  writevtk(Triangulation(model2), joinpath(ARGS[1], "parallel_remeshing"); append = false)
end

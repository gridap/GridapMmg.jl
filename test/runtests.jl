using Test

@testset "GridapMmg" begin
  @testset "Libraries" include("LibrariesTests.jl")
  @testset "LibMMG" include("LibMMGTests.jl")
  @testset "MmgMeshes" include("MmgMeshesTests.jl")
  @testset "DiscreteModels" include("DiscreteModelsTests.jl")
  @testset "Remeshing" include("RemeshingTests.jl")
  @testset "LevelSets" include("LevelSetTests.jl")
  @testset "Surfaces" include("SurfaceTests.jl")
  @testset "IO" include("IOTests.jl")
  @testset "FE" include("FETests.jl")
  @testset "README" include("ReadmeTests.jl")
  @testset "Examples" include("ExamplesTests.jl")
  @testset "ParMmg" include("mpi/runtests.jl")
end

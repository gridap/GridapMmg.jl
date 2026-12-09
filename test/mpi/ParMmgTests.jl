# Parallel remeshing with ParMmg. Run with MPI, e.g.
#   mpiexec -n 3 julia --project test/mpi/ParMmgTests.jl
module ParMmgTests

using Test
using MPI
using Gridap
using Gridap.TensorValues: SymTensorValue
using Gridap.Geometry: get_face_labeling, get_face_entity, add_tag!, get_grid_topology, get_faces,
  get_vertex_coordinates, get_cell_coordinates, get_face_mask
using GridapDistributed
using PartitionedArrays
using GridapMmg

MPI.Init()
const NP = MPI.Comm_size(MPI.COMM_WORLD)

measure(trian) = sum(∫(1) * Measure(trian, 2))

# P1 Poisson with a linear solution and Dirichlet conditions on "boundary":
# exact iff the model (ghosts, numbering, boundary labels) is consistent
function fe_error(model; order=1)
  u(x) = x[1] + 2x[2] - x[3]
  dΩ = Measure(Triangulation(model), 2)
  V = TestFESpace(model, ReferenceFE(lagrangian, Float64, order); dirichlet_tags="boundary")
  uh = solve(AffineFEOperator((u, v) -> ∫(∇(u) ⋅ ∇(v))dΩ, v -> ∫(0 * v)dΩ, TrialFESpace(V, u), V))
  sqrt(sum(∫((uh - u) * (uh - u))dΩ))
end

# Internal surface z = 0.5 and two materials (x < 0.5), on every part
function add_tags!(model)
  map(local_views(model)) do m
    labels = get_face_labeling(m)
    topo = get_grid_topology(m)
    X = get_vertex_coordinates(topo)
    face_to_entity = get_face_entity(labels, 2)
    for (f, vs) in enumerate(get_faces(topo, 2, 0))
      all(v -> X[v][3] == 0.5, vs) && (face_to_entity[f] = 101)
    end
    cell_to_entity = get_face_entity(labels, 3)
    for (c, xs) in enumerate(get_cell_coordinates(m))
      sum(x -> x[1], xs) / 4 < 0.5 && (cell_to_entity[c] = 100)
    end
    add_tag!(labels, "mid", [101])
    add_tag!(labels, "left", [100])
  end
  return model
end

with_mpi() do distribute
  ranks = distribute(LinearIndices((NP,)))
  model = simplexify(CartesianDiscreteModel(ranks, (NP, 1, 1), (0, 1, 0, 1, 0, 1), (4, 4, 4)))

  @testset "Uniform size" begin
    model2 = remesh(model; hmax=0.1)
    @test num_cells(model2) > 2 * num_cells(model)
    @test measure(Triangulation(model2)) ≈ 1
    @test measure(Boundary(model2; tags="boundary")) ≈ 6
    for tag in ("tag_21", "tag_22", "tag_23", "tag_24", "tag_25", "tag_26")
      @test measure(Boundary(model2; tags=tag)) ≈ 1
    end
    @test fe_error(model2) < 1e-10
    @test fe_error(model2; order=2) < 1e-10
    # Remeshing a remeshed model
    model3 = remesh(model2; hmax=0.2)
    @test num_cells(model3) < num_cells(model2)
    @test measure(Triangulation(model3)) ≈ 1
    @test fe_error(model3) < 1e-10
  end

  @testset "Metrics" begin
    # Function: finer at the center
    model2 = remesh(model; metric=x -> 0.04 + 0.2 * norm(x - VectorValue(0.5, 0.5, 0.5)), hgrad=1.5)
    @test measure(Triangulation(model2)) ≈ 1
    @test fe_error(model2) < 1e-10
    # FE function: finer at x = 0
    V = FESpace(model2, ReferenceFE(lagrangian, Float64, 1))
    h = interpolate(x -> 0.05 + 0.15 * x[1], V)
    model3 = remesh(model2; metric=h)
    @test measure(Triangulation(model3; tags="interior")) ≈ 1
    @test fe_error(model3) < 1e-10
    # Anisotropic: fine in z only
    M = SymTensorValue(1 / 0.25^2, 0.0, 0.0, 1 / 0.25^2, 0.0, 1 / 0.05^2)
    model4 = remesh(model; metric=M)
    @test measure(Triangulation(model4)) ≈ 1
    @test fe_error(model4) < 1e-10
  end

  @testset "Materials and internal surfaces" begin
    tagged = add_tags!(simplexify(CartesianDiscreteModel(ranks, (NP, 1, 1), (0, 1, 0, 1, 0, 1), (4, 4, 4))))
    model2 = remesh(tagged; hmax=0.15)
    @test measure(Triangulation(model2; tags="left")) ≈ 0.5
    @test measure(Triangulation(ReferenceFE{2}, model2; tags="mid")) ≈ 1
    @test measure(Boundary(model2; tags="boundary")) ≈ 6
    @test fe_error(model2) < 1e-10
  end

  @testset "Errors" begin
    model2d = simplexify(CartesianDiscreteModel(ranks, (NP, 1), (0, 1, 0, 1), (4, 4)))
    @test_throws ErrorException remesh(model2d)
    @test_throws ErrorException remesh(model; not_a_parameter=1)
  end
end

end # module

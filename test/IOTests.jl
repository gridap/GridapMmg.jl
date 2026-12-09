# Medit files
module IOTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling, DiscreteModelFromFile
using GridapMmg
using GridapMmg: read_mesh, load_metric!, get_metric, num_vertices

include("TestUtils.jl"); using .TestUtils

dir = mktempdir()

for (model, D) in ((unit_square(3), 2), (unit_cube(2), 3)), ext in (".mesh", ".meshb")
  file = joinpath(dir, "model$D$ext")
  @test writemesh(model, file) == [file]
  @test GridapMmg._medit_header(file) == (D, D == 3)
  model2 = MmgDiscreteModel(file)
  @test model2 isa Gridap.Geometry.UnstructuredDiscreteModel{D,D}
  @test num_cells(model2) == num_cells(model)
  @test num_vertices(model2) == num_vertices(model)
  @test measure(Triangulation(model2)) ≈ 1
  # References become tags named after the face dimension
  side = D == 2 ? "facet_5" : "facet_21"
  @test measure(BoundaryTriangulation(model2; tags=side)) ≈ 1
  @test num_cells(DiscreteModelFromFile(file)) == num_cells(model)
end

# Metric and level set files
model = unit_square(3)
files = writemesh(model, joinpath(dir, "sq.mesh"); metric=x -> 0.1 + x[1], levelset=x -> x[2] - 0.5)
@test files == joinpath.(dir, ["sq.mesh", "sq.sol", "sq.ls.sol"])
m = read_mesh(files[1])
@test m isa MmgMesh{MMG2D}
load_metric!(m, files[2])
@test get_metric(m) ≈ GridapMmg.vertex_values(x -> 0.1 + x[1], model)

# A mesh read from file can be remeshed, keeping its references
model2 = remesh(MmgDiscreteModel(files[1]); hmax=0.1)
@test measure(BoundaryTriangulation(model2; tags="facet_5")) ≈ 1

# Surface meshes are detected
surface_file = joinpath(dir, "surface.mesh")
let data = MeshData(unit_cube(1))
  used = sort!(unique(vec(data.face_vertices[2])))
  surface = MeshData{2}(data.vertex_coordinates[used], data.vertex_refs[used], data.vertex_is_corner[used],
    [data.face_vertices[1][:, 1:0], data.face_vertices[2]], [Int32[], data.face_refs[2]])
  GridapMmg.save_mesh(MmgMesh(surface), surface_file)
end
@test read_mesh(surface_file) isa MmgMesh{MMGS}
@test MmgDiscreteModel(surface_file) isa Gridap.Geometry.UnstructuredDiscreteModel{2,3}

@test_throws ErrorException MmgDiscreteModel(joinpath(dir, "missing.mesh"))

end

# Gridap model <-> MMG mesh conversions
module DiscreteModelsTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling
using GridapMmg
using GridapMmg: Entities

include("TestUtils.jl"); using .TestUtils

# Round trip without remeshing: same mesh, same labels
for model in (unit_square(3), unit_cube(2))
  model2 = MmgDiscreteModel(MmgMesh(model), Entities(get_face_labeling(model)))
  @test num_cells(model2) == num_cells(model)
  @test num_vertices(model2) == num_vertices(model)
  @test get_face_labeling(model2).tag_to_name == get_face_labeling(model).tag_to_name
  for tag in get_face_labeling(model).tag_to_name
    @test tag_counts(model2, tag) == tag_counts(model, tag)
  end
  @test measure(Triangulation(model2)) ≈ 1
end

# Without entities (e.g. from file), every (dimension, reference) is an entity
model = unit_square(3)
model2 = MmgDiscreteModel(MmgMesh(model))
names = get_face_labeling(model2).tag_to_name
@test Set(names) == Set(["cell_9", "vertex_1", "vertex_2", "vertex_3", "vertex_4", "facet_5", "facet_6", "facet_7", "facet_8"])
@test tag_counts(model2, "facet_5") == tag_counts(model, "tag_5")
@test tag_counts(model2, "vertex_1") == [1, 0, 0]

# Models with non-simplex cells are rejected
@test_throws ErrorException MmgMesh(CartesianDiscreteModel((0, 1, 0, 1), (2, 2)))

# Cells are Oriented, as Gridap requires for simplices
@test Gridap.Geometry.OrientationStyle(Gridap.Geometry.get_grid(model2)) == Gridap.Geometry.Oriented()
@test Gridap.Geometry.OrientationStyle(Gridap.Geometry.get_grid_topology(model2)) == Gridap.Geometry.Oriented()

end

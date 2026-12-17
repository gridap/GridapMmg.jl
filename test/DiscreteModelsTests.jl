# Gridap model <-> MMG mesh conversions
module DiscreteModelsTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling, get_face_entity, get_face_mask, get_tag_name, get_tag_entities, get_tag_from_name
using Gridap.Geometry: num_tags, num_dims, get_grid, get_grid_topology, UnstructuredDiscreteModel
using GridapMmg
using GridapMmg: Entities, delete_label, UNSET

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

@testset "delete_label" begin
  model = unit_square(4)
  face_labels = get_face_labeling(model)

  # 1. Remove "tag_1" whose entity (1) is shared with "boundary": entity 1 is kept
  new_labels = delete_label(face_labels, "tag_1")
  new_model = UnstructuredDiscreteModel(get_grid(model), get_grid_topology(model), new_labels)

  @test num_tags(new_labels) == num_tags(face_labels) - 1
  @test !("tag_1" in get_tag_name(new_labels))
  @test get_tag_entities(new_labels, "tag_2") == Int32[2]
  @test get_tag_entities(new_labels, "interior") == Int32[9]
  @test get_tag_entities(new_labels, "boundary") == Int32[1, 2, 3, 4, 5, 6, 7, 8]

  # Faces keep entity 1 because it is still referenced by "boundary"
  for d in 0:num_dims(face_labels)
    old_entities = get_face_entity(face_labels, d)
    new_entities = get_face_entity(new_labels, d)
    @test new_entities !== old_entities
    @test new_entities == old_entities
  end

  # Original face_labels is not mutated and no inner vectors are aliased
  @test "tag_1" in get_tag_name(face_labels)
  @test get_tag_entities(new_labels, "boundary") !== get_tag_entities(face_labels, "boundary")

  # Node previously in "tag_1" is still in "boundary" and constrained as a Dirichlet DOF
  @test get_face_mask(new_labels, "boundary", 0) == get_face_mask(face_labels, "boundary", 0)
  reffe = ReferenceFE(lagrangian, Float64, 1)
  V_old = TestFESpace(model, reffe; dirichlet_tags="boundary")
  V_new = TestFESpace(new_model, reffe; dirichlet_tags="boundary")
  @test num_dirichlet_dofs(V_new) == num_dirichlet_dofs(V_old)
  @test num_free_dofs(V_new) == num_free_dofs(V_old)

  # Remeshing after deleting a shared tag preserves remaining tags and boundary
  remeshed = remesh(new_model; hmax=0.1)
  @test !("tag_1" in get_tag_name(get_face_labeling(remeshed)))
  @test boundary_is_labeled(remeshed)
  @test fe_error(remeshed) < 1e-10

  # 2. Remove an exclusive tag ("interior", entity 9): its entity IS unset
  labels_no_interior = delete_label(face_labels, "interior")
  @test !("interior" in get_tag_name(labels_no_interior))
  @test get_tag_entities(labels_no_interior, "boundary") == Int32[1, 2, 3, 4, 5, 6, 7, 8]
  for d in 0:num_dims(face_labels)
    old_entities = get_face_entity(face_labels, d)
    new_entities = get_face_entity(labels_no_interior, d)
    @test new_entities == [e == Int32(9) ? Int32(UNSET) : e for e in old_entities]
  end

  # 3. Remove both "tag_1" and "boundary": entity 1 becomes unreferenced and is unset,
  #    while entities 2..8 remain because they are still referenced by "tag_2".."tag_8"
  labels_no_t1_bnd = delete_label(face_labels, ["tag_1", "boundary"])
  @test !("tag_1" in get_tag_name(labels_no_t1_bnd))
  @test !("boundary" in get_tag_name(labels_no_t1_bnd))
  @test get_tag_entities(labels_no_t1_bnd, "tag_2") == Int32[2]
  for d in 0:num_dims(face_labels)
    old_entities = get_face_entity(face_labels, d)
    new_entities = get_face_entity(labels_no_t1_bnd, d)
    @test new_entities == [e == Int32(1) ? Int32(UNSET) : e for e in old_entities]
  end

  # Sequential deletion matches simultaneous deletion
  labels_seq = delete_label(delete_label(face_labels, "tag_1"), "boundary")
  @test labels_seq.d_to_dface_to_entity == labels_no_t1_bnd.d_to_dface_to_entity
  @test labels_seq.tag_to_entities == labels_no_t1_bnd.tag_to_entities
  @test labels_seq.tag_to_name == labels_no_t1_bnd.tag_to_name

  # 4. Integer tag, multiple integer tags, duplicates, empty list, and error handling
  labels_by_id = delete_label(face_labels, 1)
  @test labels_by_id.d_to_dface_to_entity == new_labels.d_to_dface_to_entity
  @test labels_by_id.tag_to_entities == new_labels.tag_to_entities
  @test labels_by_id.tag_to_name == new_labels.tag_to_name

  bnd_id = get_tag_from_name(face_labels, "boundary")
  labels_multi_id = delete_label(face_labels, [1, bnd_id])
  @test labels_multi_id.d_to_dface_to_entity == labels_no_t1_bnd.d_to_dface_to_entity
  @test labels_multi_id.tag_to_entities == labels_no_t1_bnd.tag_to_entities
  @test labels_multi_id.tag_to_name == labels_no_t1_bnd.tag_to_name

  labels_dup = delete_label(face_labels, ["tag_1", "tag_1"])
  @test labels_dup.d_to_dface_to_entity == new_labels.d_to_dface_to_entity
  @test labels_dup.tag_to_entities == new_labels.tag_to_entities
  @test labels_dup.tag_to_name == new_labels.tag_to_name

  labels_empty = delete_label(face_labels, String[])
  @test labels_empty.d_to_dface_to_entity == face_labels.d_to_dface_to_entity
  @test labels_empty.tag_to_entities == face_labels.tag_to_entities
  @test labels_empty.tag_to_name == face_labels.tag_to_name
  @test labels_empty.d_to_dface_to_entity[1] !== face_labels.d_to_dface_to_entity[1]

  @test_throws ErrorException delete_label(face_labels, "unknown_tag")
  @test_throws BoundsError delete_label(face_labels, num_tags(face_labels) + 1)
end

end

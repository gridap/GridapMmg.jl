# remesh_levelset: body-fitted meshes from level sets
module LevelSetTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling
using GridapMmg

include("TestUtils.jl"); using .TestUtils

@testset "2D" begin
  model = unit_square(20)
  R = 0.3
  φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2) - R
  model2 = remesh_levelset(model, φ; hmax=0.05, hausd=1e-3)
  names = get_face_labeling(model2).tag_to_name
  @test names[1:end-3] == get_face_labeling(model).tag_to_name
  @test names[end-2:end] == ["interface", "inside", "outside"]
  Ωin, Ωout = Triangulation(model2; tags="inside"), Triangulation(model2; tags="outside")
  @test isapprox(measure(Ωin), π * R^2; rtol=1e-2)
  @test measure(Ωin) + measure(Ωout) ≈ 1
  # The tags of the original cells contain both sides
  @test measure(Triangulation(model2; tags="interior")) ≈ 1
  @test measure(BoundaryTriangulation(model2; tags="tag_5")) ≈ 1
  # The interface is a closed curve between both sides
  Γ = Triangulation(ReferenceFE{1}, model2; tags="interface")
  @test isapprox(measure(Γ), 2π * R; rtol=1e-2)
  @test measure(InterfaceTriangulation(Ωin, Ωout)) ≈ measure(Γ)
  @test tag_counts(model2, "interface")[1] == tag_counts(model2, "interface")[2]

  # Isovalue and tag names
  model3 = remesh_levelset(model, φ; isovalue=-0.1, inside="hole", outside="solid", interface="Γ", hmax=0.05)
  @test isapprox(measure(Triangulation(model3; tags="hole")), π * (R - 0.1)^2; rtol=2e-2)
  @test "Γ" in get_face_labeling(model3).tag_to_name
end

@testset "3D" begin
  # The interface is as accurate as the P1 interpolation of φ on the input mesh
  model = unit_cube(10)
  R = 0.3
  φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2 + (x[3] - 0.5)^2) - R
  model2 = remesh_levelset(model, φ; hmax=0.1, hausd=1e-3)
  Ωin = Triangulation(model2; tags="inside")
  @test isapprox(measure(Ωin), 4π * R^3 / 3; rtol=6e-2)
  @test measure(Triangulation(model2)) ≈ 1
  Γ = Triangulation(ReferenceFE{2}, model2; tags="interface")
  @test isapprox(measure(Γ), 4π * R^2; rtol=6e-2)
  @test measure(BoundaryTriangulation(model2; tags="tag_21")) ≈ 1
end

@testset "Several cell entities" begin
  model = unit_square(10)
  labels = get_face_labeling(model)
  cell_to_entity = Gridap.Geometry.get_face_entity(labels, 2)
  cell_to_x = map(xs -> sum(xs) / 3, Gridap.Geometry.get_cell_coordinates(Triangulation(model)))
  cell_to_entity[map(x -> x[1] < 0.5, cell_to_x)] .= 10
  Gridap.Geometry.add_tag!(labels, "left", [10])
  model2 = remesh_levelset(model, x -> x[2] - 0.5; hmax=0.05)
  # MMG relocates interface vertices slightly (it approximates the iso-line by a curve)
  @test isapprox(measure(Triangulation(model2; tags="inside")), 0.5; rtol=1e-4)
  @test measure(Triangulation(model2; tags="left")) ≈ 0.5
  @test isapprox(measure(Triangulation(model2; tags=["left", "inside"])), 0.75; rtol=1e-4)
  # Not supported in 3D (MMG 5.8 multi-material bug)
  model3 = unit_cube(2)
  Gridap.Geometry.get_face_entity(get_face_labeling(model3), 3)[1] = 99
  @test_throws ErrorException remesh_levelset(model3, x -> x[3] - 0.5)
end

@testset "Level set as FE function" begin
  model = unit_square(10)
  V = FESpace(model, ReferenceFE(lagrangian, Float64, 1))
  φh = interpolate(x -> x[1] - 0.5, V)
  model2 = remesh_levelset(model, φh)
  @test measure(Triangulation(model2; tags="inside")) ≈ 0.5
end

@testset "Adapt to a new level set (2D)" begin
  model0 = unit_square(20)
  φ1(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2) - 0.25
  φ2(x) = sqrt((x[1] - 0.55)^2 + (x[2] - 0.5)^2) - 0.35
  φ3(x) = sqrt((x[1] - 0.45)^2 + (x[2] - 0.5)^2) - 0.20

  model1 = remesh_levelset(model0, φ1; inside="in", outside="out", interface="Γ", hmax=0.04, hausd=1e-3)
  labels1_before = deepcopy(get_face_labeling(model1))

  model2 = remesh_levelset(model1, φ2; inside="in", outside="out", interface="Γ", adapt=true, hmax=0.04, hausd=1e-3)
  # Input model is not mutated
  @test get_face_labeling(model1).d_to_dface_to_entity == labels1_before.d_to_dface_to_entity
  @test get_face_labeling(model1).tag_to_entities == labels1_before.tag_to_entities
  # Tags and entity ids remain clean across adaptations
  @test get_face_labeling(model2).tag_to_name == get_face_labeling(model1).tag_to_name
  @test get_face_labeling(model2).tag_to_entities == get_face_labeling(model1).tag_to_entities

  Ωin, Ωout = Triangulation(model2; tags="in"), Triangulation(model2; tags="out")
  Γ = Triangulation(ReferenceFE{1}, model2; tags="Γ")
  @test isapprox(measure(Ωin), π * 0.35^2; rtol=2e-2)
  @test measure(Ωin) + measure(Ωout) ≈ 1
  @test measure(Triangulation(model2; tags="interior")) ≈ 1
  @test isapprox(measure(Γ), 2π * 0.35; rtol=2e-2)
  @test measure(InterfaceTriangulation(Ωin, Ωout)) ≈ measure(Γ)
  @test boundary_is_labeled(model2)
  @test fe_error(model2) < 1e-10

  # Repeated adaptation (3rd pass) using an FE function defined on model2
  V2 = FESpace(model2, ReferenceFE(lagrangian, Float64, 1))
  φ3h = interpolate(φ3, V2)
  model3 = remesh_levelset(model2, φ3h; inside="in", outside="out", interface="Γ", adapt=true, hmax=0.04, hausd=1e-3)
  @test get_face_labeling(model3).tag_to_entities == get_face_labeling(model1).tag_to_entities
  Ωin3, Ωout3 = Triangulation(model3; tags="in"), Triangulation(model3; tags="out")
  Γ3 = Triangulation(ReferenceFE{1}, model3; tags="Γ")
  @test isapprox(measure(Ωin3), π * 0.20^2; rtol=2e-2)
  @test isapprox(measure(Γ3), 2π * 0.20; rtol=2e-2)
  @test measure(InterfaceTriangulation(Ωin3, Ωout3)) ≈ measure(Γ3)
  @test boundary_is_labeled(model3)
  @test fe_error(model3) < 1e-10

  # User overrides for `angle` and `rmc` with `adapt=true`
  model3_override = remesh_levelset(model2, φ3h; inside="in", outside="out", interface="Γ", adapt=true, angle=1, rmc=-1.0, hmax=0.04, hausd=1e-3)
  @test isapprox(measure(Triangulation(model3_override; tags="in")), π * 0.20^2; rtol=2e-2)

  # Interface intersecting the outer boundary
  m_cut1 = remesh_levelset(model0, x -> x[1] - 0.3; hmax=0.05)
  m_cut2 = remesh_levelset(m_cut1, x -> x[2] - 0.6; adapt=true, hmax=0.05)
  @test isapprox(measure(Triangulation(m_cut2; tags="inside")), 0.6; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, m_cut2; tags="interface")), 1.0; rtol=1e-3)
  @test boundary_is_labeled(m_cut2)
  @test fe_error(m_cut2) < 1e-10

  # Empty side on first pass, non-empty on second pass
  m_empty = remesh_levelset(model0, x -> 1.0; hmax=0.08)
  m_nonempty = remesh_levelset(m_empty, x -> x[1] - 0.4; adapt=true, hmax=0.08)
  @test isapprox(measure(Triangulation(m_nonempty; tags="inside")), 0.4; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, m_nonempty; tags="interface")), 1.0; rtol=1e-3)

  # adapt=false (default) keeps existing entities and splits them again
  m_nested = remesh_levelset(m_cut1, x -> x[2] - 0.6; inside="in2", outside="out2", interface="Γ2", hmax=0.05)
  @test isapprox(measure(Triangulation(m_nested; tags="inside")), 0.3; rtol=1e-3)
  @test isapprox(measure(Triangulation(m_nested; tags="in2")), 0.6; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, m_nested; tags="interface")), 1.0; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, m_nested; tags="Γ2")), 1.0; rtol=1e-3)
end

@testset "Adapt to a new level set (3D)" begin
  model0 = unit_cube(8)
  φ1(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2 + (x[3] - 0.5)^2) - 0.25
  φ2(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2 + (x[3] - 0.5)^2) - 0.35

  model1 = remesh_levelset(model0, φ1; hmax=0.12, hausd=2e-3)
  model2 = remesh_levelset(model1, φ2; adapt=true, hmax=0.12, hausd=2e-3)
  @test get_face_labeling(model2).tag_to_name == get_face_labeling(model1).tag_to_name
  @test get_face_labeling(model2).tag_to_entities == get_face_labeling(model1).tag_to_entities
  Ωin, Ωout = Triangulation(model2; tags="inside"), Triangulation(model2; tags="outside")
  Γ = Triangulation(ReferenceFE{2}, model2; tags="interface")
  @test isapprox(measure(Ωin), 4π * 0.35^3 / 3; rtol=8e-2)
  @test measure(Ωin) + measure(Ωout) ≈ 1
  @test isapprox(measure(Γ), 4π * 0.35^2; rtol=8e-2)
  @test measure(InterfaceTriangulation(Ωin, Ωout)) ≈ measure(Γ)
  @test boundary_is_labeled(model2)
  @test fe_error(model2) < 1e-10

  # Interface intersecting the outer boundary in 3D
  m_cut1 = remesh_levelset(model0, x -> x[1] - 0.4; hmax=0.15)
  m_cut2 = remesh_levelset(m_cut1, x -> x[2] - 0.6; adapt=true, hmax=0.15)
  @test isapprox(measure(Triangulation(m_cut2; tags="inside")), 0.6; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{2}, m_cut2; tags="interface")), 1.0; rtol=1e-3)
  @test boundary_is_labeled(m_cut2)
  @test fe_error(m_cut2) < 1e-10

  # adapt=false (default) in 3D hits the multi-material error on an already-split model
  @test_throws ErrorException remesh_levelset(model1, φ2; hmax=0.12)
end

@testset "Adapt with multiple background materials (2D)" begin
  model = unit_square(10)
  labels = get_face_labeling(model)
  topo = Gridap.Geometry.get_grid_topology(model)
  X = Gridap.Geometry.get_vertex_coordinates(topo)
  cell_to_entity = Gridap.Geometry.get_face_entity(labels, 2)
  cell_to_x = map(xs -> sum(xs) / 3, Gridap.Geometry.get_cell_coordinates(Triangulation(model)))
  cell_to_entity[map(x -> x[1] < 0.5, cell_to_x)] .= 10
  for (f, vs) in enumerate(Gridap.Geometry.get_faces(topo, 1, 0))
    all(v -> X[v][1] < 0.5, vs) && (Gridap.Geometry.get_face_entity(labels, 1)[f] = 10)
  end
  for (v, x) in enumerate(X)
    x[1] < 0.5 && Gridap.Geometry.get_face_entity(labels, 0)[v] == 9 && (Gridap.Geometry.get_face_entity(labels, 0)[v] = 10)
  end
  Gridap.Geometry.add_tag!(labels, "left", [10])

  model1 = remesh_levelset(model, x -> x[2] - 0.5; hmax=0.05)
  model2 = remesh_levelset(model1, x -> x[2] - 0.3; adapt=true, hmax=0.05)
  @test get_face_labeling(model2).tag_to_name == get_face_labeling(model1).tag_to_name
  @test get_face_labeling(model2).tag_to_entities == get_face_labeling(model1).tag_to_entities
  @test isapprox(measure(Triangulation(model2; tags="inside")), 0.3; rtol=1e-3)
  @test isapprox(measure(Triangulation(model2; tags="left")), 0.5; rtol=1e-3)
  @test isapprox(measure(Triangulation(model2; tags=["left", "inside"])), 0.65; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, model2; tags="interface")), 1.0; rtol=1e-3)
end

@testset "Adapt with a fixed internal interface (3D)" begin
  model = unit_cube(4)
  labels = get_face_labeling(model)
  topo = Gridap.Geometry.get_grid_topology(model)
  X = Gridap.Geometry.get_vertex_coordinates(topo)
  face_to_entity = Gridap.Geometry.get_face_entity(labels, 2)
  for (f, vs) in enumerate(Gridap.Geometry.get_faces(topo, 2, 0))
    all(v -> X[v][1] == 0.5, vs) && (face_to_entity[f] = 30)
  end
  Gridap.Geometry.add_tag!(labels, "mid", [30])

  model1 = remesh_levelset(model, x -> x[3] - 0.4; hmax=0.15)
  model2 = remesh_levelset(model1, x -> x[3] - 0.6; adapt=true, hmax=0.15)
  @test isapprox(measure(Triangulation(ReferenceFE{2}, model2; tags="mid")), 1.0; rtol=1e-3)
  @test isapprox(measure(Triangulation(model2; tags="inside")), 0.6; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{2}, model2; tags="interface")), 1.0; rtol=1e-3)
  @test boundary_is_labeled(model2)
  @test fe_error(model2) < 1e-10
end

@testset "delete_label and untagged background cells" begin
  model0 = unit_square(10)
  model1 = remesh_levelset(model0, x -> x[1] - 0.3; hmax=0.08)
  labels1 = get_face_labeling(model1)
  l_del = GridapMmg.delete_label(labels1, ["inside", "outside", "interface"])
  @test !("interface" in l_del.tag_to_name)
  @test !("inside" in l_del.tag_to_name)
  @test !("outside" in l_del.tag_to_name)
  @test "interior" in l_del.tag_to_name
  # Exclusive interface entity unset; shared cell entities kept
  @test any(==(GridapMmg.UNSET), Gridap.Geometry.get_face_entity(l_del, 1))
  @test !any(==(GridapMmg.UNSET), Gridap.Geometry.get_face_entity(l_del, 2))

  # Model whose cells only have `inside`/`outside` (no background `"interior"` tag)
  l_no_bg = GridapMmg.delete_label(labels1, "interior")
  m_no_bg = Gridap.Geometry.UnstructuredDiscreteModel(
    Gridap.Geometry.get_grid(model1),
    Gridap.Geometry.get_grid_topology(model1),
    l_no_bg,
  )
  m_no_bg2 = remesh_levelset(m_no_bg, x -> x[2] - 0.6; adapt=true, hmax=0.08)
  @test isapprox(measure(Triangulation(m_no_bg2; tags="inside")), 0.6; rtol=1e-3)
  @test isapprox(measure(Triangulation(ReferenceFE{1}, m_no_bg2; tags="interface")), 1.0; rtol=1e-3)
  @test boundary_is_labeled(m_no_bg2)
end

end

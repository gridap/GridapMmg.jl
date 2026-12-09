# Surface meshes (MMGS): Dc = 2, Dp = 3
module SurfaceTests

using Test
using Gridap
using Gridap.Geometry: get_face_labeling
using GridapMmg
using GridapMmg: num_vertices, mmglib!

include("TestUtils.jl"); using .TestUtils

# The boundary of the unit cube, from the MeshData of a tetrahedral mesh
data = MeshData(unit_cube(2))
used = sort!(unique(vec(data.face_vertices[2])))
renumber = zeros(Int32, num_vertices(data))
renumber[used] .= 1:length(used)
surface = MeshData{2}(
  data.vertex_coordinates[used], data.vertex_refs[used], data.vertex_is_corner[used],
  [renumber[data.face_vertices[1]], renumber[data.face_vertices[2]]], data.face_refs[1:2])

m = MmgMesh(surface; hmax=0.1)
@test m isa MmgMesh{MMGS}
# Edge references survive (works around a bug of MMGS_Set_edges in MMG 5.8)
@test MeshData(m).face_refs[1] == surface.face_refs[1]
mmglib!(m)
model = MmgDiscreteModel(m)
@test model isa Gridap.Geometry.UnstructuredDiscreteModel{2,3}
Ω = Triangulation(model)
@test measure(Ω) ≈ 6
names = get_face_labeling(model).tag_to_name
@test all(i -> "cell_$i" in names, 21:26)
@test all(i -> "facet_$i" in names, 9:20)
@test all(i -> measure(Triangulation(model; tags="cell_$i")) ≈ 1, 21:26)
@test all(i -> measure(Triangulation(ReferenceFE{1}, model; tags="facet_$i")) ≈ 1, 9:20)

# Normals are unit and outward (MMGS keeps the orientation of the input)
n = get_normal_vector(Ω)
@test sum(∫(n ⋅ n) * Measure(Ω, 2)) ≈ 6
@test abs(sum(∫(n ⋅ VectorValue(1.0, 0.0, 0.0)) * Measure(Triangulation(model; tags="cell_21"), 2))) ≈ 0 atol=1e-10

# Surface Gridap models can be remeshed as any other
model2 = remesh(model; hmax=0.2)
@test measure(Triangulation(model2)) ≈ 6
@test get_face_labeling(model2).tag_to_name == names
@test all(i -> measure(Triangulation(model2; tags="cell_$i")) ≈ 1, 21:26)

end

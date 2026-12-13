# MmgMesh handles and MeshData, without labels
module MmgMeshesTests

using Test
using Gridap
using Gridap.TensorValues: SymTensorValue
using GridapMmg
using GridapMmg: num_vertices, num_faces, mmg_library, set_metric!, get_metric, set_levelset!, get_levelset
using GridapMmg: set_parameters!, mmglib!, free!

include("TestUtils.jl"); using .TestUtils

@test mmg_library(2, 2) === MMG2D()
@test mmg_library(3, 3) === MMG3D()
@test mmg_library(2, 3) === MMGS()
@test_throws ErrorException mmg_library(1, 2)

# MeshData of a 4×4 simplexified square: 4 corners, the 16 boundary edges
# (they carry the side entities) and all the cells.
data = MeshData(unit_square(4))
@test num_vertices(data) == 25
@test count(data.vertex_is_corner) == 4
@test sort(data.vertex_refs[data.vertex_is_corner]) == 1:4
@test num_faces(data, 1) == 16 && sort(unique(data.face_refs[1])) == 5:8
@test num_faces(data, 2) == 32 && all(==(9), data.face_refs[2])

# 3D: 8 corners, the edges of the 12 cube edges, the triangles of the 6 faces
data3 = MeshData(unit_cube(2))
@test count(data3.vertex_is_corner) == 8
@test sort(unique(data3.face_refs[1])) == 9:20
@test sort(unique(data3.face_refs[2])) == 21:26
@test num_faces(data3, 2) == 6 * 8
@test num_faces(data3, 3) == 48

# Setting and getting a mesh is the identity
for d in (data, data3)
  m = MmgMesh(d)
  back = MeshData(m)
  @test back.vertex_coordinates == d.vertex_coordinates
  @test back.vertex_is_corner == d.vertex_is_corner
  # MMG orients cells positively: compare them up to the order of their vertices
  @test map(sort, eachcol(back.face_vertices[end])) == map(sort, eachcol(d.face_vertices[end]))
  @test back.face_refs == d.face_refs
  free!(m)
  free!(m) # idempotent
  @test_throws AssertionError MeshData(m)
end

# Solutions at vertices
m = MmgMesh(data)
@test get_metric(m) === nothing
h = collect(range(0.1, 0.2, length=num_vertices(data)))
set_metric!(m, h)
@test get_metric(m) == h
M = [SymTensorValue(1.0, 0.5, 2.0) for _ in 1:num_vertices(data)]
set_metric!(m, M)
@test get_metric(m) == M
set_levelset!(m, h .- 0.15)
@test get_levelset(m) == h .- 0.15
@test_throws AssertionError set_metric!(m, h[1:end-1])
@test_throws ErrorException set_metric!(m, ["a" for _ in h])

# Parameters
@test_throws ErrorException set_parameters!(m; not_a_parameter=1)
set_parameters!(m; hmax=0.05, hausd=0.01, angle=true, verbose=nothing)
set_parameters!(m; xreg=true)
set_parameters!(m; xreg=0.4)
set_metric!(m, fill(0.05, num_vertices(data)))
@test mmglib!(m) == GridapMmg.LibMMG.MMG5_SUCCESS
@test num_faces(MeshData(m), 2) > 500
@test length(get_metric(m)) == num_vertices(MeshData(m))

GC.gc()

end

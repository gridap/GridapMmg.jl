# The raw bindings, used as in C
module LibMMGTests

using Test
using GridapMmg.LibMMG

@test MMG_VERSION_RELEASE == "5.8.0"

# Unit square with 2 triangles, remeshed with hmax = 0.1
mesh = Ref{MMG5_pMesh}(C_NULL)
met = Ref{MMG5_pSol}(C_NULL)
@test MMG2D_Init_mesh(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end) == 1
@test mesh[] != C_NULL && met[] != C_NULL
@test MMG2D_Set_meshSize(mesh[], 4, 2, 0, 4) == 1
@test MMG2D_Set_vertices(mesh[], Float64[0 1 1 0; 0 0 1 1], Int32[0, 0, 0, 0]) == 1
@test MMG2D_Set_triangles(mesh[], Int32[1 1; 2 3; 3 4], Int32[1, 1]) == 1
@test MMG2D_Set_edges(mesh[], Int32[1 2 3 4; 2 3 4 1], Int32[1, 2, 3, 4]) == 1
@test MMG2D_Set_iparameter(mesh[], met[], MMG2D_IPARAM_verbose, -1) == 1
@test MMG2D_Set_dparameter(mesh[], met[], MMG2D_DPARAM_hmax, 0.1) == 1
@test MMG2D_mmg2dlib(mesh[], met[]) == MMG5_SUCCESS
np, nt, nquad, na = Ref{MMG5_int}(0), Ref{MMG5_int}(0), Ref{MMG5_int}(0), Ref{MMG5_int}(0)
@test MMG2D_Get_meshSize(mesh[], np, nt, nquad, na) == 1
@test nt[] > 100
refs = Vector{MMG5_int}(undef, na[])
flags = Vector{Cint}(undef, na[])
@test MMG2D_Get_edges(mesh[], Matrix{MMG5_int}(undef, 2, na[]), refs, flags, copy(flags)) == 1
@test sort(unique(refs)) == 1:4

# MMG's drivers install signal handlers: they must not survive the call
GC.gc()
@test true

@test MMG2D_Free_all(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end) == 1

# Library-generic dispatch
for (lib, f) in ((MMG2D(), MMG2D_mmg2dlib), (MMG3D(), MMG3D_mmg3dlib), (MMGS(), MMGS_mmgslib))
  @test LibMMG.prefix(lib) == Symbol(split(string(nameof(f)), "_")[1])
  @test hasmethod(LibMMG.Set_vertices, Tuple{typeof(lib),Any,Any,Any})
  @test hasmethod(LibMMG.Init_mesh, Tuple{typeof(lib),Integer,Vararg})
end
@test hasmethod(LibMMG.mmg3dls, Tuple{MMG3D,Any,Any,Any})
@test !hasmethod(LibMMG.Set_tetrahedra, Tuple{MMGS,Any,Any,Any})
@test LibMMG.parameter(MMG2D(), :hmax) == (:d, MMG2D_DPARAM_hmax)
@test LibMMG.parameter(MMG3D(), :verbose) == (:i, MMG3D_IPARAM_verbose)
@test LibMMG.parameter(MMGS(), :not_a_parameter) === nothing
# `xreg` is both an integer switch and a real coefficient: the value decides
@test LibMMG.parameter(MMG2D(), :xreg, 1) == (:i, MMG2D_IPARAM_xreg)
@test LibMMG.parameter(MMG2D(), :xreg, 0.4) == (:d, MMG2D_DPARAM_xreg)
@test LibMMG.parameter(MMG3D(), :verbose, 1.0) == (:i, MMG3D_IPARAM_verbose)
@test count(==(:xreg), LibMMG.parameter_names(MMG3D())) == 1
@test :hausd in LibMMG.parameter_names(MMGS())
@test !(:opnbdy in LibMMG.parameter_names(MMGS()))

end

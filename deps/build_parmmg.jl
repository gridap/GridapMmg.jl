# Build ParMmg from source and point GridapMmg to it, until a ParMmg_jll exists.
#
# Usage (from the package root):
#
#     julia --project=deps -e 'using Pkg; Pkg.instantiate()'
#     julia --project=deps deps/build_parmmg.jl [--prefix=DIR] [--project=ENV] [--mmg=DIR|jll]
#
# - `--prefix`: install directory (default: `deps/local/parmmg`).
# - `--project`: the environment whose `LocalPreferences.toml` receives the
#   preferences (default: the GridapMmg package, which covers its tests). Pass
#   the environment where you use GridapMmg.
# - `--mmg`: the MMG installation that ParMmg links to (default:
#   `deps/local/mmg`, built with `deps/build_mmg.jl` if missing). `jll` uses the
#   MMG_jll artifact, which needs a build with the private headers (not
#   5.8.0+0). Any other MMG 5.8 install with the private headers works.
#
# ParMmg is linked dynamically to that MMG, and GridapMmg is set to use the same
# one (`use_mmg_library`), so the process holds a single MMG. ParMmg must be
# compiled with the same `USE_SCOTCH` setting as MMG (otherwise ParMmg crashes
# during load balancing): it is detected from the MMG library.
#
# ParMmg is built against the MPI library that MPI.jl uses (`MPIPreferences`):
# the default `MPICH_jll`, or a system MPI (`MPIPreferences.use_system_binary()`).
# Requires git, cmake, make and C/C++ compilers.

using Preferences
using MPIPreferences
using MPICH_jll
using METIS_jll
using Base.Libc.Libdl: dlopen, dlsym, dllist, dlext
include(joinpath(@__DIR__, "common.jl"))

options = parse_options(Dict(
  "prefix" => joinpath(LOCAL, "parmmg"), "project" => ROOT, "mmg" => joinpath(LOCAL, "mmg")))
prefix = abspath(options["prefix"])
project = options["project"]

# 1. MMG
if options["mmg"] == "jll"
  using MMG_jll   # also loads its dependencies (SCOTCH, Elas)
  mmg = MMG_jll.artifact_dir
else
  mmg = abspath(options["mmg"])
  if !isdir(mmg) && mmg == joinpath(LOCAL, "mmg")
    run(`$(Base.julia_cmd()) --project=$(Base.active_project()) $(joinpath(@__DIR__, "build_mmg.jl")) --prefix=$mmg --project=$project`)
  end
end
isfile(joinpath(mmg, "include", "mmg", "mmg3d", "libmmg3d_private.h")) ||
  error("The MMG install in $mmg lacks the private headers that ParMmg needs. Build one with deps/build_mmg.jl.")

# Whether MMG uses SCOTCH: look a SCOTCH function up through libmmg's dependencies
libmmg = dlopen(find_library_in_prefix(mmg, "libmmg"))
use_scotch = !isnothing(dlsym(libmmg, :SCOTCH_graphInit; throw_error=false))
scotch = use_scotch ? dirname(only(unique(dirname.(filter(l -> occursin(r"libscotch\.", l), dllist()))))) : ""
@info "MMG in $mmg $(use_scotch ? "uses SCOTCH from $scotch" : "does not use SCOTCH")"

# Libraries ParMmg depends on, directly or through MMG, that the linker and the
# loader must find: those loaded with libmmg from Julia artifacts, plus METIS.
libdirs = unique([joinpath(mmg, "lib"); joinpath(METIS_jll.artifact_dir, "lib");
  [dirname(l) for l in dllist() if any(d -> startswith(l, joinpath(d, "artifacts")), DEPOT_PATH)]])

# 2. MPI compilers, headers and libraries for CMake
function mpi_cmake_args()
  if MPIPreferences.binary == "MPICH_jll"
    dir = MPICH_jll.artifact_dir
    inc, lib = joinpath(dir, "include"), joinpath(dir, "lib")
    push!(libdirs, lib)
    [
      "-DMPI_C_INCLUDE_PATH=$inc", "-DMPI_C_LIB_NAMES=mpi", "-DMPI_mpi_LIBRARY=$(joinpath(lib, "libmpi.$dlext"))",
      "-DMPI_CXX_INCLUDE_PATH=$inc", "-DMPI_CXX_LIB_NAMES=mpicxx;mpi", "-DMPI_mpicxx_LIBRARY=$(joinpath(lib, "libmpicxx.$dlext"))",
      "-DMPI_Fortran_INCLUDE_PATH=$inc", "-DMPI_Fortran_LIB_NAMES=mpifort;mpi", "-DMPI_mpifort_LIBRARY=$(joinpath(lib, "libmpifort.$dlext"))",
      "-DMPIEXEC_EXECUTABLE=$(joinpath(dir, "bin", "mpiexec"))",
    ]
  elseif MPIPreferences.binary == "system"
    String[]   # CMake finds the system MPI through its compiler wrappers
  else
    error("Unsupported MPI binary `$(MPIPreferences.binary)`: use MPICH_jll (default) or a system MPI.")
  end
end
mpi_args = mpi_cmake_args()

# 3. ParMmg, shared, linked to libmmg
rpath_link = join(("-Wl,-rpath-link,$d" for d in libdirs), " ")
src = clone("https://github.com/MmgTools/ParMmg.git", PARMMG_VERSION, joinpath(LOCAL, "src", "ParMmg-$PARMMG_VERSION"))
build = joinpath(LOCAL, "build", "parmmg")
rm(build; force=true, recursive=true)   # the MMG it links to may have changed
cmake(src, build, [
  "-DCMAKE_INSTALL_PREFIX=$prefix",
  "-DBUILD=PMMG", "-DBUILD_SHARED_LIBS=ON", "-DLIBPARMMG_SHARED=ON", "-DLIBPARMMG_STATIC=OFF",
  "-DDOWNLOAD_MMG=OFF", "-DMMG_DIR=$mmg",
  "-DDOWNLOAD_METIS=OFF", "-DMETIS_DIR=$(METIS_jll.artifact_dir)",
  "-DUSE_SCOTCH=$(use_scotch ? "ON" : "OFF")", (use_scotch ? ["-DSCOTCH_DIR=$scotch"] : String[])...,
  "-DUSE_VTK=OFF", "-DUSE_ELAS=OFF",
  "-DCMAKE_INSTALL_RPATH=$(join(libdirs, ';'))",
  "-DCMAKE_SHARED_LINKER_FLAGS=$rpath_link", "-DCMAKE_EXE_LINKER_FLAGS=$rpath_link",
  mpi_args...,
])

# 4. Preferences: GridapMmg uses the MMG that ParMmg links to
use_mmg_library(options["mmg"] == "jll" ? nothing : mmg; project)
use_parmmg_library(prefix; project)

# Build ParMmg from source and point GridapMmg to it, until a ParMmg_jll exists.
#
# Usage (from the package root):
#
#     julia --project=deps/parmmg deps/build_parmmg.jl [prefix] [project]
#
# - `prefix`: install directory (default: `deps/parmmg/install`).
# - `project`: the environment whose `LocalPreferences.toml` receives the
#   `libparmmg` preference of GridapMmg (default: the GridapMmg package, which
#   covers its tests). Pass the environment where you use GridapMmg.
#
# ParMmg is built against the MPI library that MPI.jl uses (`MPIPreferences`):
# the default `MPICH_jll`, or a system MPI (`MPIPreferences.use_system_binary()`).
# Requires git, cmake, make and C/C++ compilers.

using MPIPreferences
using MPICH_jll
using METIS_jll
using Preferences
using UUIDs

const GRIDAPMMG_UUID = UUID("4f17739d-5259-479d-94b3-ad517d38bc9b")
const PARMMG_VERSION = "v1.5.0"
const MMG_VERSION = "v5.8.0"   # ParMmg's, and MMG_jll's

const ROOT = dirname(@__DIR__)
prefix = abspath(get(ARGS, 1, joinpath(@__DIR__, "parmmg", "install")))
project = abspath(get(ARGS, 2, ROOT))
work = joinpath(dirname(prefix), "build")
mkpath(work)

run_in(dir, cmd) = run(setenv(cmd; dir))

function clone(url, tag, dir)
  isdir(dir) || run(`git clone --quiet --depth 1 --branch $tag $url $dir`)
  return dir
end

# MPI compilers, headers and libraries for CMake
function mpi_cmake_args()
  if MPIPreferences.binary == "MPICH_jll"
    inc, lib = joinpath(MPICH_jll.artifact_dir, "include"), joinpath(MPICH_jll.artifact_dir, "lib")
    [
      "-DMPI_C_INCLUDE_PATH=$inc", "-DMPI_C_LIB_NAMES=mpi", "-DMPI_mpi_LIBRARY=$(joinpath(lib, "libmpi.so"))",
      "-DMPI_CXX_INCLUDE_PATH=$inc", "-DMPI_CXX_LIB_NAMES=mpicxx;mpi", "-DMPI_mpicxx_LIBRARY=$(joinpath(lib, "libmpicxx.so"))",
      "-DMPI_Fortran_INCLUDE_PATH=$inc", "-DMPI_Fortran_LIB_NAMES=mpifort;mpi", "-DMPI_mpifort_LIBRARY=$(joinpath(lib, "libmpifort.so"))",
      "-DMPIEXEC_EXECUTABLE=$(joinpath(MPICH_jll.artifact_dir, "bin", "mpiexec"))",
      "-DCMAKE_INSTALL_RPATH=$(joinpath(METIS_jll.artifact_dir, "lib"));$lib",
    ]
  elseif MPIPreferences.binary == "system"
    # CMake finds the system MPI through its compiler wrappers
    ["-DCMAKE_INSTALL_RPATH=$(joinpath(METIS_jll.artifact_dir, "lib"))"]
  else
    error("Unsupported MPI binary `$(MPIPreferences.binary)`: use MPICH_jll (default) or a system MPI.")
  end
end

# 1. MMG, static and position independent, with what ParMmg needs
mmg_src = clone("https://github.com/MmgTools/mmg.git", MMG_VERSION, joinpath(work, "mmg"))
mmg_install = joinpath(work, "mmg-install")
run(`cmake -S $mmg_src -B $(joinpath(work, "mmg-build")) -DCMAKE_BUILD_TYPE=Release
     -DCMAKE_INSTALL_PREFIX=$mmg_install -DBUILD=MMG -DBUILD_SHARED_LIBS=OFF -DLIBMMG_STATIC=ON
     -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DPMMG_CALL=ON -DMMG_INSTALL_PRIVATE_HEADERS=ON
     -DUSE_POINTMAP=ON -DUSE_SCOTCH=OFF -DUSE_ELAS=OFF -DUSE_VTK=OFF -DBUILD_TESTING=OFF`)
run(`cmake --build $(joinpath(work, "mmg-build")) --parallel $(Sys.CPU_THREADS)`)
run(`cmake --install $(joinpath(work, "mmg-build"))`)

# 2. ParMmg, shared, with the MMG symbols kept private
parmmg_src = clone("https://github.com/MmgTools/ParMmg.git", PARMMG_VERSION, joinpath(work, "ParMmg"))
linker_flags = Sys.islinux() ? "-Wl,--exclude-libs,ALL" : ""
run(`cmake -S $parmmg_src -B $(joinpath(work, "parmmg-build")) -DCMAKE_BUILD_TYPE=Release
     -DCMAKE_INSTALL_PREFIX=$prefix -DCMAKE_SHARED_LINKER_FLAGS=$linker_flags
     -DBUILD_SHARED_LIBS=ON -DLIBPARMMG_STATIC=OFF -DBUILD=PMMG
     -DDOWNLOAD_MMG=OFF -DMMG_DIR=$mmg_install -DDOWNLOAD_METIS=OFF -DMETIS_DIR=$(METIS_jll.artifact_dir)
     -DUSE_SCOTCH=OFF -DUSE_VTK=OFF -DUSE_ELAS=OFF $(mpi_cmake_args())`)
run(`cmake --build $(joinpath(work, "parmmg-build")) --parallel $(Sys.CPU_THREADS)`)
run(`cmake --install $(joinpath(work, "parmmg-build"))`)

# 3. Preference
lib = joinpath(prefix, "lib", "libparmmg." * Base.Libc.Libdl.dlext)
isfile(lib) || error("Build finished, but $lib was not found")
Base.ACTIVE_PROJECT[] = project
set_preferences!(GRIDAPMMG_UUID, "libparmmg" => lib; force=true)
@info "ParMmg installed in $prefix. Set the `libparmmg` preference of GridapMmg in $(joinpath(project, "LocalPreferences.toml")). Restart Julia to use it."

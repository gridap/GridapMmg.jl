using BinaryBuilder
using Base.BinaryPlatforms
const YGGDRASIL_DIR = "../.."
include(joinpath(YGGDRASIL_DIR, "platforms", "mpi.jl"))

name = "ParMmg"
version = v"1.5.0"

# ParMmg needs a build of MMG with its private headers and with `PMMG_CALL` and
# `USE_POINTMAP` on, which MMG_jll is not; it is linked statically. Same
# version as MMG_jll.
mmg_version = v"5.8.0"

sources = [
    GitSource("https://github.com/MmgTools/ParMmg.git",
              "cd8a6e340e466e857b0bb9952f115d8999337167";
              tag="v$(version)"),
    GitSource("https://github.com/MmgTools/mmg.git",
              "4d8232c8aebfed877935d75d4d4a67e850962422";
              tag="v$(mmg_version)"),
    DirectorySource("./bundled"),
]

script = raw"""
# MMG and ParMmg compile a `genheader` program and run it at build time to
# generate their Fortran headers, which fails when cross-compiling. Both are
# plain C files: build them for the host and put them on the PATH, where CMake
# looks for them when cross-compiling.
mkdir -pv ${host_bindir}
${HOSTCC} -o ${host_bindir}/genheader ${WORKSPACE}/srcdir/mmg/scripts/genheader.c
${HOSTCC} -o ${host_bindir}/genheader_pmmg ${WORKSPACE}/srcdir/ParMmg/scripts/genheader.c

# Old glibc hides the `PRId32` & co. macros from C++ unless
# `__STDC_FORMAT_MACROS` is defined.
export CXXFLAGS="-D__STDC_FORMAT_MACROS"

cd ${WORKSPACE}/srcdir/mmg
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${WORKSPACE}/mmg \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD=MMG \
    -DBUILD_SHARED_LIBS=OFF \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DPMMG_CALL=ON \
    -DMMG_INSTALL_PRIVATE_HEADERS=ON \
    -DUSE_POINTMAP=ON \
    -DUSE_SCOTCH=OFF \
    -DUSE_ELAS=OFF \
    -DUSE_VTK=OFF
cmake --build build --parallel ${nproc}
cmake --install build

cd ${WORKSPACE}/srcdir/ParMmg
atomic_patch -p1 ${WORKSPACE}/srcdir/patches/mpi-check-non-constant-error-codes.patch
atomic_patch -p1 ${WORKSPACE}/srcdir/patches/mallinfo-glibc-only.patch
# `FindMETIS.cmake` runs a test program for `sizeof(idx_t)`, which is
# impossible when cross-compiling. The default METIS_jll library has 32-bit
# integers, so pre-seed the result of the `check_c_source_runs` call.

# Hide the symbols of the static MMG, so that libparmmg can be loaded together
# with MMG_jll's libraries.
if [[ "${target}" != *-apple-* ]]; then
    LINKER_FLAGS="-Wl,--exclude-libs,libmmg.a"
fi
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_SHARED_LINKER_FLAGS="${LINKER_FLAGS}" \
    -DMPI_HOME=${prefix} \
    -DBUILD_SHARED_LIBS=ON \
    -DLIBPARMMG_SHARED=ON \
    -DDOWNLOAD_MMG=OFF \
    -DMMG_DIR=${WORKSPACE}/mmg \
    -DDOWNLOAD_METIS=OFF \
    -DMETIS_DIR=${prefix} \
    -DMETIS_idx_t_4_EXITCODE=0 \
    -DMETIS_idx_t_4_EXITCODE__TRYRUN_OUTPUT="" \
    -DUSE_SCOTCH=OFF \
    -DUSE_VTK=OFF \
    -DUSE_ELAS=OFF
cmake --build build --parallel ${nproc}
cmake --install build
# The headers of ParMmg include these headers of MMG, which differ from
# MMG_jll's: `USE_POINTMAP` changes the layout of `MMG5_Point`.
install -Dvm 644 -t ${includedir}/mmg/common \
    ${WORKSPACE}/mmg/include/mmg/common/{libmmgtypes,mmgcmakedefines,mmgversion}.h
install_license LICENSE COPYING COPYING.LESSER
install -Dvm 644 ${WORKSPACE}/srcdir/mmg/LICENSE ${prefix}/share/licenses/ParMmg/LICENSE.mmg
"""

augment_platform_block = """
    using Base.BinaryPlatforms
    $(MPI.augment)
    augment_platform!(platform::Platform) = augment_mpi!(platform)
"""

platforms = supported_platforms()
platforms, dependencies = MPI.augment_platforms(platforms)

products = [
    LibraryProduct("libparmmg", :libparmmg),
    ExecutableProduct("parmmg_O3", :parmmg_O3),
]

append!(dependencies, [
    # For libgcc_s (C++ code), and libatomic (OpenMPI's link flags). On Windows,
    # its `libmsvcrt.a` would shadow mingw-w64's when linking with `-L${libdir}`.
    # Julia 1.10 ships 1.0.5. 1.3.0 is the oldest release with riscv64 artifacts.
    Dependency("CompilerSupportLibraries_jll", v"1.3.0"; compat="1.0.5",
               platforms=filter(!Sys.iswindows, platforms)),
    Dependency("METIS_jll"; compat="5.1.3"),
])

# Keep MPItrampoline from loading `mpiwrapper.so` when the audit dlopens the products.
ENV["MPITRAMPOLINE_DELAY_INIT"] = "1"

# The MPI JLLs ship only libgfortran5 builds, which GCC 8 or newer selects.
build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies;
               augment_platform_block, julia_compat="1.10", preferred_gcc_version=v"8")

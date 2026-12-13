# Build MMG from source and make GridapMmg use it instead of the MMG_jll artifact.
#
# Usage (from the package root):
#
#     julia --project=deps -e 'using Pkg; Pkg.instantiate()'
#     julia --project=deps deps/build_mmg.jl [--prefix=DIR] [--project=ENV]
#
# - `--prefix`: install directory (default: `deps/local/mmg`).
# - `--project`: the environment whose `LocalPreferences.toml` receives the
#   preferences (default: the GridapMmg package, which covers its tests). Pass
#   the environment where you use GridapMmg.
#
# The build differs from the MMG_jll one (MMG 5.8.0+0) in that:
# - the library functions do not install signal handlers
#   (`deps/patches/mmg-lib-no-signal-handlers.patch`), which break Julia;
# - the private headers are installed, so that ParMmg can be built against it
#   (`deps/build_parmmg.jl`);
# - it does not use SCOTCH (nor Elas). ParMmg must be built with the same
#   `USE_SCOTCH` setting: `deps/build_parmmg.jl` checks it.
#
# Then it sets the `lib*_path` preferences of MMG_jll (see
# `GridapMmg.use_mmg_library`). To go back to MMG_jll, remove them with
# `use_mmg_library(nothing)` or by hand. Requires git, cmake, make and a C compiler.

using Preferences
include(joinpath(@__DIR__, "common.jl"))

options = parse_options(Dict("prefix" => joinpath(LOCAL, "mmg"), "project" => ROOT))
prefix = abspath(options["prefix"])

src = clone("https://github.com/MmgTools/mmg.git", MMG_VERSION, joinpath(LOCAL, "src", "mmg-$MMG_VERSION"))
for patch in readdir(joinpath(@__DIR__, "patches"); join=true)
  startswith(basename(patch), "mmg-") || continue
  if success(`git -C $src apply --check $patch`)
    run(`git -C $src apply $patch`)
  elseif !success(`git -C $src apply --reverse --check $patch`)
    error("Patch $patch does not apply to $src")
  end   # else: already applied
end

cmake(src, joinpath(LOCAL, "build", "mmg"), [
  "-DCMAKE_INSTALL_PREFIX=$prefix",
  "-DBUILD_SHARED_LIBS=ON",
  "-DLIBMMG_STATIC=OFF", "-DLIBMMG2D_STATIC=OFF", "-DLIBMMG3D_STATIC=OFF", "-DLIBMMGS_STATIC=OFF",
  "-DMMG_INSTALL_PRIVATE_HEADERS=ON",
  "-DUSE_SCOTCH=OFF", "-DUSE_ELAS=OFF", "-DUSE_VTK=OFF",
  "-DBUILD_TESTING=OFF",
])

use_mmg_library(prefix; project=options["project"])

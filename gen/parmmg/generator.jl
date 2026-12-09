# Generates `ext/GridapMmgDistributedExt/LibParMmg/libparmmg_api.jl`, the raw
# Julia bindings of the ParMmg C API.
#
# Usage (from the package root):
#
#     PARMMG_DIR=/path/to/parmmg/install julia --project=gen gen/parmmg/generator.jl
#
# `PARMMG_DIR` is the ParMmg install prefix (with `include/parmmg`); it
# defaults to the one of the `libparmmg` preference of GridapMmg (see
# `deps/build_parmmg.jl`). Re-run after updating ParMmg.

using Clang.Generators
using MPICH_jll
using TOML

cd(@__DIR__)

function parmmg_dir()
  haskey(ENV, "PARMMG_DIR") && return ENV["PARMMG_DIR"]
  prefs = joinpath(@__DIR__, "..", "..", "LocalPreferences.toml")
  isfile(prefs) || error("Set PARMMG_DIR to the ParMmg install prefix")
  lib = TOML.parsefile(prefs)["GridapMmg"]["libparmmg"]
  return dirname(dirname(lib))
end

const INCLUDE_DIR = normpath(parmmg_dir(), "include")
const HEADERS = [joinpath(INCLUDE_DIR, "parmmg", h) for h in ("libparmmg.h", "libparmmgtypes.h")]

options = load_options(joinpath(@__DIR__, "generator.toml"))

# The headers document the Fortran interface of every function. It is noise
# for Julia users.
is_fortran_remark(paragraph) = occursin("Fortran interface", paragraph) || startswith(lstrip(paragraph), "> ")
options["general"]["callback_documentation"] = (node, doc) -> filter(!is_fortran_remark, doc)

# Only the ParMmg API is emitted. The MPI and MMG headers it includes are
# passed as system headers, which are parsed but not wrapped: MPI types come
# from MPI.jl (see prologue.jl), and the few MMG constants the API uses (e.g.
# `MMG5_Vertex`, `MMG5_Tensor`) from GridapMmg.LibMMG. ParMmg installs the MMG
# headers next to its own, hence the symlink to isolate them.
mmg_include = mktempdir()
symlink(joinpath(INCLUDE_DIR, "mmg"), joinpath(mmg_include, "mmg"))
args = get_default_args()
push!(args, "-I$(INCLUDE_DIR)/parmmg", "-isystem$(mmg_include)", "-isystem$(joinpath(MPICH_jll.artifact_dir, "include"))")

ctx = create_context(HEADERS, args, options)
build!(ctx)

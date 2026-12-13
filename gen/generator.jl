# Generates `src/LibMMG/libmmg_api.jl`, the raw Julia bindings of the MMG C API.
#
# Usage (from the package root):
#
#     julia --project=gen gen/generator.jl
#
# The headers are taken from the `MMG_jll` artifact, so the bindings always
# match the binaries the package links against. Re-run after bumping MMG_jll.

using Clang.Generators
using MMG_jll

cd(@__DIR__)

const INCLUDE_DIR = normpath(MMG_jll.artifact_dir, "include")
const HEADERS = [joinpath(INCLUDE_DIR, "mmg", lib, "lib$(lib).h") for lib in ("mmg2d", "mmg3d", "mmgs")]

# Functions that install signal handlers with `signal()`, which break Julia (see
# `src/LibMMG/signals.jl`). This is the list of the exported functions that call
# `signal@plt` in MMG 5.8 (unpatched: the builds of `deps/build_mmg.jl` have
# none, and the wrapper is then a harmless save and restore), found with
#   objdump -d libmmg*.so | awk '/^[0-9a-f]+ <.*>:$/ {fn=$2} /call.*<signal@plt>/ {print fn}' | sort -u
# Check it again after bumping MMG_jll.
const SIGNAL_INSTALLING_FUNCTIONS = Set([
  :MMG2D_mmg2dlib, :MMG2D_mmg2dls, :MMG2D_mmg2dmesh, :MMG2D_mmg2dmov,
  :MMG3D_mmg3dlib, :MMG3D_mmg3dls, :MMG3D_mmg3dmov, :MMG3D_mmg3dcheck,
  :MMGS_mmgslib, :MMGS_mmgsls,
])

options = load_options(joinpath(@__DIR__, "generator.toml"))

# The MMG headers document the Fortran interface of every function in a
# `\remark Fortran interface: ...` paragraph. It is noise for Julia users.
is_fortran_remark(paragraph) = occursin("Fortran interface", paragraph) || startswith(lstrip(paragraph), "> ")
options["general"]["callback_documentation"] = (node, doc) -> filter(!is_fortran_remark, doc)

args = get_default_args()
push!(args, "-I$(INCLUDE_DIR)")

ctx = create_context(HEADERS, args, options)
build!(ctx, BUILDSTAGE_NO_PRINTING)

# Wrap the body of the signal-installing functions in `preserve_signal_handlers`.
wrapped = Set{Symbol}()
for node in get_nodes(ctx.dag)
  node.id in SIGNAL_INSTALLING_FUNCTIONS || continue
  for ex in node.exprs
    Meta.isexpr(ex, :function) || continue
    stmts = filter(x -> !(x isa LineNumberNode), ex.args[2].args)
    closure = Expr(:->, Expr(:tuple), Expr(:block, stmts...))
    ex.args[2] = Expr(:block, Expr(:do, :(preserve_signal_handlers()), closure))
    push!(wrapped, node.id)
  end
end
missing_functions = setdiff(SIGNAL_INSTALLING_FUNCTIONS, wrapped)
isempty(missing_functions) || error("Functions to protect not found in the headers: $missing_functions")

build!(ctx, BUILDSTAGE_PRINTING_ONLY)

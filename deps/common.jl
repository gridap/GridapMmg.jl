# Shared by build_mmg.jl and build_parmmg.jl

# use_mmg_library, use_parmmg_library, find_library_in_prefix
include(joinpath(@__DIR__, "..", "src", "Libraries.jl"))

const ROOT = dirname(@__DIR__)
const LOCAL = joinpath(@__DIR__, "local")
const MMG_VERSION = "v5.8.0"
const PARMMG_VERSION = "v1.5.0"

"""
    parse_options(defaults) -> Dict{String,String}

Read `--key=value` arguments from `ARGS`; the keys are those of `defaults`.
"""
function parse_options(defaults::Dict{String,String})
  options = copy(defaults)
  for arg in ARGS
    m = match(r"^--([a-z-]+)=(.*)$", arg)
    (isnothing(m) || !haskey(defaults, m[1])) && error("Unknown argument `$arg`. Options: $(join(("--$k=..." for k in keys(defaults)), ", "))")
    options[m[1]] = m[2]
  end
  return options
end

function clone(url, tag, dir)
  isdir(dir) || run(`git clone --quiet --depth 1 --branch $tag $url $dir`)
  return dir
end

function cmake(src, build, flags)
  run(`cmake -S $src -B $build -DCMAKE_BUILD_TYPE=Release $flags`)
  run(`cmake --build $build --parallel $(Sys.CPU_THREADS)`)
  run(`cmake --install $build`)
end

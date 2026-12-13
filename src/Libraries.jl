# Selection of the MMG and ParMmg libraries, through preferences.
#
# This file only depends on Base and Preferences, so that the build scripts in
# `deps/` can include it on their own.

using Preferences: set_preferences!
using Base.Libc.Libdl: dlext

const GRIDAPMMG = (Base.UUID("4f17739d-5259-479d-94b3-ad517d38bc9b"), "GridapMmg")
const MMG_JLL = (Base.UUID("86086c02-e288-5929-a127-40944b0018b7"), "MMG_jll")

# The MMG version the bindings are generated for
const MMG_COMPAT_VERSION = "5.8"

# The library products of MMG_jll. JLLWrappers loads all of them, so all are
# redirected: otherwise the process would hold two MMGs.
const MMG_JLL_PRODUCTS = ("libmmg", "libmmg2d", "libmmg3d", "libmmgs")

# The shared library `name` installed in `prefix`
function find_library_in_prefix(prefix::AbstractString, name::AbstractString)
  file = Sys.iswindows() ? "$name.dll" : "$name.$dlext"
  for dir in ("lib", "lib64", "bin")
    path = joinpath(prefix, dir, file)
    isfile(path) && return abspath(path)
  end
  error("$file not found in $(joinpath(prefix, "lib")) or $(joinpath(prefix, "bin"))")
end

# Set (or, with `nothing` values, delete) preferences of package `pkg` in the
# `LocalPreferences.toml` of `project` (an environment directory or its
# Project.toml). Returns the Project.toml.
function _set_library_preferences!(pkg::Tuple{Base.UUID,String}, project::AbstractString, prefs::Pair...)
  project_toml = isdir(project) ? joinpath(abspath(project), "Project.toml") : abspath(project)
  isfile(project_toml) || touch(project_toml)   # a new, empty environment
  pairs = [key => something(value, missing) for (key, value) in prefs]
  set_preferences!(pkg, pairs...; force=true, project_toml)
  return project_toml
end

"""
    use_mmg_library(prefix; project=Base.active_project())
    use_mmg_library(nothing; project=Base.active_project())

Use the MMG libraries installed in `prefix` (`prefix/lib/libmmg.so`, ...)
instead of those of the `MMG_jll` artifact, e.g. a build of
`deps/build_mmg.jl` or a system installation. With `nothing`, go back to
`MMG_jll`'s.

It sets the `libmmg_path`, `libmmg2d_path`, `libmmg3d_path` and `libmmgs_path`
preferences of `MMG_jll` in the `LocalPreferences.toml` of `project` (a
directory or a `Project.toml`; `MMG_jll` is added to its `[extras]` if needed). Restart Julia afterwards.

The build must be MMG $(MMG_COMPAT_VERSION) (the bindings are generated from
its headers). ParMmg must link to this same `libmmg`: see
[`use_parmmg_library`](@ref).
"""
function use_mmg_library(prefix::Union{AbstractString,Nothing}; project::AbstractString=Base.active_project())
  paths = map(MMG_JLL_PRODUCTS) do name
    "$(name)_path" => (isnothing(prefix) ? nothing : find_library_in_prefix(prefix, name))
  end
  toml = _set_library_preferences!(MMG_JLL, project, paths...)
  using_what = isnothing(prefix) ? "the MMG_jll libraries" : "the MMG libraries in $prefix"
  @info "Using $using_what (preferences of $toml). Restart Julia to apply."
end

"""
    use_parmmg_library(path; project=Base.active_project())
    use_parmmg_library(nothing; project=Base.active_project())

Use the ParMmg library at `path`: the library file, or the prefix where ParMmg
is installed. With `nothing`, remove the setting. It sets the `libparmmg`
preference of GridapMmg in the `LocalPreferences.toml` of `project`. Restart
Julia afterwards.

ParMmg must be built against the MPI library that MPI.jl uses, and linked
dynamically to the same `libmmg` that GridapMmg loads (see
[`use_mmg_library`](@ref)), with the same `USE_SCOTCH` setting:
`deps/build_parmmg.jl` takes care of both.
"""
function use_parmmg_library(path::Union{AbstractString,Nothing}; project::AbstractString=Base.active_project())
  lib = (isnothing(path) || isfile(path)) ? path : find_library_in_prefix(path, "libparmmg")
  lib = isnothing(lib) ? nothing : abspath(lib)
  toml = _set_library_preferences!(GRIDAPMMG, project, "libparmmg" => lib)
  using_what = isnothing(lib) ? "no ParMmg library" : "ParMmg from $lib"
  @info "Using $using_what (preferences of $toml). Restart Julia to apply."
end

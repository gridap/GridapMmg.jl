# Library-generic access to the MMG API.
#
# MMG ships three libraries with (mostly) the same API under different
# prefixes: `MMG2D_*` (planar triangle meshes), `MMG3D_*` (tetrahedral meshes)
# and `MMGS_*` (surface triangle meshes in 3D). We define one singleton type per
# library and, for every C function `<PREFIX>_<name>`, a method
#
#     <name>(::<Library>, args...) = <PREFIX>_<name>(args...)
#
# so code above this module can be written once and dispatch on the library.
# Note that some signatures do differ between libraries (e.g. `Set_meshSize`):
# dispatching on the library only selects the C function, arguments are passed
# through untouched.

"""
    abstract type MmgLibrary

One of the three MMG libraries: [`MMG2D`](@ref), [`MMG3D`](@ref) or [`MMGS`](@ref).
"""
abstract type MmgLibrary end

"""
    struct MMG2D <: MmgLibrary

The MMG library for planar meshes of triangles (`MMG2D_*` functions, `mmg2d`).
"""
struct MMG2D <: MmgLibrary end

"""
    struct MMG3D <: MmgLibrary

The MMG library for meshes of tetrahedra (`MMG3D_*` functions, `mmg3d`).
"""
struct MMG3D <: MmgLibrary end

"""
    struct MMGS <: MmgLibrary

The MMG library for surface meshes of triangles in 3D (`MMGS_*` functions, `mmgs`).
"""
struct MMGS <: MmgLibrary end

const MMG_LIBRARIES = (MMG2D, MMG3D, MMGS)

export MmgLibrary, MMG2D, MMG3D, MMGS

prefix(::Type{L}) where L<:MmgLibrary = nameof(L)
prefix(lib::MmgLibrary) = prefix(typeof(lib))

let
  # Collect the generic names first: a name may exist in one, two or three libraries.
  generic = Dict{Symbol,Vector{Tuple{DataType,Symbol}}}()
  for L in MMG_LIBRARIES
    p = string(prefix(L), "_")
    for fname in names(@__MODULE__; all=true)
      s = string(fname)
      startswith(s, p) || continue
      isa(getfield(@__MODULE__, fname), Function) || continue
      push!(get!(generic, Symbol(s[length(p)+1:end]), Tuple{DataType,Symbol}[]), (L, fname))
    end
  end
  for (name, impls) in generic
    @assert !isdefined(@__MODULE__, name) "Generic MMG name $name clashes with an existing binding"
    for (L, fname) in impls
      @eval @inline $name(::$L, args...) = $fname(args...)
    end
  end
end

"""
    parameter(lib::MmgLibrary, name::Symbol[, value]) -> (kind, id)

Look up the MMG parameter `name` (e.g. `:hmax`, `:verbose`) of library `lib`.
Returns `(:i, id)` for integer parameters (`<PREFIX>_IPARAM_<name>`), `(:d, id)`
for real ones (`<PREFIX>_DPARAM_<name>`) and `nothing` if there is no such parameter.

A few names are both (`xreg`: an integer switch and a real coefficient). Then
`value` decides: a float selects the real parameter, anything else the integer one.
"""
function parameter(lib::MmgLibrary, name::Symbol, value=nothing)
  p = prefix(lib)
  kinds = value isa AbstractFloat ? ((:d, :_DPARAM_), (:i, :_IPARAM_)) : ((:i, :_IPARAM_), (:d, :_DPARAM_))
  for (kind, infix) in kinds
    pname = Symbol(p, infix, name)
    isdefined(@__MODULE__, pname) && return (kind, getfield(@__MODULE__, pname))
  end
  return nothing
end

"""
    parameter_names(lib::MmgLibrary) -> Vector{Symbol}

Names of all the integer and real parameters accepted by library `lib`.
"""
function parameter_names(lib::MmgLibrary)
  rx = Regex("^$(prefix(lib))_[ID]PARAM_(.+)\$")
  matches = (match(rx, string(n)) for n in names(@__MODULE__; all=true))
  unique!(sort!([Symbol(m.captures[1]) for m in matches if !isnothing(m)]))
end

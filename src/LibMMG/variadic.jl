# Wrappers for the variadic functions of the MMG API, which Clang.jl does not
# generate. They keep the C calling convention, e.g.
#
#     mesh = Ref{MMG5_pMesh}(C_NULL)
#     met  = Ref{MMG5_pSol}(C_NULL)
#     MMG2D_Init_mesh(MMG5_ARG_start, MMG5_ARG_ppMesh, mesh, MMG5_ARG_ppMet, met, MMG5_ARG_end)
#
# Keys (`MMG5_ARG_*`) are passed as `Cint` and every `Ref{T}`/`Ptr{T}` as a
# `Ptr{T}`. Since `@ccall` needs the argument types at compile time, the call is
# built by a generated function that specializes on the argument types.

_variadic_ctype(::Type{<:Integer}) = Cint
_variadic_ctype(::Type{<:Base.RefValue{T}}) where T = Ptr{T}
_variadic_ctype(::Type{Ptr{T}}) where T = Ptr{T}
_variadic_ctype(::Type{T}) where T = error("Unsupported variadic argument of type $T for an MMG function")

@generated function _ccall_variadic(::Val{lib}, ::Val{fname}, starter::Integer, args...) where {lib,fname}
  typed_args = [:(args[$i]::$(_variadic_ctype(args[i]))) for i in eachindex(args)]
  call = Expr(:call, Expr(:., lib, QuoteNode(fname)), Expr(:parameters, typed_args...), :(starter::Cint))
  Expr(:macrocall, Symbol("@ccall"), LineNumberNode(@__LINE__, @__FILE__), Expr(:(::), call, :Cint))
end

for (prefix, lib) in ((:MMG2D, :libmmg2d), (:MMG3D, :libmmg3d), (:MMGS, :libmmgs))
  for name in (:Init_mesh, :Free_all, :Free_structures, :Free_names)
    fname = Symbol(prefix, :_, name)
    doc = """
        $(fname)(starter, args...)

    Variadic MMG function `int $(fname)(const int starter,...)`. Arguments follow
    the C convention: `MMG5_ARG_*` keys followed by `Ref`s to the structure
    pointers, terminated by `MMG5_ARG_end`. Returns `1` on success, `0` on failure.
    """
    @eval begin
      export $fname
      @doc $doc
      $fname(starter::Integer, args...) = _ccall_variadic(Val($(QuoteNode(lib))), Val($(QuoteNode(fname))), starter, args...)
    end
  end
end

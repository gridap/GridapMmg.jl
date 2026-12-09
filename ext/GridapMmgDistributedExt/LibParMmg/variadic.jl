# Wrappers for the variadic functions of the ParMmg API, which Clang.jl does
# not generate. They keep the C calling convention, e.g.
#
#     parmesh = Ref{PMMG_pParMesh}(C_NULL)
#     PMMG_Init_parMesh(PMMG_ARG_start, PMMG_ARG_ppParMesh, parmesh, PMMG_ARG_pMesh,
#                       PMMG_ARG_pMet, PMMG_ARG_dim, 3, PMMG_ARG_MPIComm, comm, PMMG_ARG_end)
#
# Keys (`PMMG_ARG_*`) and integers are passed as `Cint`, every `Ref{T}`/`Ptr{T}`
# as a `Ptr{T}`, and communicators as `MPI_Comm`. Since `@ccall` needs the
# argument types at compile time, the call is built by a generated function
# that specializes on the argument types.

_variadic_ctype(::Type{<:Integer}) = Cint
_variadic_ctype(::Type{<:Base.RefValue{T}}) where T = Ptr{T}
_variadic_ctype(::Type{Ptr{T}}) where T = Ptr{T}
_variadic_ctype(::Type{MPI.Comm}) = MPI_Comm
_variadic_ctype(::Type{T}) where T = error("Unsupported variadic argument of type $T for a ParMmg function")

@generated function _ccall_variadic(::Val{fname}, starter::Integer, args...) where fname
  typed_args = [:(args[$i]::$(_variadic_ctype(args[i]))) for i in eachindex(args)]
  call = Expr(:call, Expr(:., :libparmmg, QuoteNode(fname)), Expr(:parameters, typed_args...), :(starter::Cint))
  Expr(:macrocall, Symbol("@ccall"), LineNumberNode(@__LINE__, @__FILE__), Expr(:(::), call, :Cint))
end

for fname in (:PMMG_Init_parMesh, :PMMG_Free_all, :PMMG_Free_names)
  doc = """
      $(fname)(starter, args...)

  Variadic ParMmg function `int $(fname)(const int starter,...)`. Arguments
  follow the C convention: `PMMG_ARG_*` keys followed by their values, terminated
  by `PMMG_ARG_end`. Returns `1` on success, `0` on failure.
  """
  @eval begin
    export $fname
    @doc $doc
    $fname(starter::Integer, args...) = _ccall_variadic(Val($(QuoteNode(fname))), starter, args...)
  end
end

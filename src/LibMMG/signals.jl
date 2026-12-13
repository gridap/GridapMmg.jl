# MMG's driver functions (`MMG2D_mmg2dlib`, `MMG3D_mmg3dls`, ...) install their
# own handlers for SIGSEGV, SIGABRT, SIGFPE, ... with `signal()`. Those handlers
# print a message and exit, and they outlive the call. Julia uses SIGSEGV
# internally (GC safepoints, stack overflow and null-pointer detection), so
# the first garbage collection after a remesh would kill the process.
#
# The generated bindings of those functions (see SIGNAL_INSTALLING_FUNCTIONS in
# `gen/generator.jl`) wrap their `@ccall` in `preserve_signal_handlers`. It
# saves the process' handlers before the call and restores them after.
#
# Caveat: signal handlers are process-wide. While MMG runs, a GC triggered by
# another Julia thread, or a Ctrl-C, reaches MMG's handlers.
#
# MMG builds patched with `deps/patches/mmg-lib-no-signal-handlers.patch` (see
# `deps/build_mmg.jl`) do not install handlers. For them this is a harmless
# save and restore, kept for the MMG_jll builds that still do.

# SIGINT, SIGILL, SIGABRT, SIGBUS, SIGFPE, SIGSEGV, SIGTERM
const HANDLED_SIGNALS = Cint.((2, 4, 6, Sys.islinux() ? 7 : 10, 8, 11, 15))

# An upper bound of sizeof(struct sigaction) on the supported platforms
const SIGACTION_BUFFER_SIZE = 256

"""
    preserve_signal_handlers(f)

Call `f()` and restore the process' signal handlers afterwards, even if `f`
throws. This protects Julia from the handlers MMG installs. Does nothing extra
on Windows.
"""
function preserve_signal_handlers(f)
  Sys.iswindows() && return f()
  saved = [Vector{UInt8}(undef, SIGACTION_BUFFER_SIZE) for _ in HANDLED_SIGNALS]
  for (sig, act) in zip(HANDLED_SIGNALS, saved)
    ccall(:sigaction, Cint, (Cint, Ptr{Cvoid}, Ptr{UInt8}), sig, C_NULL, act)
  end
  try
    return f()
  finally
    for (sig, act) in zip(HANDLED_SIGNALS, saved)
      ccall(:sigaction, Cint, (Cint, Ptr{UInt8}, Ptr{Cvoid}), sig, act, C_NULL)
    end
  end
end

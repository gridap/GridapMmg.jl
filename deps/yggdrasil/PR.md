# Yggdrasil PR

Title: `[ParMmg] New recipe`

Body:

---

New recipe for [ParMmg](https://github.com/MmgTools/ParMmg) v1.5.0, the parallel (MPI) version of MMG for tetrahedral remeshing. It will be used by GridapMmg.jl (Gridap interface to MMG; ADD LINK) for distributed remeshing of GridapDistributed models.

- MMG v5.8.0 (the same version as `MMG_jll`) is built statically inside the recipe. ParMmg needs MMG's private headers and the `PMMG_CALL`/`USE_POINTMAP` options, which `MMG_jll` doesn't provide. The MMG symbols are hidden with `--exclude-libs,libmmg.a`, so `libparmmg` can be loaded alongside `MMG_jll`. `USE_POINTMAP` changes the public `MMG5_Point`, so the JLL ships the three MMG headers included by ParMmg's headers.
- Two patches fix portability bugs, both reported upstream:
  - MPItrampoline: ParMmg uses MPI error codes as `case` labels, which are not compile-time constants in MPItrampoline (LINK).
  - musl: `mallinfo()` is used whenever `__linux__` is defined, but musl doesn't provide it (LINK).
- `CompilerSupportLibraries_jll` is not a dependency on Windows: its `libmsvcrt.a` shadows mingw-w64's when linking with `-L${libdir}`, which breaks ParMmg's METIS link check. Elsewhere it's built against 1.3.0 for riscv64 artifacts.

Tested locally:
- Built for x86_64 Linux with MPICH, OpenMPI, MPItrampoline and MPIABI; x86_64-musl, aarch64, i686, armv7l, powerpc64le and riscv64 Linux; x86_64 and aarch64 FreeBSD; x86_64 and i686 Windows. Not built for macOS locally.
- The x86_64-linux-gnu MPICH JLL loads on Julia 1.10 and 1.13, and GridapMmg's distributed remeshing tests pass with it on 2 and 4 MPI ranks.

This recipe was prepared with an AI agent (Claude Code), and checked against AGENTS.md and the review checklist.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

---

# Upstream issues for ParMmg (https://github.com/MmgTools/ParMmg/issues)

## 1. MPI_CHECK fails to compile with MPItrampoline

`MPI_CHECK` (`src/mpi_pmmg.h`) uses `switch` on the return code, with `MPI_SUCCESS`, `MPI_ERR_COMM`, ... as `case` labels. The MPI standard doesn't require these to be compile-time constants, and with MPItrampoline (and the upcoming MPI ABI) they aren't, so compilation fails with "case label does not reduce to an integer constant". An `if`/`else if` chain behaves the same and compiles everywhere. No `on_failure` argument uses `break` or `continue`, so leaving the `switch` changes nothing.

## 2. Build fails on musl Linux: `mallinfo`

`src/debug_pmmg.c` includes `<malloc.h>` and calls `mallinfo()` under `#ifdef __linux__`. musl, e.g. Alpine Linux, doesn't provide `mallinfo`, so the build fails with "storage size of 'me' isn't known". Guarding with `__GLIBC__` instead fixes it.

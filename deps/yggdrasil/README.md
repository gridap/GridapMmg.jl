# ParMmg_jll recipe

`P/ParMmg` is a [Yggdrasil](https://github.com/JuliaPackaging/Yggdrasil) recipe
for a `ParMmg_jll` package, not yet submitted. Until that JLL exists, GridapMmg
reads the path of `libparmmg` from its `libparmmg` preference (see
`deps/build_parmmg.jl`).

## Status

Built locally with BinaryBuilder for the following targets, with clean audits:

- x86_64 Linux (glibc) with MPICH, OpenMPI, MPItrampoline and MPIABI
- x86_64 musl, aarch64, i686, armv7l, powerpc64le and riscv64 Linux
- x86_64 and aarch64 FreeBSD
- x86_64 and i686 Windows (MicrosoftMPI)

macOS has not been built locally: that needs Apple's SDK license to be accepted,
with `BINARYBUILDER_AUTOMATIC_APPLE=true`. The x86_64 Linux MPICH JLL loads on
Julia 1.10 and 1.13, and GridapMmg's MPI tests pass with it on 2 and 4 ranks.

## Submitting it

1. Copy `P/ParMmg` (the recipe and `bundled/patches`) into a branch of a fork
   of Yggdrasil, created as a worktree of an up-to-date `master` (see
   Yggdrasil's `AGENTS.md`).
2. Build locally:

   ```sh
   cd Yggdrasil/P/ParMmg
   julia +1.13 --project=../.. -e 'using Pkg; Pkg.instantiate()'
   julia +1.13 --project=../.. build_tarballs.jl --verbose --debug x86_64-linux-gnu-mpi+mpich
   ```

   `--deploy=local` writes the JLL to `~/.julia/dev/ParMmg_jll`.
3. Open a pull request titled `[ParMmg] New recipe`. Yggdrasil's CI builds every
   platform. Once it's merged, the JLL is registered automatically: watch the
   registration PR in General.
4. In GridapMmg, add `ParMmg_jll` as a weak dependency of the extension and
   take `libparmmg` from it, keeping the preference as an override. Its MPI
   flavor follows `MPIPreferences`, like `PETSc_jll` in GridapPETSc.

## Notes for review

- MMG is built from source, statically, inside the recipe. ParMmg needs MMG's
  private headers and `USE_POINTMAP`, which `MMG_jll` does not provide.
  `USE_POINTMAP` changes the public `MMG5_Point`, so the JLL ships the three MMG
  headers that ParMmg's headers include.
- The static MMG's symbols are hidden (`--exclude-libs,libmmg.a`; not on macOS),
  so that `libparmmg` and `MMG_jll`'s libraries can be loaded in one process.
- Two patches fix upstream portability bugs. They should be reported to
  ParMmg, and the links added to the patches' first lines:
  - `mpi-check-non-constant-error-codes.patch`: `MPI_CHECK` uses MPI error
    codes as `case` labels, but MPItrampoline's are not compile-time constants.
  - `mallinfo-glibc-only.patch`: `mallinfo()` is guarded by `__linux__`, but
    musl does not provide it; `__GLIBC__` is the right guard.
- `CompilerSupportLibraries_jll` is not a dependency on Windows: its
  `libmsvcrt.a` shadows mingw-w64's when linking with `-L${libdir}`, which
  breaks the METIS link check. Elsewhere it is built against 1.3.0, the oldest
  release with riscv64 artifacts, with `compat="1.0.5"` for Julia 1.10.
- METIS comes from `METIS_jll` (32-bit indices).

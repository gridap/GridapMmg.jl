# Yggdrasil work log (MMG_jll fix + ParMmg_jll)

Nothing is committed or pushed. Scratch files live in
`/tmp/claude-1002/s/398211871899/scratchpad/` (may be wiped on reboot); everything
that matters is summarised here.

## Plan (decided 2026-12-10)

1. Fix the MMG recipe first (separate PR, you open it):
   - install MMG's private headers (`-DMMG_INSTALL_PRIVATE_HEADERS=ON`);
   - export all symbols on Windows (`-Wl,--export-all-symbols`);
   - patch out the signal handlers of the library functions.
2. Then rewrite the ParMmg recipe to link `MMG_jll` dynamically: no vendored
   static MMG, no shipped MMG headers, no `--exclude-libs`.
3. Meanwhile GridapMmg keeps using a local ParMmg build through the `libparmmg`
   preference (`deps/build_parmmg.jl`), which already works.

## Worktrees

- `/mnt/storage/jordi/projects/mmg/Yggdrasil-mmg`, branch `jm/mmg-private-headers`
  (from origin/master): MMG recipe changes. Uncommitted.
- `/mnt/storage/jordi/projects/mmg/Yggdrasil-parmmg`, branch `jm/parmmg`: ParMmg recipe
  (still the old, vendored-MMG version). Uncommitted.
- Remote `fork` = git@github.com:JordiManyer/Yggdrasil.git in the clone.

## Why the ParMmg recipe vendored MMG (and why that goes away)

| ParMmg requirement                          | Really needed?                         | MMG_jll today          |
|---------------------------------------------|----------------------------------------|------------------------|
| MMG private headers (`libmmg3d_private.h`)  | Yes, to compile                        | Not installed          |
| `USE_POINTMAP` (changes `MMG5_Point` layout) | No (`#ifndef USE_POINTMAP` paths exist) | Off                    |
| `PMMG_CALL`                                 | No (only selects VTK components)       | Off                    |
| Internal MMG symbols exported               | Yes                                    | Linux: yes. Windows: no (397 exports, 95 needed ones missing) |

Shipping MMG headers was only needed because of `USE_POINTMAP`. The recipe comment
claiming `PMMG_CALL` is needed was wrong.

## MMG recipe changes (Yggdrasil-mmg, M/MMG)

- `GitSource(...; tag="v$(version)")`.
- `-DMMG_INSTALL_PRIVATE_HEADERS=ON`.
- mingw: `-DCMAKE_SHARED_LINKER_FLAGS="-Wl,--export-all-symbols"`.
- New `bundled/patches/lib-no-signal-handlers.patch`, applied on all platforms:
  removes the `signal(SIG*, MMG*_excfun)` calls from the library drivers
  (`libmmg2d.c` 24, `libmmg3d.c` 18, `libmmg3d_tools.c` 6, `libmmgs.c` 12) and the
  `signal(SIG*, SIG_DFL)` resets from `_LIBMMG5_RETURN` (`mmgcommon_private.h`).
  The executables (`mmg*.c`) keep their own handlers. First line has an
  `Upstream: (LINK)` placeholder: an MMG issue must be filed. Checked: MMG's
  `develop` (908534c, 2026-11-05) still installs them.
- Version stays 5.8.0 (Yggdrasil registers it as a new build number, 5.8.0+1).

Signal patch verified (2026-12-10): Linux and Windows build (exit 0); the
patched `libmmg*.so` make 0 `signal()` calls (stock `libmmg.so`: 1164, mostly the
`_LIBMMG5_RETURN` macro); executables keep theirs. With GridapMmg's sigaction
wrapper disabled: the full suite passes (288 tests) on the patched lib; with a
thread spinning in non-allocating code, GC segfaults on the stock lib (exit 139)
and survives on the patched one.

Results so far (before the signal patch was added):
- x86_64-linux-gnu and x86_64-w64-mingw32 build, exit 0, no audit warnings.
- Private headers installed (include/mmg/{common,mmg2d,mmg3d,mmgs}/*_private.h).
- Windows `libmmg.dll` exports 2565 symbols (registered build: 397); all 185 MMG
  symbols needed by libparmmg are exported. On Linux the registered MMG_jll already
  exports all of them.

## ParMmg linked dynamically against MMG_jll: findings

- Builds with `-DDOWNLOAD_MMG=OFF -DMMG_DIR=<MMG_jll prefix>`; links `libmmg.so.5`.
  Locally the FindMMG link check needs MMG's dependencies (SCOTCH, Elas) on the
  link path; in BinaryBuilder they are in `${libdir}`.
- **Must be built with `-DUSE_SCOTCH=ON`**. MMG_jll is built with SCOTCH, so
  MMG3D defaults to `info.renum = 1` and renumbers nodes inside each group
  remesh; ParMmg only updates its communicators for that permutation under
  `#ifdef USE_SCOTCH` (libparmmg1.c). Without it: segfault in
  `PMMG_check_reachability` during load balancing.
- So the ParMmg recipe will depend on `MMG_jll` and `SCOTCH_jll` (same compat as
  MMG: `~7.0.7`), plus METIS_jll, MPI.

### Benchmark (4 MPI ranks, MPICH, 12^3 Kuhn cube, `bench/bench.jl`)

t1 = remesh of the input, t2 = remesh of the result (exercises interpolation).
All variants: FE error ~1e-15, similar cell counts and quality.

| variant | uniform t1/t2 | metric fn t1/t2 | anisotropic t1/t2 |
|---|---|---|---|
| static MMG, POINTMAP on (current), run 1 | 7.20 / 5.28 | 2.23 / 1.84 | 8.90 / 6.74 |
| static MMG, POINTMAP on (current), run 2 | 6.32 / 4.66 | 2.55 / 1.94 | 9.15 / 6.38 |
| static MMG, POINTMAP off, run 1          | 6.31 / 4.71 | 2.29 / 2.21 | 8.91 / 6.29 |
| static MMG, POINTMAP off, run 2 (a build ran concurrently) | 6.30 / 4.77 | 2.43 / 1.92 | 9.58 / 6.20 |
| dynamic MMG_jll (SCOTCH), POINTMAP off, run 1 | 6.60 / 6.38 | 3.30 / 3.43 | 11.69 / 7.97 |
| dynamic MMG_jll (SCOTCH), POINTMAP off, run 2 | 6.66 / 6.08 | 3.15 / 3.40 | 10.25 / 8.07 |

Conclusion so far: losing `USE_POINTMAP` costs nothing measurable. The dynamic
build is slower (up to ~2x on t2); suspected cause: SCOTCH renumbering of every
group mesh. Experiment in progress: same dynamic build with renumbering disabled
through an env var (patched copy of ParMmg, experiment only).

## Local builds in GridapMmg (2026-12-10)

Since the PRs will take a while, local builds are first class:
- `GridapMmg.use_mmg_library(prefix)` sets MMG_jll's `lib*_path` preferences
  (all four products, so only one MMG is loaded); `use_parmmg_library(path)`
  sets `libparmmg`. `nothing` reverts. Code in `src/Libraries.jl`, which the
  build scripts include.
- `deps/build_mmg.jl`: MMG 5.8.0, shared, signal patch
  (`deps/patches/mmg-lib-no-signal-handlers.patch`), private headers, no SCOTCH.
- `deps/build_parmmg.jl --mmg=DIR|jll`: ParMmg shared, linked to that libmmg,
  `USE_SCOTCH` detected from libmmg (dlsym of `SCOTCH_graphInit`); sets both prefs.
- The bindings now all call the combined `libmmg` (as ParMmg does). Note: on
  Linux ParMmg's `NEEDED libmmg.so.5` binds by soname to whatever MMG_jll
  loaded, so MMG and ParMmg preferences must agree (scripts set both).
- deps env moved to `deps/Project.toml`; build output in `deps/local/`.

## Log

- Created Yggdrasil-mmg worktree, edited the MMG recipe, built Linux + Windows.
- Built ParMmg dynamically against the new MMG (scratch `dyn/`): segfault without
  SCOTCH, fixed with `USE_SCOTCH=ON`.
- Benchmarks above.
- Wrote and dry-ran the signal patch; wired it into the recipe.
- Built and verified the signal patch (Linux, Windows); local build scripts and
  preference helpers in GridapMmg.

# MMG and ParMmg libraries

By default, GridapMmg uses the MMG libraries of `MMG_jll`. Both MMG and ParMmg
can be replaced by local builds, through preferences:

```julia
GridapMmg.use_mmg_library("/path/to/mmg/prefix")         # MMG_jll's `lib*_path` preferences
GridapMmg.use_parmmg_library("/path/to/parmmg/prefix")   # GridapMmg's `libparmmg` preference
GridapMmg.use_mmg_library(nothing)                       # back to the MMG_jll binaries
GridapMmg.use_parmmg_library(nothing)
```

They write to the `LocalPreferences.toml` of the active environment, or of the
one given with `project = ...`. Restart Julia afterwards.

## Building from source

The scripts in `deps/` build both libraries from source and set the
preferences. From the package root:

```sh
julia --project=deps -e 'using Pkg; Pkg.instantiate()'
julia --project=deps deps/build_mmg.jl    [--prefix=DIR] [--project=ENV]
julia --project=deps deps/build_parmmg.jl [--prefix=DIR] [--project=ENV] [--mmg=DIR|jll]
```

`--project` defaults to the GridapMmg package (which covers its tests): pass
the environment where you use GridapMmg. The installs go to `deps/local/` by
default. The scripts need git, CMake, make and C/C++ compilers.

- `build_mmg.jl` builds MMG 5.8.0 with its private headers (needed by ParMmg),
  without SCOTCH, and without the signal handlers of the library functions
  (see [Notes and caveats](notes.md)).
- `build_parmmg.jl` builds ParMmg 1.5.0 against the MPI library that MPI.jl
  uses (`MPICH_jll` by default, or a system MPI set with `MPIPreferences`),
  linked dynamically to an MMG install:
  - by default the one of `build_mmg.jl` (built first if missing);
  - `--mmg=DIR`: any MMG 5.8 install with the private headers;
  - `--mmg=jll`: the `MMG_jll` artifact (needs a build that ships the private
    headers, which `5.8.0+0` does not).

  It points GridapMmg to that same MMG, so the process loads a single MMG, and
  compiles ParMmg with the same `USE_SCOTCH` setting as MMG, detected from the
  library.

## Constraints for other builds

- The MMG version must match the bindings: 5.8.
- ParMmg must link dynamically to the `libmmg` that GridapMmg uses. On Linux,
  ParMmg resolves `libmmg.so.5` to the library that is already loaded, so a
  ParMmg built against another MMG silently runs with GridapMmg's.
- ParMmg must be compiled with the same `USE_SCOTCH` as MMG. Otherwise MMG
  renumbers the nodes of each part without ParMmg updating its communicators,
  and ParMmg crashes during load balancing.
- ParMmg must use the same MPI library as MPI.jl.

# GridapMmg.jl

[![Dev docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://gridap.github.io/GridapMmg.jl/dev/)
[![CI](https://github.com/gridap/GridapMmg.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/gridap/GridapMmg.jl/actions/workflows/CI.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE.md)

Remeshing of [Gridap](https://github.com/gridap/Gridap.jl) models with
[MMG](https://www.mmgtools.org) and [ParMmg](https://github.com/MmgTools/ParMmg):
metric-based adaptation, body-fitted meshes from level sets, and parallel
remeshing of distributed models. MMG is called in memory, and the tags of your
model survive the remesh.

<p align="center">
  <img src="docs/src/assets/anisotropic.png" width="32%" alt="Anisotropic mesh around a circle"/>
  <img src="docs/src/assets/levelset.png" width="32%" alt="Body-fitted mesh of a flower-shaped inclusion"/>
  <img src="docs/src/assets/gyroid.png" width="32%" alt="Body-fitted tetrahedral mesh of a gyroid"/>
</p>

## Features

- **Metric-based remeshing** of triangle and tetrahedral meshes, and of
  triangulated surfaces in 3D. The metric is a target edge size (isotropic) or a
  metric tensor (anisotropic), given as a number, a function, a `CellField`
  (e.g. an error indicator or an FE function) or vertex values.
- **Body-fitted meshes from level sets**: the interface `φ = 0` becomes a set of
  conforming facets, with new tags for both sides and the interface.
- **Labels are preserved**: boundary conditions, materials and internal
  interfaces defined on the input model are valid on the remeshed one.
- **Parallel remeshing** of `GridapDistributed` tetrahedral models with ParMmg.
- **Medit files** (`.mesh`, `.meshb`, `.sol`): read and write.
- **Layered design**: the raw MMG C API (`GridapMmg.LibMMG`) and memory-managed
  MMG meshes are available below the Gridap interface.

## Installation

<!-- norun -->
```julia
pkg> add https://github.com/gridap/GridapMmg.jl
```

The serial features work out of the box, with the MMG libraries of `MMG_jll`.

**Your own MMG and ParMmg builds.** Parallel remeshing needs a ParMmg library,
which is not packaged yet. We also recommend an MMG build without signal
handlers if you use several Julia threads (see
[Notes and caveats](https://gridap.github.io/GridapMmg.jl/dev/notes/)). The
scripts in `deps/` build both from source and point GridapMmg to them, from a
clone of the repository:

```sh
julia --project=deps -e 'using Pkg; Pkg.instantiate()'
julia --project=deps deps/build_mmg.jl     --project=/path/to/your/environment
julia --project=deps deps/build_parmmg.jl  --project=/path/to/your/environment
```

Existing installs can be used with `GridapMmg.use_mmg_library(prefix)` and
`GridapMmg.use_parmmg_library(prefix)`. See
[MMG and ParMmg libraries](https://gridap.github.io/GridapMmg.jl/dev/libraries/).

## Usage

All the examples below start from a coarse model of the unit square:

```julia
using Gridap, GridapMmg
using Gridap.TensorValues: SymTensorValue

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (10, 10)))
```

### Size fields

The `metric` is the target edge size, here small along a sine curve. It is
sampled at the vertices of the input model, so a second pass resolves the
details that the coarse model misses. Other keyword arguments are MMG
parameters, such as `hmin`, `hmax`, `hausd` or `hgrad`.

```julia
h(x) = 0.004 + 0.1 * abs(x[2] - 0.5 - 0.2 * sin(2π * x[1]))
model1 = remesh(model; metric = h)
model1 = remesh(model1; metric = h)
```

<p align="center"><img src="docs/src/assets/sizefield.png" width="45%" alt="Mesh refined along a sine curve"/></p>

### Anisotropic metrics

A metric tensor `M` asks for edges `e` with `eᵀ M e = 1`: elements stretched
along the directions where `M` is small. Here, edges of length 0.04 along
circles, and down to 0.003 across the circle of radius 0.3:

```julia
function M(x)
  r = x - Point(0.5, 0.5)
  n = r / (norm(r) + eps())                       # across the circles
  a = 1 / (0.003 + 0.15 * abs(norm(r) - 0.3))^2   # 1/h² across
  b = 1 / 0.04^2                                  # 1/h² along
  SymTensorValue(b + (a - b) * n[1]^2, (a - b) * n[1] * n[2], b + (a - b) * n[2]^2)
end
model2 = remesh(remesh(model; metric = M); metric = M)
```

<p align="center"><img src="docs/src/assets/anisotropic.png" width="45%" alt="Anisotropic mesh around a circle"/></p>

### Body-fitted meshes from level sets

`remesh_levelset` makes the isoline `φ = 0` conforming, and tags both sides
and the interface. `φ` is sampled at the vertices of the input model, which
should be fine enough to describe it:

```julia
function φ(x)
  r = x - Point(0.5, 0.5)
  norm(r) - 0.25 - 0.06 * cos(5 * atan(r[2], r[1]))
end
fine = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (40, 40)))
model3 = remesh_levelset(fine, φ; hmax = 0.04, hausd = 1e-3)

Ω_in = Triangulation(model3; tags = "inside")                  # φ < 0
Ω_out = Triangulation(model3; tags = "outside")                # φ > 0
Γ = Triangulation(ReferenceFE{1}, model3; tags = "interface")  # φ = 0
area = sum(∫(1)Measure(Ω_in, 2))                               # 0.2019 (exact: 0.2020)
```

<p align="center"><img src="docs/src/assets/levelset.png" width="45%" alt="Body-fitted mesh of a flower-shaped inclusion"/></p>

The tags of the input model are kept, e.g. for boundary conditions:

```julia
V = TestFESpace(model3, ReferenceFE(lagrangian, Float64, 1); dirichlet_tags = "boundary")
```

### In 3D

The same functions remesh tetrahedral models. A gyroid:

```julia
gyroid(x) = sin(2π * x[1]) * cos(2π * x[2]) + sin(2π * x[2]) * cos(2π * x[3]) + sin(2π * x[3]) * cos(2π * x[1])
cube = simplexify(CartesianDiscreteModel((0, 1, 0, 1, 0, 1), (10, 10, 10)))
model4 = remesh_levelset(cube, gyroid; hmax = 0.1)
Ω_solid = Triangulation(model4; tags = "inside")
```

<p align="center"><img src="docs/src/assets/gyroid.png" width="45%" alt="Body-fitted tetrahedral mesh of a gyroid"/></p>

### Moving fields to the new mesh

Remeshed models are not nested in the input ones: move FE functions with
Gridap's `Interpolable`.

```julia
reffe = ReferenceFE(lagrangian, Float64, 1)
uh = interpolate(x -> x[1] * x[2], FESpace(model, reffe))
uh1 = interpolate(Gridap.CellData.Interpolable(uh), FESpace(model1, reffe))
```

### Medit files

```julia
writemesh(model1, "model1.mesh")          # with `metric = ...`, also model1.sol
model5 = MmgDiscreteModel("model1.mesh")  # or DiscreteModelFromFile("model1.mesh")
```

### In parallel

`remesh` takes `GridapDistributed` tetrahedral models too, and remeshes them
with ParMmg. Run with e.g. `mpiexec -n 4 julia --project script.jl`:

<!-- norun -->
```julia
using Gridap, GridapDistributed, PartitionedArrays, MPI, GridapMmg

with_mpi() do distribute
  ranks = distribute(LinearIndices((4,)))
  model = simplexify(CartesianDiscreteModel(ranks, (4, 1, 1), (0, 1, 0, 1, 0, 1), (10, 10, 10)))
  model2 = remesh(model; metric = x -> 0.02 + 0.3 * abs(norm(x - Point(0.5, 0.5, 0.5)) - 0.35))
end
```

<p align="center"><img src="docs/src/assets/parallel_remeshing.png" width="45%" alt="Parallel remeshing: parts of a distributed tetrahedral mesh"/></p>

## Examples

Complete Gridap drivers, in [`examples/`](examples):

| Example | |
|:--------|:--|
| [Adaptive Poisson](https://gridap.github.io/GridapMmg.jl/dev/examples/adaptive_poisson/) | An adaptive loop with a gradient-recovery error estimator, for a solution with a sharp front. |
| [Anisotropic adaptation](https://gridap.github.io/GridapMmg.jl/dev/examples/anisotropic_adaptation/) | A Hessian-based anisotropic metric for a function with a curved layer. |
| [Two materials](https://gridap.github.io/GridapMmg.jl/dev/examples/two_materials/) | Heat conduction around a body-fitted inclusion described by a level set. |
| [Parallel remeshing](https://gridap.github.io/GridapMmg.jl/dev/examples/parallel_remeshing/) | ParMmg remeshing of a distributed 3D model, and a Poisson solve with GridapDistributed. |

<p align="center">
  <img src="docs/src/assets/adaptive_poisson.png" width="24%" alt="Adaptive Poisson"/>
  <img src="docs/src/assets/anisotropic_adaptation.png" width="24%" alt="Anisotropic adaptation"/>
  <img src="docs/src/assets/two_materials.png" width="24%" alt="Two materials"/>
  <img src="docs/src/assets/parallel_remeshing.png" width="24%" alt="Parallel remeshing"/>
</p>

Run them with `julia --project=examples examples/<name>.jl`.

## Documentation

- [Remeshing](https://gridap.github.io/GridapMmg.jl/dev/remeshing/): metrics, MMG parameters, moving fields to the new mesh.
- [Level sets](https://gridap.github.io/GridapMmg.jl/dev/levelsets/) and [labels](https://gridap.github.io/GridapMmg.jl/dev/labels/): how tags are preserved.
- [Medit files](https://gridap.github.io/GridapMmg.jl/dev/io/).
- [Parallel remeshing](https://gridap.github.io/GridapMmg.jl/dev/parallel/) with ParMmg.
- [MMG and ParMmg libraries](https://gridap.github.io/GridapMmg.jl/dev/libraries/): `MMG_jll` or your own builds.
- [Low-level interface](https://gridap.github.io/GridapMmg.jl/dev/lowlevel/): `MmgMesh`, `MeshData` and the MMG C API.
- [Notes and caveats](https://gridap.github.io/GridapMmg.jl/dev/notes/): known MMG issues and how they are handled.
- [Development](https://gridap.github.io/GridapMmg.jl/dev/development/): package layout, bindings, tests, documentation and images.

## License

GridapMmg is licensed under the [MIT license](LICENSE.md). MMG and ParMmg are
distributed separately (`MMG_jll`, or your own builds), under the LGPL-3.0.

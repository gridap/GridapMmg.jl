# Remeshing

[`remesh`](@ref) takes a simplicial `DiscreteModel` and returns a new
`UnstructuredDiscreteModel` remeshed by MMG. The library is chosen from the
dimensions of the model:

| Model                                  | MMG library | Cells        |
|:---------------------------------------|:------------|:-------------|
| `DiscreteModel{2,2}`                   | `mmg2d`     | triangles    |
| `DiscreteModel{3,3}`                   | `mmg3d`     | tetrahedra   |
| `DiscreteModel{2,3}` (surface in 3D)   | `mmgs`      | triangles    |

Only simplices are supported: use `simplexify(model)` for models of quads or
hexahedra. High-order geometry is dropped (only the vertices are passed to MMG).

```@example remesh
using Gridap, GridapMmg
using Gridap.TensorValues: SymTensorValue

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (10, 10)))
nothing # hide
```

## Without a metric

Without a metric, MMG improves the quality of the mesh within the size bounds
given by the parameters, e.g. a uniform refinement:

```@example remesh
model2 = remesh(model; hmax = 0.02)
num_cells(model2)
```

## Metrics

The `metric` keyword sets the target size at each vertex. It is converted to
vertex values with [`GridapMmg.vertex_values`](@ref), so it can be:

- a number (constant size),
- a function of the coordinates,
- a `CellField`, e.g. an `FEFunction` (evaluated at the vertices of each cell
  and averaged over the cells around each vertex),
- a vector with one value per vertex of the model.

**Isotropic metrics** are real values: the target edge length.

```@example remesh
model3 = remesh(model; metric = x -> 0.005 + 0.05 * x[1])
num_cells(model3)
```

**Anisotropic metrics** are `SymTensorValue`s `M`: an edge `e` has unit length
when `e⋅M⋅e = 1`. A diagonal metric `diag(1/hx², 1/hy²)` asks for edges of
length `hx` along `x` and `hy` along `y`:

```@example remesh
model4 = remesh(model; metric = SymTensorValue(1 / 0.2^2, 0.0, 1 / 0.01^2))
num_cells(model4)
```

A typical adaptive loop computes the metric from an error indicator or from the
solution itself, e.g. as a `CellField`:

```@example remesh
reffe = ReferenceFE(lagrangian, Float64, 1)
uh = interpolate(x -> exp(-50 * ((x[1] - 0.5)^2 + (x[2] - 0.5)^2)), FESpace(model, reffe))
h = 0.01 + 0.1 * (1 - uh)        # small where uh is large
model5 = remesh(model; metric = h, hgrad = 1.5)
num_cells(model5)
```

## MMG parameters

Every other keyword argument is an MMG parameter (`IPARAM`/`DPARAM`). The most
common ones:

| Parameter        | Meaning                                                                 |
|:-----------------|:------------------------------------------------------------------------|
| `hmin`, `hmax`   | minimal and maximal edge size                                           |
| `hsiz`           | constant edge size                                                      |
| `hausd`          | Hausdorff distance: how far the boundary may move from the original one |
| `hgrad`          | maximal ratio between the sizes of adjacent edges (`-1` disables it)    |
| `angleDetection` | angle above which an edge is a ridge (degrees)                          |
| `optim`          | keep the sizes of the input mesh                                        |
| `noinsert`, `noswap`, `nomove` | disable vertex insertion, edge swapping, vertex moves     |
| `verbose`        | MMG output (`-1` by default: silent)                                    |

The full list for each library:

```@example remesh
GridapMmg.LibMMG.parameter_names(MMG2D())
```

See the [MMG documentation](https://www.mmgtools.org/mmg-remesher-try-mmg/mmg-remesher-options)
for their meaning. An unknown name throws an error that lists the valid ones.

## Moving fields to the new mesh

Remeshed models are not nested in the original ones. Move fields across them
with Gridap's `Interpolable`:

```@example remesh
V5 = FESpace(model5, reffe)
uh5 = interpolate(Gridap.CellData.Interpolable(uh), V5)
nothing # hide
```
